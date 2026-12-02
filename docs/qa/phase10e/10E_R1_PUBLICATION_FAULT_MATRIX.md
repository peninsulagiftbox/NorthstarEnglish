# 10E-R1 Publish 故障与恢复矩阵

日期：2026-11-06。仅新建 R1 MySQL 容器；夹具审核人均为 synthetic-NOT-human-review，不能视为内容验收。

## 事务证据

原版复现：`r1-evidence/baseline-window.json`。MySQL BEFORE UPDATE import_entry 真实触发错误；current 已变为目标版本、publication_audit 有 PUBLISHED，而 entry/batch 仍 applied。原版测试日志 `baseline-risk-*.log`；修复前源码在 `source-before/`。

修复后：Importer 构造 Publication 时传入相同 JdbcTemplate / TransactionTemplate，未另开 DataSource。只有 Publication.execute 开启发布事务；lesson FOR UPDATE → 版本/来源校验及锁 → CAS → publication_audit → import_entry → import_batch → 同一个 COMMIT。Importer 没有先提交再另起事务。异常从 importer 专用入口向外传播，回滚后可重试；原公共 execute(Request) 的 API 与失败审计契约保留。

锁顺序维持 lesson → version/许可 → import_entry → import_batch；apply 为 mutex → lesson → 内容写入 → entry/batch。publish 不反向等待 mutex；同课先由 lesson 行锁串行化。验证过程会读本地媒体并解码，已有行为保留，没有远程 I/O。事务内仍有本地文件读取，不宣称已消除所有性能开销。

`publication-sql-timeline.tsv` 是本轮 MySQL general_log 原始时间线（UTC；报告日期为 Asia/Shanghai），可按 crash 日志 connectionId 查到同一连接中的 CAS/审计/commit。`crash-*.log` 记录实际 transactionActive 与连接 ID；事务内各点相同 connectionId。`P-crash-*.json` 有逐值 before / afterCrash / afterRecovery；`final-*.tsv` 有最终 publication/import 全行。

最终当前个案位于 `r1-evidence/publication-final/`；下表所有 P-crash、crash、cli、SQL及final表文件均相对此目录。根目录早期同名诊断保留，但不作为最终个案。双进程测试在两个JVM都验证完包并到达屏障后才放行，精确命令保存于 `.command.json`，退出码/PID在个案JSON中。

## P01–P15

| 项 | 注入/操作 | 实际结果与证据 | 状态 |
| --- | --- | --- | --- |
| P01 | publish_before_transaction，独立 JVM halt(86) | 无发布、entry/batch applied；新 CLI status/resume=no_op，再显式 publish 成功。P-crash-1、crash-1、cli-crash-1-* | PASS |
| P02 | 记录意图但未提交 Publication | 采用单事务，无独立持久化发布意图，旧跨事务窗口被移除。publication_before_cas / P-crash-2 验证提交前退出零发布。此子状态不再可达，非伪造状态测试 | PASS（不可达状态有结构依据） |
| P03 | CAS 前/后 JVM halt；lesson UPDATE 真实 SQL 触发失败 | P-crash-2/3、sql-rollback-lesson.json；指针、版本状态、两审计全回滚，原请求可重试 | PASS |
| P04 | publication_audit 写入后、entry 更新前 JVM halt | P-crash-4/5；旧版“Publication 已提交但 import 未提交”的状态在 R1 不可达；此时整个事务未提交，退出全回滚 | PASS |
| P05 | entry 更新后、batch 更新前 JVM halt；batch UPDATE SQL 故障 | P-crash-6、sql-rollback-import_batch.json；entry 也回滚，batch 不滞后。audit-sql-rollback.json 另覆盖 entry SQL 错误 | PASS |
| P06 | publish_after_commit JVM halt，CLI 无最终结果 | P-crash-7；current/Publication/entry/batch 全部已提交，重放原请求不增审计、不重改指针 | PASS |
| P07 | 每次中断后启动新的 CLI status | cli-crash-1-status 至 cli-crash-7-status；提交前 applied，提交后 published | PASS |
| P08 | 每次中断后启动新的 CLI resume | cli-crash-*-resume；使用原 planHash 返回 no_op。resume 不执行发布，之后显式重放 publish | PASS |
| P09 | 同 operationId/expected/actor 重放 | cli-publish-replay、P-crash-*；只有一条 PUBLISHED 审计。不同 actor 同 operationId 拒绝 OPERATION_CONFLICT | PASS |
| P10 | 两 JVM 同版本同请求并发 | r1-same-1/2.log、r1-same.json；两者返回原 PUBLISHED 事实，只有一条审计。原有导入测试另覆盖同版本不同请求的 CAS 拒绝 | PASS |
| P11 | 两 JVM 不同版本，expected=null | r1-different-1/2.log、r1-different.json；一个 PUBLISHED，一个 CURRENT_VERSION_CONFLICT，不覆盖获胜版本 | PASS |
| P12 | current 合法更新到 v3 后重放旧成功请求 | r1-same.json / r1-different.json；返回旧成功事实，current 仍 v3；旧版仍可按版本读 | PASS |
| P13 | 删除媒体 / 改坏媒体字节 | publication-gates.json、R1 Java 原始日志；均拒绝，current 不变 | PASS |
| P14 | DB 使用权撤销、许可过期 | publication-gates.json；分别 LICENSE_NOT_CONFIRMED / LICENSE_EXPIRED，拒绝审计保留，entry/batch 仍 applied | PASS |
| P15 | 包内容改变并重算 manifest，但不匹配已导入包 | publication-gates.json；PACKAGE_ID_CONFLICT 拒绝，不改当前内容 | PASS |

未通过项不会用状态修补掩盖；未手工重设 current、改写旧 publication_audit 或制造 Attempt。本轮没有新迁移；所有 V001–V013 文件 SHA 与冻结基线相同。

## 范围限制

这是修复后候选的事务一致性与恢复证据，不是对任何历史个人环境进行修复。原始复现容器保留其真实中间状态，未为显示一致而手改状态。R1 不自动修复旧版本已经可能存在的历史不一致；若未来发现实际旧现场，应凭权威审计另行只读核查和授权处理。当前未发现/未声称个人环境发生过此问题。
