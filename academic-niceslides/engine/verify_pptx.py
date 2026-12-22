"""Reopen a saved PPTX, verify notes/roles/pages, and extract the final spoken script.

python verify_pptx.py PROJECT FILE.pptx [--pages] [--require-scripts]
Writes FILE-script.md when structured main notes are present and FILE-validation.json.
This is a content/state check; final native rendering still requires visual inspection.
"""
import argparse
import hashlib
import json
import re
from pathlib import Path
from pptx import Presentation
from delivery import slide_plan, reveal_count, parse_spoken_notes, word_count, word_timing_supported, estimate_timing

def plain(text, facts):
    if isinstance(text, dict): text = text['t']
    text = re.sub(r'\{(\w+)\}', lambda m: str(facts[m[1]]['text']), text)
    return re.sub(r'\[[a-z]\|([^\]]+)\]', r'\1', text).replace('\r\n', '\n').replace('\n', ' ')

def verify(project, pptx, pages=False, require_scripts=False):
    project, pptx = Path(project), Path(pptx)
    deck = json.loads((project/'deck.json').read_text(encoding='utf-8'))
    facts = json.loads((project/'facts.json').read_text(encoding='utf-8'))
    plan = slide_plan(deck); prs = Presentation(pptx)
    source = deck['slides']; mapping = []
    for item, spec in zip(plan, source):
        mapping.extend([item] * (reveal_count(spec)+1 if pages else 1))
    if len(prs.slides) != len(mapping): raise ValueError('Saved slide count differs from the expected export.')
    strict = require_scripts or deck['meta'].get('notes_format') == 'spoken'
    if deck['meta'].get('notes_format') != 'freeform':
        strict = strict or any('SPOKEN SCRIPT:' in s.get('say','') for s, p in zip(source, plan) if p['role']=='main')
    rows = []; markdown = []; seen = set(); hidden = []; sections = deck['meta'].get('sections', [])
    for i, (slide, item) in enumerate(zip(prs.slides, mapping)):
        spec = source[item['index']]
        name = slide._element.cSld.get('name')
        if name and name != item['id']: raise ValueError(f'Slide order/id mismatch at saved page {i+1}.')
        actual = slide.notes_slide.notes_text_frame.text if slide.has_notes_slide else ''
        if actual.replace('\r\n','\n').strip() != spec.get('say','').replace('\r\n','\n').strip():
            raise ValueError(f'Saved notes differ from the source on {item["id"]}.')
        is_hidden = slide._element.get('show') in ('0', 'false')
        if is_hidden != item['hidden']: raise ValueError(f'Hidden state mismatch: {item["id"]}.')
        if is_hidden: hidden.append(i+1)
        texts = [sh.text.strip() for sh in slide.shapes if sh.has_text_frame]
        if item['label'] not in texts: raise ValueError(f'Page label missing or changed: {item["id"]}.')
        if item['role']=='main' and spec['layout']!='title' and sections and deck['meta'].get('navigation','auto')!='none':
            sec = spec.get('section')
            if not isinstance(sec,int) or not 0 <= sec < len(sections): raise ValueError(f'Invalid section: {item["id"]}.')
            if sections[sec].casefold() not in {t.casefold() for t in texts}:
                raise ValueError(f'Current section missing from native PowerPoint text: {item["id"]}.')
        if item['role']!='main' or item['id'] in seen: continue
        seen.add(item['id'])
        row = {'id':item['id'], 'page_label':item['label'], 'notes_sha256':hashlib.sha256(actual.encode()).hexdigest()}
        if strict:
            parsed = parse_spoken_notes(actual); script = parsed['SPOKEN SCRIPT']
            row.update(spoken_words=word_count(script) if word_timing_supported(script) else None,
                       source=parsed['SOURCE'], timing=parsed['TIMING'])
            markdown.extend([f'## {len(rows)+1}. {plain(spec["title"],facts)}', '', script, ''])
        rows.append(row)
    words = sum(r['spoken_words'] for r in rows) if strict and all(r['spoken_words'] is not None for r in rows) else None
    timing = estimate_timing(words, deck['meta'].get('timing')) if words is not None else None
    limit = deck['meta'].get('max_spoken_words')
    if limit is not None and (words is None or words > limit):
        raise ValueError(f'Spoken word limit cannot be met/verified: {words} versus {limit}.')
    warnings=[]
    if timing and deck['meta'].get('duration_seconds') and timing['estimated_seconds'][1] > deck['meta']['duration_seconds']:
        warnings.append('Estimated delivery exceeds the allotted talk time; revise or rehearse before delivery.')
    report={'pptx':str(pptx.resolve()),'sha256':hashlib.sha256(pptx.read_bytes()).hexdigest(),
            'status':'PASS','exported_pages':len(prs.slides),'main_slides':len(rows),
            'qa_slides':sum(p['role']=='qa' for p in plan),'hidden_pages':hidden,
            'structured_main_notes':bool(strict),'spoken_words':words,'timing_estimate':timing,
            'slides':rows,'warnings':warnings,'validation_scope':'Saved notes, page labels, current sections, order and hidden states; not native layout or scientific validation.'}
    if strict: pptx.with_name(pptx.stem+'-script.md').write_text('\n'.join(markdown),encoding='utf-8')
    pptx.with_name(pptx.stem+'-validation.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    return report

def main():
    p=argparse.ArgumentParser(description=__doc__);p.add_argument('project');p.add_argument('pptx')
    p.add_argument('--pages',action='store_true');p.add_argument('--require-scripts',action='store_true');a=p.parse_args()
    r=verify(a.project,a.pptx,a.pages,a.require_scripts)
    print(f"Verified {r['main_slides']} main slides, {r['qa_slides']} Q&A, {len(r['hidden_pages'])} hidden pages; spoken words: {r['spoken_words']}.")
    for w in r['warnings']: print('WARNING:',w)

if __name__=='__main__': main()
