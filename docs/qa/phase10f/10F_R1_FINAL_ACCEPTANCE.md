# 10F-R1 最终验收

执行标识 `northstar-phase10f-r1-1113`，2026-11-13（Asia/Shanghai）。

| 条目 | 结论 | 本轮证据及限制 |
| --- | --- | --- |
| R1-01 | 源码冲突已确认，目标 BLOCKED | 已核验教学隔离历史，未核验账号版本是否在其他目标执行。 |
| R1-02 | 迁移正例 PASS，完整矩阵部分覆盖 | Chrome、真实 HTTP、MySQL 为 1/1，另排除 1 条；重启稳定。规则边界与补充负例分别留证。 |
| R1-03 | 核心共存 PASS，组合覆盖部分 | V1 1/4、V2 分母 3，旧作文、计划、作答统计和 checkpoint 保留。双标签和断网 Chrome 已测；非零播放偏移及复习跨版本组合待测。 |
| R1-04 | 100 至 10,000 档 PASS，100,000 档超预算 | 40.31 ms 与 624.51 ms；缺少高容量混合负载和连续堆峰值采样。 |
| R1-05 | 部分通过 | Chrome 已测；WebKit 冒烟通过；合成录音链路通过。实体麦克风、Safari 全量、内容真人签署待完成。 |
| R1-06 | 隔离恢复与回归通过，整合发布阻断 | 61／35／78 表对账；七个 Java 分库组均通过，目标环境未核验。 |

- **Phase 10F-R1 Engineering：CONDITIONAL PASS。**
- **Phase 10A–10F Integrated Release：INTEGRATED RELEASE BLOCKED — TARGET ENVIRONMENT NOT VERIFIED。**
- **Personal Beta Readiness：NOT READY。** 隔离工程可执行日常学习动作，个人数据升级路径、正式可学内容与目标设备验收待完成。

`evidence/execution-commands.jsonl`、`evidence/candidate-bindings.jsonl`、`evidence/r1-campaign-status.tsv`、浏览器分阶段命令和独立运行日志保留退出码和失败。旧基线与本轮候选分别记录，Java JAR 同一，Web 为不同隔离 API 端口从同一前端源码重建。
