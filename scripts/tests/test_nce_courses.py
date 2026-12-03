import contextlib
import importlib.util
import io
import json
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace

SPEC = importlib.util.spec_from_file_location("nce_courses", Path(__file__).parents[1] / "nce_courses.py")
nce = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(nce)


class CourseTests(unittest.TestCase):
    def test_two_learning_sentences_in_one_recording(self):
        rows = [{"id": "a", "text": "Stay.", "translation": "留下。"},
                {"id": "b", "text": "Wait!", "translation": "稍等！"}]
        fragments = [{"number": 1, "text": "Stay. Wait!"}]
        self.assertEqual([s["fragment"] for s in nce.match_existing(fragments, rows)], [1, 1])
        with self.assertRaises(ValueError):
            nce.match_existing(fragments, rows[:1])

    def test_submit_resume_and_reject_stale_response(self):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp)
            lesson = "nce3-l01"
            sid = lesson + "-v1-s01"
            args = SimpleNamespace(work=work, lesson_id=lesson, response=work/"reply.json", skip=[])
            source = dict(lessonId=lesson, title="Fixture", audio="01.mp3", audioSha256="fixture",
                          sentences=[dict(id=sid, text="Stay.", translation="留下。", fragment=1)])
            folder = work / lesson
            nce.save(folder/"source.json", source)
            reply = dict(lessonId=lesson, sourceSha256=nce.sha(nce.encoded(source)),
                         annotations=[dict(sentenceId=sid, focus="stay", explanation="祈使句",
                                           meaning="留下", kind="vocabulary")],
                         questions=[dict(sentenceId=sid, prompt="Choose.", options=["stay", "leave"],
                                         answerIndex=0, explanation="stay 表示留下。")])
            nce.save(args.response, reply)
            with contextlib.redirect_stdout(io.StringIO()) as output:
                nce.submit(args)
                nce.next_lesson(args)
            self.assertEqual(json.loads(output.getvalue().splitlines()[-1])["status"], "complete")
            before = (folder/"draft.json").read_bytes()
            reply["questions"][0]["answerIndex"] = 8
            nce.save(args.response, reply)
            with self.assertRaises(ValueError):
                nce.submit(args)
            self.assertEqual((folder/"draft.json").read_bytes(), before)
            source["audioSha256"] = "new-track"
            nce.save(folder/"source.json", source)
            with contextlib.redirect_stdout(io.StringIO()) as output:
                nce.next_lesson(args)
            self.assertEqual(json.loads(output.getvalue())["lessonId"], lesson)
            with self.assertRaises(ValueError):
                nce.submit(args)
