#!/usr/bin/env python3
"""Prepare local NCE sources and assemble Gemini-authored lesson drafts."""
import argparse
import hashlib
import json
import re
import subprocess
import unicodedata
import wave
import shutil
import sys
import tempfile
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path.home() / "Downloads/WebsiteDownload/Kuake"
WORK = ROOT / ".local/nce-courses"
COUNTS = {2: 96, 3: 60}
MEMBER = re.compile(r"第(\d+)课[－-](.+)/第(\d+)句\.lrc$", re.I)
TIMED = re.compile(r"^\[\d+:\d+(?:\.\d+)?\](.*)$")


def read(path):
    return json.loads(path.read_text(encoding="utf-8"))


def encoded(obj):
    return (json.dumps(obj, ensure_ascii=False, indent=2) + "\n").encode()


def sha(data):
    return hashlib.sha256(data).hexdigest()


def save(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as stream:
        temporary = Path(stream.name)
        try:
            stream.write(encoded(obj))
            stream.close()
            temporary.replace(path)
        finally:
            temporary.unlink(missing_ok=True)


def prepare(args):
    errors = []
    for book in ([args.book] if args.book else COUNTS):
        try:
            prepare_book(args, book, errors)
        except (OSError, ValueError, subprocess.CalledProcessError) as error:
            errors.append(f"新概念{book}: {error}")
    if errors:
        raise ValueError("\n".join(errors))


def prepare_book(args, book, errors):
    root = args.source / f"新概念{book}"
    archives = list(root.glob("*逐句听力强化mp3.rar"))
    if len(archives) != 1:
        raise ValueError(f"需要唯一的逐句听力强化 RAR，找到 {len(archives)} 个")
    archive = archives[0]
    tracks = defaultdict(list)
    for track in (root / f"音频/第{book}册MP3音频/第{book}册英音").glob("*.mp3"):
        match = re.match(r"(\d+)[－-]", track.name)
        if match:
            tracks[int(match[1])].append(track)
    lessons = [args.lesson] if args.lesson else range(1, COUNTS[book] + 1)
    selected = f"{args.lesson:02d}" if args.lesson else "*"
    with tempfile.TemporaryDirectory() as tmp:
        subprocess.run(["bsdtar", "-xf", str(archive.resolve()), "-C", tmp,
                        f"*听力强化·中英/第{selected}课*/第*句.lrc"], check=True)
        members = defaultdict(list)
        for file in Path(tmp).rglob("*.lrc"):
            match = MEMBER.fullmatch(f"{file.parent.name}/{file.name}")
            if match:
                members[int(match[1])].append((int(match[3]), file))
        for number in lessons:
            lesson = f"nce{book}-l{number:02d}"
            try:
                if len(tracks[number]) != 1:
                    raise ValueError("整课英音缺失或重复")
                items = sorted(members[number])
                if not items or [i for i, _ in items] != list(range(1, len(items) + 1)):
                    raise ValueError("LRC 缺失、重号或不连续")
                source = lesson_source(lesson, items, tracks[number][0], root, archive, Path(tmp))
                path = args.work / lesson / "source.json"
                if path.exists() and read(path) == source:
                    print(lesson, "unchanged")
                else:
                    save(path, source)
                    print(lesson, "prepared")
            except (OSError, ValueError) as error:
                errors.append(f"{lesson}: {error}")


def lesson_source(lesson, items, track, root, archive, tmp):
    fragments = []
    sentences = []
    for index, path in items:
        raw = path.read_bytes()
        lines = [m[1].strip() for line in raw.decode("utf-8-sig").splitlines()
                 if (m := TIMED.fullmatch(line.strip())) and m[1].strip()]
        if len(lines) != 2 or not re.search("[A-Za-z]", lines[0]) or not re.search("[一-龥]", lines[1]):
            raise ValueError(f"{path.name} 双语格式需核对")
        fragments.append(dict(number=index, member=path.relative_to(tmp).as_posix(),
                              sha256=sha(raw), text=lines[0], translation=lines[1]))
        sentences.append(dict(id=f"{lesson}-v1-s{index:02d}", fragment=index,
                              text=lines[0], translation=lines[1]))
    sample = ROOT / "content/nce2-l01/v1/package.json"
    if lesson == "nce2-l01" and sample.exists():
        sentences = match_existing(fragments, read(sample)["sentences"])
    return dict(lessonId=lesson, title=re.sub(r"^\d+[－-]", "", track.stem),
                archive=archive.name, audio=track.relative_to(root).as_posix(),
                audioSha256=sha(track.read_bytes()), fragments=fragments, sentences=sentences)


def match_existing(fragments, existing):
    def words(text):
        return re.findall("[a-z0-9]+", text.lower())

    mapped = []
    for fragment in fragments:
        remaining = words(fragment["text"])
        while remaining:
            if len(mapped) >= len(existing):
                raise ValueError("归档正文多于样课")
            row = existing[len(mapped)]
            tokens = words(row["text"])
            if not tokens or remaining[:len(tokens)] != tokens:
                raise ValueError(f"片段 {fragment['number']} 与样课分句不一致")
            remaining = remaining[len(tokens):]
            mapped.append(dict(id=row["id"], fragment=fragment["number"],
                               text=row["text"], translation=row["translation"]))
    if len(mapped) != len(existing):
        raise ValueError("样课末句与归档不一致")
    return mapped


def submit(args):
    source = read(args.work / args.lesson_id / "source.json")
    result = read(args.response)
    digest = sha(encoded(source))
    if result["sourceSha256"] != digest or result["lessonId"] != source["lessonId"]:
        raise ValueError("回复对应的课程或源文件版本不匹配")
    rows = result["annotations"]
    choices = result["questions"]
    expected = [s["id"] for s in source["sentences"]]
    if not isinstance(rows, list) or [r["sentenceId"] for r in rows] != expected:
        raise ValueError("annotations 应按原顺序完整覆盖每个学习句")
    sentences = []
    knowledge = []
    exercises = []
    for row, sentence in zip(rows, source["sentences"]):
        for field in ("focus", "explanation", "meaning"):
            nonempty(row[field], field)
        if row["kind"] not in ("vocabulary", "collocation", "pattern", "grammar"):
            raise ValueError("无效知识点类型")
        sid = sentence["id"]
        sentences.append(dict(sentence, focus=row["focus"], explanation=row["explanation"]))
        knowledge.append(dict(id=f"{sid}-k", sentenceId=sid, kind=row["kind"], term=row["focus"], meaning=row["meaning"]))
        exercises.append(dict(id=f"{sid}-d", kind="dictation", sentenceIds=[sid]))
    if not isinstance(choices, list) or not choices:
        raise ValueError("至少需要一道选择题")
    for i, q in enumerate(choices, 1):
        sid, options, answer = q["sentenceId"], q["options"], q["answerIndex"]
        if sid not in expected or not isinstance(options, list) or not 2 <= len(options) <= 8:
            raise ValueError(f"第 {i} 题的依据句或选项有误")
        if type(answer) is not int or not 0 <= answer < len(options):
            raise ValueError(f"第 {i} 题的答案越界")
        for value in options + [q["prompt"], q["explanation"]]:
            nonempty(value, f"第 {i} 题")
        if len({o.strip().casefold() for o in options}) != len(options):
            raise ValueError(f"第 {i} 题选项重复")
        exercises.append(dict(id=f"{args.lesson_id}-q{i:02d}", kind="quiz_choice",
                              sentenceIds=[sid], knowledgeId=f"{sid}-k", options=options,
                              prompt=q["prompt"], answerIndex=answer, explanation=q["explanation"]))
    draft = dict(lessonId=source["lessonId"], title=source["title"], sourceSha256=digest,
                 status="draft", rightsStatus="pending_review", alignmentStatus="needs_review",
                 audio=source["audio"], audioSha256=source["audioSha256"],
                 sentences=sentences, knowledge=knowledge, exercises=exercises)
    dest = args.work / args.lesson_id / "draft.json"
    save(dest, draft)
    print(dest)


def nonempty(value, name):
    if not isinstance(value, str) or not value.strip():
        raise ValueError(f"{name} 需要非空文本")


def next_lesson(args):
    paths = sorted(args.work.glob("nce[23]-l[0-9][0-9]/source.json"))
    if not paths:
        raise ValueError("请先运行 prepare")
    for path in paths:
        if path.parent.name in args.skip:
            continue
        source = read(path)
        digest = sha(encoded(source))
        draft = path.with_name("draft.json")
        if draft.exists() and read(draft).get("sourceSha256") == digest:
            continue
        print(json.dumps(dict(lessonId=source["lessonId"], sourceSha256=digest,
                              title=source["title"], sentences=source["sentences"]),
                         ensure_ascii=False))
        return
    print(json.dumps({"status": "deferred" if args.skip else "complete", "preparedLessons": len(paths), "skipped": args.skip}))


def review_form(source, draft):
    return dict(lessonId=source["lessonId"], draftSha256=sha(encoded(draft)),
                reviewer="", reviewedAt="", rightsScope="", textProof="", audioProof="",
                alignmentMethod="", intervals=[
                    dict(sentenceId=row["id"], startMs=None, endMs=None)
                    for row in draft["sentences"]])


def export_package(args):
    folder = args.work / args.lesson_id
    source, draft = read(folder / "source.json"), read(folder / "draft.json")
    if draft["sourceSha256"] != sha(encoded(source)):
        raise ValueError("素材已变化，请重新生成教学草稿")
    form = review_form(source, draft)
    if args.command == "review-form":
        print(encoded(form).decode(), end="")
        return
    review = read(args.review)
    if (review["draftSha256"], review["lessonId"]) != (form["draftSha256"], form["lessonId"]):
        raise ValueError("审校记录与本课草稿版本不匹配")
    for key in ("reviewer", "reviewedAt", "rightsScope", "textProof", "audioProof", "alignmentMethod"):
        nonempty(review[key], key)
    spans = review["intervals"]
    if [r["sentenceId"] for r in spans] != [s["id"] for s in draft["sentences"]]:
        raise ValueError("整轨时间表必须逐句覆盖本课")
    for row in spans:
        if type(row["startMs"]) != int or type(row["endMs"]) != int:
            raise ValueError("请填写人工核对的毫秒区间")
    dest = folder / "package"
    if dest.exists():
        raise ValueError(f"已存在课程包 {dest}，请使用新的工作目录制作修订稿")
    with tempfile.TemporaryDirectory(dir=folder) as temp:
        stage = Path(temp) / "package"
        stage.mkdir()
        assemble(source, draft, review, args.source, stage)
        subprocess.run([sys.executable, str(ROOT / "scripts/northstar-content.py"),
                        "validate", str(stage)], check=True)
        stage.rename(dest)
    print(dest)


def assemble(source, draft, review, root, stage):
    lesson = source["lessonId"]
    book, number = map(int, re.fullmatch(r"nce(\d)-l(\d+)", lesson).groups())
    version = lesson + "-v1"
    audio_id = version + "-a1"
    media = stage / "media" / "1.mp3"
    media.parent.mkdir()
    shutil.copyfile(root / f"新概念{book}" / source["audio"], media)
    audio_hash = sha(media.read_bytes())
    if audio_hash != source["audioSha256"]:
        raise ValueError("整课英音已变化，请重新 prepare 并复核时间轴")
    with tempfile.TemporaryDirectory() as tmp:
        pcm = Path(tmp) / "decoded.wav"
        subprocess.run(["/usr/bin/afconvert", "-f", "WAVE", "-d", "LEI16@16000",
                        "-c", "1", str(media), str(pcm)], check=True)
        with wave.open(str(pcm)) as wav:
            duration = wav.getnframes() * 1000 // wav.getframerate()
    text = "".join(unicodedata.normalize("NFC", s["text"]).strip() + "\n" for s in draft["sentences"])
    transcript = stage / "transcript.txt"
    transcript.write_bytes(text.encode())
    text_hash = sha(text.encode())
    sources, inventory = [], {}
    reviewed = dict(reviewer=review["reviewer"], reviewedAt=review["reviewedAt"])
    for medium, file, digest in [("text", transcript, text_hash), ("audio", media, audio_hash)]:
        license_id = f"{version}-{medium}"
        sources.append(dict(id=license_id, medium=medium, sourceType="licensed",
                            sourceRef=file.relative_to(stage).as_posix(), sha256=digest,
                            rightsScope=review["rightsScope"], reviewStatus="confirmed",
                            proofRef=review[medium + "Proof"], **reviewed))
        inventory[license_id] = dict(originalFilename=file.name, byteSize=file.stat().st_size,
                                     sha256=digest, createdAt=review["reviewedAt"],
                                     reviewedAt=review["reviewedAt"], expiresAt=None)
    sentences, knowledge, exercises, quiz = [], [], [], []
    for i, (s, span) in enumerate(zip(draft["sentences"], review["intervals"]), 1):
        sentences.append(dict(id=s["id"], sequence=i, stableKey=f"sentence-{i:02d}",
                              paragraphId=version+"-p1", speaker="", text=s["text"],
                              translation=s["translation"], explanation=s["explanation"], focus=s["focus"],
                              audioAssetId=audio_id, startMs=span["startMs"], endMs=span["endMs"]))
    for k in draft["knowledge"]:
        knowledge.append(dict(conceptId=k["id"], occurrenceId=k["id"]+"-o", kind=k["kind"],
                              canonicalKey=" ".join(unicodedata.normalize("NFC", k["term"]).split()),
                              senseKey=k["id"], term=k["term"], meaning=k["meaning"], sentenceId=k["sentenceId"]))
    for e in draft["exercises"]:
        choice = e["kind"] == "quiz_choice"
        options = [dict(id=f"o{i}", text=v) for i, v in enumerate(e.get("options", []))]
        exercises.append(dict(id=e["id"], kind=e["kind"], sentenceIds=e["sentenceIds"],
                              occurrenceIds=[e["knowledgeId"]+"-o"] if choice else [],
                              prompt=e.get("prompt", "Listen and write."), options=options,
                              answerKey=options[e["answerIndex"]]["id"] if choice else None,
                              explanation=e.get("explanation", "")))
        if choice:
            quiz.append(e["id"])
    package = dict(schemaVersion="northstar.content.core.v1", packageId=version+"-package",
                   book=dict(id=f"nce-book-{book}", catalogKey=f"nce-{book}",
                             editionLabel="1997 revised (catalog metadata only)", title=f"新概念英语第{book}册"),
                   lesson=dict(id=lesson, slug=lesson+"-"+re.sub("[^a-z0-9]+", "-", source["title"].lower()).strip("-"),
                               title=f"Lesson {number} · {source['title']}", sequence=number, kind="licensed"),
                   version=dict(id=version, number=1, licenseId=version+"-text", transcriptSha256=text_hash,
                                transcriptNormalization="transcript-v1", contentReadiness="basic_content"),
                   paragraphs=[dict(id=version+"-p1", stableKey="paragraph-1", sequence=1, sourceRef=transcript.name)],
                   sentences=sentences, sources=sources, knowledge=knowledge, exercises=exercises,
                   exerciseSets=[dict(id=version+"-quiz", purpose="practice", protocolVersion="quiz_choice_v1",
                                      contextGroupId=version, exerciseIds=quiz)], fullAudioAssetId=audio_id,
                   audioAssets=[dict(id=audio_id, storageKey="media/1.mp3", licenseId=version+"-audio",
                                     sourceKind="licensed_audio", mimeType="audio/mpeg", byteSize=media.stat().st_size,
                                     durationMs=duration, sha256=audio_hash, alignment=dict(
                                         method=review["alignmentMethod"], status="verified", audioSha256=audio_hash,
                                         transcriptSha256=text_hash, transcriptNormalization="transcript-v1",
                                         sentenceIds=[s["id"] for s in sentences], **reviewed))])
    save(stage / "package.json", package)
    canonical = json.dumps(package, ensure_ascii=False, separators=(",", ":"), sort_keys=True).encode()
    save(stage / "manifest.json", dict(packageId=package["packageId"], normalization="northstar.json.sorted.v1",
         rawSha256=sha(encoded(package)), contentSha256=sha(canonical), sourceInventory=inventory,
         proofreading=dict(status="confirmed", revision=1, sourceSha256=text_hash,
                           rawTranscript="\n".join(f["text"] for f in source["fragments"])+"\n",
                           correctedTranscript=text, correctedSha256=text_hash, audit=[], **reviewed)))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--work", type=Path, default=WORK)
    sub = parser.add_subparsers(dest="command", required=True)
    prep = sub.add_parser("prepare", help="读取本地中英 LRC 和英音文件，默认两册全部课")
    prep.add_argument("--source", type=Path, default=SOURCE)
    prep.add_argument("--book", type=int, choices=COUNTS)
    prep.add_argument("--lesson", type=int)
    queue = sub.add_parser("next", help="返回下一课 Gemini 输入，或队列完成标志")
    queue.add_argument("--skip", nargs="*", default=[], help="本轮暂缓的课号")
    accept = sub.add_parser("submit", help="检查 Gemini 回复并生成单课草稿")
    accept.add_argument("lesson_id")
    accept.add_argument("response", type=Path)
    form = sub.add_parser("review-form", help="输出空白审校表")
    form.add_argument("lesson_id")
    pack = sub.add_parser("pack", help="将已审校草稿导出为通过 validate 的本地课程包")
    pack.add_argument("lesson_id")
    pack.add_argument("review", type=Path)
    pack.add_argument("--source", type=Path, default=SOURCE)
    args = parser.parse_args()
    if hasattr(args, "lesson_id") and not re.fullmatch(r"nce[23]-l[0-9]{2}", args.lesson_id):
        parser.error("无效课号")
    if args.command == "prepare":
        if args.lesson is not None and (not args.book or not 1 <= args.lesson <= COUNTS[args.book]):
            parser.error("--lesson 必须配合对应的 --book 和有效课号")
        prepare(args)
    elif args.command == "submit":
        submit(args)
    elif args.command in ("review-form", "pack"):
        export_package(args)
    else:
        next_lesson(args)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, TypeError, KeyError, subprocess.CalledProcessError) as error:
        sys.exit(f"制课失败: {error}")
