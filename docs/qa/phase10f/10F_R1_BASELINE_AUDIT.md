# 10F-R1 候选基线审计

基线于 2026-11-12 读取，R1 验收于 2026-11-13 完成取证（Asia/Shanghai）。两份源码都以 `97e49775feba88eaba8d9bd40dd1a000ef8d92f4` 为 HEAD，实际内容来自不同的未提交工作区。

| 来源 | 身份 | 观察 |
| --- | --- | --- |
| 原目录 | `main`，跟踪 `origin/main` | 有未提交账号代码和未跟踪账号迁移 |
| 教学来源 | `phase10f-learning-loop`，detached HEAD | 有未提交 10E-R1 与 10F 教学源码和验收材料 |
| 新工作树 | `phase10f-r1`，detached HEAD | Codex 已创建。初始沙箱拒绝写入，旧版先在独立临时快照构建。工作树获写权限后迁入该快照源码，R1 候选从工作树重建 |
| 个人环境 | 未授权查询 | 迁移历史、实际 Schema、正在运行的二进制均未核验 |

证据包中的 `evidence/r1-audit/baseline-inputs.json` 哈希覆盖复制时的候选输入，`evidence/r1-audit/*-status.txt` 保存两个来源的完整 Git 状态，`evidence/r1-audit/migrations.tsv` 保存全量迁移 SHA-256 及按 Flyway 算法计算的本地 CRC。历史 QA 产物与本次构建输入分别保存。

教学来源原有 JAR SHA-256 为 `7fcc5f9f925c4ff7bd3b33d2e5f8bdd025ee60361433d107d136c77456545a5a`，Web BUILD_ID 为 `mbSFpjEwQoKerzvLc-hzs`。这两个标识仅对应读取到的旧构建文件。

10D-R7 的续报记录 GO TO 10E，实体设备未覆盖。10E-R1 报告记录工程演练，原创 A/B 仍待真人审校。10F 记录此前在教学候选上重跑了 10E-R1 五项；本轮结果以本轮命令日志为准。

先保留两份 V014.01 原文，再核验独立库 Flyway 历史。报告优先修复全量物化与缺测重复扫描，保持分母、排除、时间窗与明细分页。评量与课程版本回归独立追踪。

R1 使用 Java 21.0.12.1、Node 22.23.2、npm 10.9.8、MySQL 8.4.9、Flyway 12.4.0。构建 SHA、Web BUILD_ID、64 条已执行 SQL 历史及合成库 UUID 见证据。
