"""Exercise the packed offline editor using the normal Chrome/Playwright setup."""
import asyncio
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from playwright.async_api import async_playwright

ENGINE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ENGINE))
import chrome


class EditorTests(unittest.TestCase):
    def test_coefficient_domain_preserves_intervals(self):
        chart = {'kind': 'coef', 'ticks': [0, 1], 'xmin': -1, 'xmax': 3,
                 'rows': [{'b': 'est', 'lo': 'lower', 'hi': 'upper'}]}
        deck = {'meta': {'short': 'Study'}, 'slides': [
            {'id': 'effect', 'layout': 'fig', 'title': 'Effect', 'chart': chart}]}
        facts = {key: {'value': v} for key, v in [('lower', -1), ('est', 1), ('upper', 3)]}
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder)
            (path/'facts.json').write_text(json.dumps(facts), encoding='utf-8')
            for xmax, error in [(3, None), (2, 'interval endpoint'), (-1, 'xmin < xmax')]:
                with self.subTest(xmax=xmax):
                    chart['xmax'] = xmax
                    (path/'deck.json').write_text(json.dumps(deck), encoding='utf-8')
                    result = subprocess.run([sys.executable, '-X', 'utf8', str(ENGINE/'build.py'),
                                             folder, '--styles', 'plate'], capture_output=True, text=True)
                    self.assertEqual(result.returncode == 0, error is None, result.stderr)
                    if error:
                        self.assertIn(error, result.stderr)

    def test_bilingual_title_edit(self):
        deck = {'meta': {'short': 'Study'}, 'slides': [
            {'id': 'cover', 'layout': 'title', 'say': '中文演讲备注',
             'title': {'t': 'Study design', 'size': -1}}]}
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder)
            (path/'deck.json').write_text(json.dumps(deck), encoding='utf-8')
            (path/'facts.json').write_text('{}', encoding='utf-8')
            subprocess.run([sys.executable, '-X', 'utf8', str(ENGINE/'build.py'), folder,
                            '--styles', 'plate', '--open', 'edit'], check=True)
            asyncio.run(self.check_editor(path/'out/deck.html'))

    async def check_editor(self, path):
        async with async_playwright() as pw:
            browser = await chrome.launch(pw)
            page = await browser.new_page(viewport={'width': 1920, 'height': 1080})
            await page.goto(path.as_uri())
            slide = page.locator('#stage .slide.cur')
            self.assertEqual(await slide.get_attribute('lang'), 'en')
            title = slide.locator('h1')
            await title.click()
            for state in ({'isComposing': True}, {'keyCode': 229}):
                await title.dispatch_event('keydown', {'key': 'Enter', **state})
                self.assertEqual(await title.get_attribute('contenteditable'), 'true')
            await page.keyboard.press('Control+End')
            await page.keyboard.press('Shift+Enter')
            await page.keyboard.insert_text('研究设计')
            await page.keyboard.press('Enter')
            self.assertEqual(await slide.get_attribute('lang'), 'zh')
            self.assertEqual(await title.locator('br').count(), 1)
            saved = await page.evaluate('JSON.parse(deckJSON()).slides[0]')
            self.assertEqual(saved['title'], {'t': 'Study design\n研究设计', 'size': -1})
            self.assertEqual(saved['say'], '中文演讲备注')
            await browser.close()
