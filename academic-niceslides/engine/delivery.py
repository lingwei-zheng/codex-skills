"""Presentation roles, spoken notes and rehearsal calibration shared by CLI checks."""
import math
import re

HEADINGS = ('SPOKEN SCRIPT', 'SOURCE', 'TIMING')

def slide_role(slide):
    return slide.get('role') or ('backup' if slide.get('hidden') else 'qa' if slide.get('page_label') == 'Q&A' else 'main')

def slide_hidden(slide):
    return slide.get('hidden', slide_role(slide) == 'backup')

def slide_plan(deck):
    """Legacy slides remain main; explicit hidden pages are treated as backups."""
    slides = deck['slides']; roles = [slide_role(s) for s in slides]
    main_total = roles.count('main'); main = backup = qa = 0; plan = []
    ids = [s.get('id') for s in slides]
    if not all(isinstance(i, str) and i for i in ids) or len(set(ids)) != len(ids):
        raise ValueError('Every slide needs a unique, nonempty id.')
    for index, (s, role) in enumerate(zip(slides, roles)):
        if role not in ('main', 'qa', 'backup'):
            raise ValueError(f'Unknown slide role on {s["id"]}: {role}')
        if not isinstance(slide_hidden(s), bool):
            raise ValueError(f'hidden must be boolean: {s["id"]}')
        if role == 'main' and slide_hidden(s):
            raise ValueError(f'Hidden supplemental slides should use role=backup: {s["id"]}')
        if role == 'main': main += 1; label = f'{main}/{main_total}'
        elif role == 'backup': backup += 1; label = f'B{backup}'
        else: qa += 1; label = 'Q&A' if roles.count('qa') == 1 else f'Q&A {qa}'
        plan.append(dict(index=index, id=s['id'], role=role, hidden=slide_hidden(s),
                         label=s.get('page_label') or label, main_index=main if role == 'main' else None))
    return plan

def reveal_count(slide):
    if slide['layout'] == 'title': return 0
    def walk(value):
        if isinstance(value, dict):
            yield value.get('at', 0)
            for v in value.values(): yield from walk(v)
        elif isinstance(value, list):
            for v in value: yield from walk(v)
    counts = [x for x in walk(slide) if isinstance(x, int)]
    if slide.get('figure', {}).get('focus'): counts.append(slide['figure']['focus'].get('at', 1))
    return max([0] + counts)

def parse_spoken_notes(text):
    """Require one final script, one short source line and one approximate timing line."""
    text = text.replace('\r\n', '\n').replace('\r', '\n').strip()
    found = list(re.finditer(r'(?m)^([A-Z][A-Z ]+):[ \t]*', text))
    if [m.group(1) for m in found] != list(HEADINGS) or not text.startswith('SPOKEN SCRIPT:'):
        raise ValueError('Main spoken notes must contain SPOKEN SCRIPT, SOURCE, TIMING once, in that order.')
    parts = {}
    for i, match in enumerate(found):
        end = found[i+1].start() if i+1 < len(found) else len(text)
        parts[match.group(1)] = text[match.end():end].strip()
    if not all(parts.values()): raise ValueError('Spoken notes contain an empty section.')
    if '\n' in parts['SOURCE'] or '\n' in parts['TIMING']:
        raise ValueError('SOURCE and TIMING must each be one short line.')
    return parts

def word_count(text):
    """English/space-separated word count; contractions and hyphenated words count once."""
    return len(re.findall(r"\b\d+(?:[,.]\d+)*\b|\b[^\W\d_][\w]*(?:[’'–-][\w]+)*\b", text))

def word_timing_supported(text):
    return not bool(re.search(r'[\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]', text))

def _positive(value, name):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value) or value <= 0:
        raise ValueError(f'{name} must be a finite positive number.')
    return value

def _pause_range(value):
    vals = value if isinstance(value, list) else [value, value]
    if len(vals) != 2 or any(isinstance(v, bool) or not isinstance(v, (int, float)) or not math.isfinite(v) or v < 0 for v in vals) or vals[1] < vals[0]:
        raise ValueError('Pause budget must be a nonnegative number or [low, high] range.')
    return vals

def estimate_timing(words, settings):
    """A timed full rehearsal already contains its original pauses; add only extra pauses."""
    if not settings: return None
    if 'rehearsal' in settings and 'reference_wpm' in settings:
        raise ValueError('Use one timing calibration: rehearsal or reference_wpm.')
    if 'rehearsal' in settings:
        r = settings['rehearsal']
        _positive(r.get('words'), 'rehearsal.words'); _positive(r.get('seconds'), 'rehearsal.seconds')
        if not isinstance(r.get('includes_pauses'), bool):
            raise ValueError('Specify whether the measured rehearsal includes pauses.')
        base = words * r['seconds'] / r['words']
        if r['includes_pauses']:
            if 'pause_seconds' in settings:
                raise ValueError('A full rehearsal already includes pauses. Use extra_pause_seconds only for additional pauses.')
            pause = _pause_range(settings.get('extra_pause_seconds', 0)); basis = 'full rehearsal'
        else:
            if 'extra_pause_seconds' in settings:
                raise ValueError('A pure-reading reference uses pause_seconds for the full pause budget.')
            pause = _pause_range(settings.get('pause_seconds', 0)); basis = 'pure-reading rehearsal'
    elif 'reference_wpm' in settings:
        base = words * 60 / _positive(settings['reference_wpm'], 'reference_wpm')
        if 'extra_pause_seconds' in settings: raise ValueError('reference_wpm uses pause_seconds.')
        pause = _pause_range(settings.get('pause_seconds', 0)); basis = 'provisional reading rate'
    else:
        return None
    return {'basis': basis, 'estimated_seconds': [round(base+p) for p in pause], 'is_measured_final_rehearsal': False}
