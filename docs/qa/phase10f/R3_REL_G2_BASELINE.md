# R3_REL_G2_BASELINE

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G1_PERF_INTAKE: PASS。现存G1树 `/private/tmp/northstar-r3-rel-g1-integration-20261115` 的已签署478项manifest全部匹配，完整转移1334项Git可见文件，其中1333项保持原字节；唯一已有文件变化为ContentImport两处019.03适配。未从HEAD遗漏dirty业务。G1原树未修改；原main和其他专项未应用补丁。

证据：g1-signed-identity-check.json、g1-transferred.json、g1-status.txt、all-worktree-status.json、integration.json（均在evidence/intake-local中）；G1产物原身份见已签署G1报告。本轮独立新树HEAD同基线，不提交任何代码。
