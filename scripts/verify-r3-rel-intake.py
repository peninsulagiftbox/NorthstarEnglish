#!/usr/bin/env python3
"""Independently verify a supplied R3-PERF archive without extracting it."""
import argparse
import hashlib
import json
from pathlib import Path
import zipfile


def digest(data):
    return hashlib.sha256(data).hexdigest()


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("archive", type=Path)
    parser.add_argument("--source", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    archive_hash = digest(args.archive.read_bytes())
    expected_hash = args.archive.with_suffix(".zip.sha256").read_text().split()[0]
    contracts = ["R3_PERF_TO_R3_REL_HANDOFF_CONTRACT.md", "R3_PERF_CHANGE_MANIFEST.json",
                 "R3_PERF_INTEGRATION_DEPENDENCIES.md", "R3_PERF_TEST_BASELINE.md",
                 "R3_PERF_HANDOFF_STATUS.md"]
    with zipfile.ZipFile(args.archive) as archive:
        names = archive.namelist()
        manifest = json.loads(archive.read("SHA256SUMS.json"))
        invalid = [name for name, expected in manifest.items() if digest(archive.read(name)) != expected]
        source = json.loads(archive.read("SOURCE_SHA256.json"))
        differences = [name for name, expected in source.items()
                       if not (args.source / name).is_file() or digest((args.source / name).read_bytes()) != expected]
        identity = json.loads(archive.read("PACKAGE_IDENTITY.json"))
        missing = [name for name in contracts if not any(Path(entry).name == name for entry in names)]
        runtime_jar = args.source / "apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar"
        actual_jar_hash = digest(runtime_jar.read_bytes()) if runtime_jar.is_file() else None
        lockfile = args.source / "package-lock.json"
        result = {
            "archive": str(args.archive), "source": str(args.source),
            "archiveSha256": archive_hash, "sidecarMatches": archive_hash == expected_hash,
            "verifiedEntries": len(manifest), "invalidEntries": invalid,
            "duplicateEntries": len(names) != len(set(names)),
            "unlistedEntries": sorted(set(names) - set(manifest) - {"SHA256SUMS.json"}),
            "sourceFiles": len(source), "sourceDifferences": differences,
            "identity": identity, "missingContracts": missing,
            "packagedJars": [name for name in names if name.endswith(".jar")],
            "rootLockfilePackaged": "package-lock.json" in names,
            "rootLockfileSha256": digest(lockfile.read_bytes()) if lockfile.is_file() else None,
            "existingJarSha256": actual_jar_hash,
            "existingJarMatches": actual_jar_hash is not None and actual_jar_hash == identity.get("jarSha256"),
        }
    result["hashVerificationPassed"] = (result["sidecarMatches"] and not invalid and not differences
                                        and not result["duplicateEntries"] and not result["unlistedEntries"])
    result["intakeStatus"] = "R3_PERF_INTAKE_REJECTED" if (missing or not result["hashVerificationPassed"]
                                 or not result["rootLockfilePackaged"] or not result["packagedJars"]) else "REQUIRES_CONTENT_REVIEW"
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n")
    print(json.dumps({key: result[key] for key in ("archiveSha256", "hashVerificationPassed", "sourceFiles", "intakeStatus")}))


if __name__ == "__main__":
    main()
