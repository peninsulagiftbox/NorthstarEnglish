#!/bin/sh
# QA-D02 候选就绪检查：核对 CORE 交付前置条件，只读，不修改任何文件。
# 退出码 0=READY 可进入 QA-EXEC；1=NOT READY（逐项打印缺失原因）。
set -u
fail=0
say() { printf '%s\n' "$*"; }

head_sha=$(git rev-parse HEAD)
say "HEAD: $head_sha"

if ls apps/api/src/main/resources/db/migration/V012_* >/dev/null 2>&1; then
  highest=$(ls apps/api/src/main/resources/db/migration/ | grep '^V012_' | sort -V | tail -1)
  say "MIGRATION_HIGHEST: $highest"
  count=$(rg -l 'concept_review_(card|source|result)' apps/api/src/main/resources/db/migration/ 2>/dev/null | wc -l | tr -d ' ')
  if [ "$count" -ge 3 ]; then
    say "D02_MIGRATIONS: FOUND ($count files)"
  else
    say "D02_MIGRATIONS: MISSING (concept_review_* tables not in any migration)"; fail=1
  fi
else
  say "D02_MIGRATIONS: MISSING (no V012_* migrations)"; fail=1
fi

if rg -q 'concept-reviews' docs/openapi.yaml 2>/dev/null; then
  say "OPENAPI_CONCEPT_REVIEWS: FOUND"
else
  say "OPENAPI_CONCEPT_REVIEWS: MISSING"; fail=1
fi

api_hits=$(rg -l 'concept_review_card|concept-reviews|ConceptReview' apps/api/src/main/java 2>/dev/null | wc -l | tr -d ' ')
if [ "$api_hits" -ge 1 ]; then
  say "D02_API_CODE: FOUND ($api_hits files)"
else
  say "D02_API_CODE: MISSING"; fail=1
fi

manifest=$(ls qa/phase10d2/evidence/*candidate*sha256* qa/phase10d2/evidence/candidate-sha256.txt 2>/dev/null | head -1)
if [ -n "${manifest:-}" ]; then
  say "CANDIDATE_SHA_MANIFEST: FOUND ($manifest)"
else
  say "CANDIDATE_SHA_MANIFEST: MISSING (CORE 须提供固定候选逐文件 SHA-256 清单)"; fail=1
fi

runbook=$(ls qa/phase10d2/evidence/run-instructions* 2>/dev/null | head -1)
if [ -n "${runbook:-}" ]; then
  say "RUN_INSTRUCTIONS: FOUND ($runbook)"
else
  say "RUN_INSTRUCTIONS: MISSING (CORE 须提供隔离端口/容器/schema 标识与运行说明)"; fail=1
fi

if [ "$fail" -eq 0 ]; then say "RESULT: READY"; else say "RESULT: NOT READY"; fi
exit "$fail"
