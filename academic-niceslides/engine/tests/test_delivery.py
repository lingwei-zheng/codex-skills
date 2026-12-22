"""Behavioral checks for delivery metadata and actual saved PowerPoint notes."""
import copy
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from delivery import slide_plan, parse_spoken_notes, word_count, estimate_timing, reveal_count
from verify_pptx import verify
from pptx import Presentation
from pptx.util import Inches

NOTES = "SPOKEN SCRIPT:\nWe examined the estimates.\n\nSOURCE: Example, table.\n\nTIMING: About ten seconds, including pauses."

class DeliveryTests(unittest.TestCase):
    def setUp(self):
        self.deck = {'meta': {'sections':['Methods'], 'notes_format':'spoken'}, 'slides':[
            {'id':'title', 'layout':'title', 'title':'Research question', 'say':NOTES},
            {'id':'method', 'layout':'flow', 'section':0, 'title':'Study design', 'say':NOTES,
             'steps':[{'t':'Repeated observations', 'at':1}]},
            {'id':'qa', 'layout':'title', 'role':'qa', 'title':'Questions'},
            {'id':'backup', 'layout':'flow', 'role':'backup', 'title':'Full estimates'}]}

    def save_fixture(self, folder, pages=False):
        (folder/'deck.json').write_text(json.dumps(self.deck), encoding='utf-8')
        (folder/'facts.json').write_text('{}', encoding='utf-8')
        prs=Presentation()
        for s,p in zip(self.deck['slides'], slide_plan(self.deck)):
            for _ in range(reveal_count(s)+1 if pages else 1):
                sl=prs.slides.add_slide(prs.slide_layouts[6]);sl._element.cSld.set('name',s['id'])
                if p['hidden']: sl._element.set('show','0')
                for y,text in enumerate([p['label'],'Methods']):
                    sl.shapes.add_textbox(Inches(1), Inches(y+1), Inches(5), Inches(1)).text=text
                if s.get('say'): sl.notes_slide.notes_text_frame.text=s['say']
        dest=folder/'deck.pptx';prs.save(dest);return dest

    def test_roles_number_only_main_and_preserve_backup_choices(self):
        p=slide_plan(self.deck)
        self.assertEqual([x['label'] for x in p],['1/2','2/2','Q&A','B1'])
        self.assertEqual([x['hidden'] for x in p],[False,False,False,True])
        self.deck['slides'][-1]['hidden']=False
        self.assertFalse(slide_plan(self.deck)[-1]['hidden'])

    def test_invalid_role_id_and_hidden_main_rejected(self):
        for mutation in ({'role':'appendix'},{'hidden':True,'role':'main'},{'id':'title'}):
            d=copy.deepcopy(self.deck);d['slides'][1].update(mutation)
            with self.assertRaises(ValueError):slide_plan(d)

    def test_legacy_roles_and_reveal_steps(self):
        self.deck['slides'][-1].pop('role');self.deck['slides'][-1]['hidden']=True
        self.deck['slides'][2].pop('role');self.deck['slides'][2]['page_label']='Q&A'
        self.assertEqual([p['role'] for p in slide_plan(self.deck)],['main','main','qa','backup'])
        self.assertEqual(reveal_count(self.deck['slides'][1]),1)

    def test_notes_contract_rejects_duplicate_or_extra_drafts(self):
        self.assertEqual(parse_spoken_notes(NOTES)['SPOKEN SCRIPT'],'We examined the estimates.')
        for bad in (NOTES+'\nSPOKEN SCRIPT: Second version.', NOTES+'\nPRESENTER DETAIL: Extra.',
                    'Instructions first\n'+NOTES,NOTES.replace('SOURCE: Example, table.','SOURCE:')):
            with self.assertRaises(ValueError):parse_spoken_notes(bad)
        self.assertEqual(word_count("We're using one-minute locations and 4,683 responses."),7)

    def test_rehearsal_calibration_avoids_double_counting_pauses(self):
        full={'rehearsal':{'words':600,'seconds':360,'includes_pauses':True},'extra_pause_seconds':[10,20]}
        self.assertEqual(estimate_timing(1000,full)['estimated_seconds'],[610,620])
        with self.assertRaises(ValueError):estimate_timing(1000,{**full,'pause_seconds':80})
        reading={'rehearsal':{'words':600,'seconds':360,'includes_pauses':False},'pause_seconds':[75,90]}
        self.assertEqual(estimate_timing(1000,reading)['estimated_seconds'],[675,690])
        with self.assertRaises(ValueError):estimate_timing(1000,{**full,'reference_wpm':100})
        for rate in (0,-1,float('nan'),True):
            with self.assertRaises(ValueError):estimate_timing(100,{'reference_wpm':rate})

    def test_saved_notes_and_script_exclude_qa_backup_and_reveal_duplicates(self):
        for pages in (False,True):
            with tempfile.TemporaryDirectory() as d:
                folder=Path(d);dest=self.save_fixture(folder,pages)
                result=verify(folder,dest,pages=pages)
                self.assertEqual(result['main_slides'],2)
                self.assertEqual(result['spoken_words'],8)
                self.assertEqual(result['qa_slides'],1)
                self.assertEqual(len(result['hidden_pages']),1)
                script=dest.with_name('deck-script.md').read_text(encoding='utf-8')
                self.assertEqual(script.count('We examined the estimates.'),2)
                self.assertNotIn('SOURCE',script)

    def test_object_title_and_chinese_script_round_trip(self):
        slide = self.deck['slides'][1]
        slide['title'] = {'t': 'Study\n[s|design]', 'size': -1}
        slide['say'] = NOTES.replace('We examined the estimates.', '我们检查了估计值。')
        with tempfile.TemporaryDirectory() as d:
            folder = Path(d)
            result = verify(folder, self.save_fixture(folder))
            script = (folder/'deck-script.md').read_text(encoding='utf-8')
            self.assertIn('## 2. Study design\n\n我们检查了估计值。', script)
            self.assertIsNone(result['spoken_words'])

    def test_saved_notes_hidden_or_label_corruption_is_detected(self):
        for corruption in ('notes','hidden','label','section','order'):
            with tempfile.TemporaryDirectory() as d:
                folder=Path(d);dest=self.save_fixture(folder);prs=Presentation(dest)
                if corruption=='notes':prs.slides[0].notes_slide.notes_text_frame.text='Lost script'
                if corruption=='hidden':prs.slides[-1]._element.set('show','1')
                if corruption=='label':prs.slides[0].shapes[0].text='1/9'
                if corruption=='section':prs.slides[1].shapes[1].text='Results'
                if corruption=='order':prs.slides[0]._element.cSld.set('name','wrong')
                prs.save(dest)
                with self.assertRaises(ValueError):verify(folder,dest)

    def test_word_cap_fails_before_writing_deliverables(self):
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d);self.deck['meta']['max_spoken_words']=7;dest=self.save_fixture(folder)
            with self.assertRaises(ValueError):verify(folder,dest)
            self.assertFalse(dest.with_name('deck-script.md').exists())

    def test_legacy_notes_preserved_without_structured_script(self):
        self.deck['meta'].pop('notes_format')
        for s in self.deck['slides'][:2]:s['say']='Legacy presentation notes.'
        with tempfile.TemporaryDirectory() as d:
            folder=Path(d);dest=self.save_fixture(folder);r=verify(folder,dest)
            self.assertFalse(r['structured_main_notes']);self.assertIsNone(r['spoken_words'])

if __name__=='__main__': unittest.main()
