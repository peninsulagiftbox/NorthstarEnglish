import importlib.util
import os
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch

spec = importlib.util.spec_from_file_location('content_extract', Path(__file__).parents[1] / 'extract-demo.py')
content = importlib.util.module_from_spec(spec)
spec.loader.exec_module(content)


class ContentSafetyTest(unittest.TestCase):
    def test_literal_parser_rejects_executable_expressions(self):
        self.assertEqual([{'key': 'value', 'point': 5}], content.literal_array("const SAMPLE=[{key:'value',point:5}];", 'SAMPLE'))
        with self.assertRaises((ValueError, SyntaxError)):
            content.literal_array("const SAMPLE=[__import__('os').system('false')];", 'SAMPLE')

    def test_frozen_write_keeps_matching_file_inode_and_mtime(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'lesson.json'
            content.write_frozen(path, b'original')
            os.utime(path, ns=(1_000_000_000, 1_000_000_000))
            before = path.stat()
            content.write_frozen(path, b'original')
            after = path.stat()
            self.assertEqual(before.st_ino, after.st_ino)
            self.assertEqual(before.st_mtime_ns, after.st_mtime_ns)

    def test_frozen_write_refuses_changed_existing_version(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'lesson.json'
            content.write_frozen(path, b'original')
            with self.assertRaises(ValueError) as raised:
                content.write_frozen(path, b'replacement')
            self.assertEqual(
                'Refuse to overwrite changed frozen content: lesson.json; create a new version',
                str(raised.exception),
            )
            self.assertEqual(b'original', path.read_bytes())

    def test_frozen_write_publishes_complete_file_and_cleans_up(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'lesson.json'
            content.write_frozen(path, b'original')
            self.assertEqual(b'original', path.read_bytes())
            self.assertEqual([path], list(path.parent.iterdir()))

    def test_frozen_write_cleans_up_on_sync_failure_and_can_retry(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory) / 'lesson.json'
            with patch('os.fsync', side_effect=OSError('simulated sync failure')):
                with self.assertRaisesRegex(OSError, 'simulated sync failure'):
                    content.write_frozen(path, b'original')
            self.assertFalse(path.exists())
            self.assertEqual([], list(path.parent.iterdir()))

            content.write_frozen(path, b'original')
            self.assertEqual(b'original', path.read_bytes())
            self.assertEqual([path], list(path.parent.iterdir()))

    def test_frozen_write_preserves_concurrent_winner(self):
        link = os.link
        for winner in (b'original', b'different'):
            with self.subTest(winner=winner), tempfile.TemporaryDirectory() as directory:
                path = Path(directory) / 'lesson.json'

                def publish_competitor_then_link(source, target):
                    target.write_bytes(winner)
                    link(source, target)

                with patch('os.link', side_effect=publish_competitor_then_link):
                    if winner == b'original':
                        content.write_frozen(path, b'original')
                    else:
                        with self.assertRaisesRegex(ValueError, 'Refuse to overwrite changed frozen content'):
                            content.write_frozen(path, b'original')
                self.assertEqual(winner, path.read_bytes())
                self.assertEqual([path], list(path.parent.iterdir()))
