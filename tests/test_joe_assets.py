import struct
import unittest
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / 'assets'

class JoeAssetTests(unittest.TestCase):
    def test_graphics_layouts(self):
        self.assertEqual(len((ASSETS / 'display/logo-planes.bin').read_bytes()), 0x4000)
        self.assertEqual(len((ASSETS / 'display/scroll-font-planes.bin').read_bytes()), 2*0x1a40)

    def test_scroll_text_glyphs(self):
        text = (ASSETS / 'scrolltext.txt').read_bytes()
        self.assertTrue(text)
        self.assertTrue(all(32 <= c <= 91 for c in text))

    def test_soundtracker_module(self):
        score = (ASSETS / 'audio/bluesong-score.bin').read_bytes()
        samples = (ASSETS / 'audio/bluesong-samples.s8').read_bytes()
        self.assertEqual(score[:20].rstrip(b'\0'), b'bluesong')
        orders = score[472:472+score[470]]
        self.assertEqual(len(orders), 31)
        self.assertEqual(len(score), 600 + (max(orders)+1)*1024)
        self.assertEqual(sum(struct.unpack_from('>H', score, 42+i*30)[0]*2 for i in range(15)), len(samples))
        self.assertEqual((ASSETS / 'preview/bluesong.mod').read_bytes(), score+samples)

if __name__ == '__main__':
    unittest.main()
