#!/usr/bin/env python3
"""Freeze the source inventory and package only allowlisted R2 QA evidence."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
QA = ROOT/"docs/qa/phase10f"
EVIDENCE = QA/"evidence"
OUTPUT = ROOT/"output/review/northstar-phase10f-r2-sanitized-evidence.zip"
MIGRATION = ROOT/"apps/api/src/main/resources/db/migration"
RUN = "northstar-phase10f-r2-1113"
JAR = ROOT/"apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar"
SECRET = re.compile(rb"(?:DB_(?:MIGRATION_)?PASSWORD=|MYSQL_ROOT_PASSWORD=|set-cookie:|authorization:\s*bearer|"
                    rb"BEGIN [A-Z ]*PRIVATE KEY|sk-proj-[a-zA-Z0-9_-]{10,})", re.I)
ROOT_LOGS = re.compile(r"(?:r[12]-|regress(?:ion)?-|migrate-|seed-|upgrade-|legacy-v008-|migration-fault-|"
                       r"expected-v014-|fault-predecessor-|synthetic-device-|microphone-|restored-|"
                       r"backup-|backup-source-|restore-|execution-commands|owned-processes).+")
TEXT_TYPES = {".log", ".json", ".jsonl", ".tsv", ".txt", ".sha256"}
EVIDENCE_DIRS = {"r2-chrome", "r2-e2e-chrome", "r2-audio", "r2-audio-retry", "r2-audio-post",
                 "r2-content-review", "r2-contexts"}


def digest(data):
    return hashlib.sha256(data).hexdigest()


def candidate_files():
    files = subprocess.check_output(["git", "ls-files", "-c", "-o", "--exclude-standard", "-z"], cwd=ROOT)
    for name in sorted(set(files.decode().split("\0")) - {""}):
        path = ROOT/name
        if name == "node_modules" or name.startswith(("output/", "docs/qa/phase10f/evidence/")):
            continue
        if path.is_file() and not path.is_symlink():
            yield name, path
    for path in sorted((ROOT/"content/demo-01").glob("*/audio/*.mp3")):
        yield str(path.relative_to(ROOT)), path


def allowed_evidence():
    for path in sorted(EVIDENCE.iterdir()):
        if path.is_file() and path.suffix in TEXT_TYPES and ROOT_LOGS.fullmatch(path.name):
            yield path
        if path.is_dir() and (path.name in EVIDENCE_DIRS or path.name.startswith("r1-regression-")):
            for file in sorted(path.rglob("*")):
                if file.is_file() and not file.is_symlink() and file.suffix in TEXT_TYPES:
                    yield file


def main():
    manifest = EVIDENCE/"r2-candidate-source.sha256"
    manifest.write_text("".join(f"{digest(path.read_bytes())}  {name}\n" for name, path in candidate_files()))
    identity = EVIDENCE/"r2-candidate-identity.json"
    jar_sha = digest(JAR.read_bytes())
    assert jar_sha == (EVIDENCE/"r2-hash-jar.sha256").read_text().split()[0]
    reference = json.loads((EVIDENCE/"r2-final-r2-equivalence.json").read_text())
    assert reference["candidateJarSha256"] == jar_sha
    history = (EVIDENCE/"r2-final-history.tsv").read_text()
    identity.write_text(json.dumps(dict(
        runId=RUN, head=subprocess.check_output(["git", "rev-parse", "HEAD"], cwd=ROOT, text=True).strip(),
        worktree=str(ROOT), sourceManifestSha256=digest(manifest.read_bytes()),
        jarSha256=jar_sha, webBuildId=(ROOT/"apps/web/.next/BUILD_ID").read_text().strip(),
        mysqlVersion=reference["mysqlVersion"], migrationHistorySha256=digest(history.encode()),
        finalMigration=history.splitlines()[-1].split("\t")[1:6],
        webRunsUsePortSpecificBuilds=True,
        accountCodeIncluded=False), indent=2) + "\n")
    files = [manifest, identity, *allowed_evidence(), ROOT/"docs/progress/PHASE_10F_R2.md",
             QA/"NORTHSTAR_BETA_RELEASE_GATE.md", *QA.glob("10F_R2_*.md"), *MIGRATION.glob("V*.sql"),
             ROOT/"apps/api/src/main/java/local/northstar/teaching/EvidenceReportController.java",
             *ROOT.glob("scripts/*phase10f-r2*.py"),
             ROOT/"scripts/phase10f-r1-browser.js", ROOT/"scripts/phase10f-r1-device.js",
             ROOT/"scripts/phase10f_restore_test.py"]
    for name in ("r1-transfer.png", "r1-version-coexistence.png", "r1-webkit-smoke.png"):
        image = ROOT/"output/playwright/phase10f"/name
        if image.is_file():
            files.append(image)
    entries = {}
    for path in sorted(set(files)):
        name = path.relative_to(ROOT).as_posix()
        assert not path.is_symlink()
        data = path.read_bytes()
        if path.is_relative_to(EVIDENCE) and path.suffix in TEXT_TYPES:
            if SECRET.search(data):
                raise ValueError(f"potential secret in allowlisted entry {name}")
        entries[name] = data
    checks = "".join(f"{digest(data)}  {name}\n" for name, data in entries.items()).encode()
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(OUTPUT, "w", compression=zipfile.ZIP_DEFLATED) as archive:
        for name, data in entries.items():
            archive.writestr(name, data)
        archive.writestr("SHA256SUMS", checks)
    OUTPUT.with_suffix(".zip.sha256").write_text(f"{digest(OUTPUT.read_bytes())}  {OUTPUT.name}\n")


if __name__ == "__main__":
    main()
