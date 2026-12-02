# Phase 10F-R1 整改结果

2026-11-13（Asia/Shanghai）。工程 **CONDITIONAL PASS**，整合发布 **BLOCKED**，个人 Beta **NOT READY**。

1. 五层报告改为 MySQL JDBC 流式读取和按基线分组，避免全量物化及缺测重复扫描。加入原创迁移与课版夹具、隔离服务端时钟、浏览器、容量和合成录音验证工具。
2. 主要改动位于 `apps/api/src/main/java/local/northstar/teaching/`、`apps/api/src/test/java/local/northstar/teaching/IsolatedTeachingServer.java` 和 `scripts/phase10f-r1-*`。在新工作树纳入教学来源已有的未提交 10E-R1／10F 基线。账号迁移独立留在原目录，教学迁移未改动。
3. Java 教学组 5/5，Java 主回归 52/52，全部七组分库回归通过，其中 10E-R1 5/5。Node 43/43，Python 26/26，类型检查和 build 通过，lint 0 错误、1 个既有警告。Chrome 和 WebKit 的覆盖、迁移升级及恢复详见验收。Playwright 截图位于 `output/playwright/phase10f/`。
4. 个人目标迁移历史与设备待核验。100,000 条报告 p95 624.51 ms 超预算，真人课程仍待签署。交付后等待本轮审核。

[最终验收](../qa/phase10f/10F_R1_FINAL_ACCEPTANCE.md) · [整合发布门禁](../qa/phase10f/NORTHSTAR_INTEGRATED_RELEASE_GATE.md)
