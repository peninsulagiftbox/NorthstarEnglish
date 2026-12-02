#!/usr/bin/env python3
"""Assemble pending human review material without distributing local-only audio."""
from hashlib import sha256
import json
from pathlib import Path
import sys

STATUS = "HUMAN_CONTENT_REVIEW_NOT_VERIFIED"


def digest(value):
    return sha256(value).hexdigest()


def package(original, teaching, target):
    raw = json.loads((original / "package.json").read_text())
    course = json.loads((teaching / "package.json").read_text())
    proofreading = json.loads((original / "manifest.json").read_text())["proofreading"]
    assert raw["lesson"]["kind"] == course["lesson"]["kind"] == "original"
    assert all(source["reviewStatus"] == "pending_review" for source in raw["sources"])
    assert proofreading["status"] == "unreviewed"
    original_text = proofreading["rawTranscript"]
    corrected_text = proofreading["correctedTranscript"]
    assert digest(original_text.encode()) == proofreading["sourceSha256"]
    assert digest(corrected_text.encode()) == proofreading["correctedSha256"]
    target.mkdir(parents=True, exist_ok=False)
    (target / "original.txt").write_text(original_text)
    (target / "corrected.txt").write_text(corrected_text)
    media = []
    for asset in raw["audioAssets"]:
        relative = Path(asset["storageKey"])
        assert not relative.is_absolute() and ".." not in relative.parts
        audio = original / relative
        data = audio.read_bytes()
        assert digest(data) == asset["sha256"]
        media.append(dict(id=asset["id"], path=str(relative), sha256=asset["sha256"],
                          byteSize=len(data), durationMs=asset["durationMs"]))
    items = [
        {key: exercise[key] for key in ("id", "prompt", "options", "answerKey", "explanation") if key in exercise}
        for exercise in course["exercises"] if "answerKey" in exercise
    ]
    records = dict(status=STATUS, lesson=raw["lesson"], teachingVersion=course["version"]["id"],
        rawTranscriptSha256=proofreading["sourceSha256"], correctedTranscriptSha256=proofreading["correctedSha256"],
        sources=raw["sources"], media=media,
        timeline=[{key: sentence[key] for key in ("id","sequence","text","audioAssetId","startMs","endMs")}
                  for sentence in raw["sentences"]],
        exercises=items, signature=dict(reviewer=None, reviewedAt=None, revision=None,
                                        rightsApproved=None, timelineApproved=None, questionsApproved=None))
    (target / "review.json").write_text(json.dumps(records, ensure_ascii=False, indent=2) + "\n")


if __name__ == "__main__":
    originals, teaching, destination = map(Path, sys.argv[1:])
    for course in ("a", "b"):
        package(originals / course, teaching / course, destination / course)
