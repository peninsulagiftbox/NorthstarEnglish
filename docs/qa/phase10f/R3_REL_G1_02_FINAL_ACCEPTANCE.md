# G1-02 正式接收签署

接收身份：R3-REL。时间：2026-11-15T19:57:39.622425+08:00（Asia/Shanghai）。Handoff：20261115-g1-02。

ZIP SHA-256：`374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19`。
Manifest SHA-256：`8b739c1cb4f8507beaae8a7a5ebbfea8be68b9e3a61c119686badcce83f8f6ed`。
Base/HEAD：`97e49775feba88eaba8d9bd40dd1a000ef8d92f4`。
原接收树：`/Users/wangshiqi/Project/NorthstarEnglish`（main，dirty，原业务及staged/unstaged不变）。
源码重建树：`/private/tmp/northstar-r3-rel-g1-check-20261115`（detached）。安全集成树：`/private/tmp/northstar-r3-rel-g1-integration-20261115`（detached，未提交）。
证据目录：`r3-rel-g1-02-evidence/`。`source-commands.json`、`integrated-commands.json`记录构建命令/退出码；`isolated-runtime/execution-commands.jsonl`记录数据库/浏览器命令、时间、日志SHA和候选绑定。

R3-REL基于本轮独立执行证据签署：**R3_PERF_INTAKE_PASS**。

- HANDOFF_INTEGRITY_PASS：固定ZIP/Manifest匹配、3067内层文件与434源码匹配。
- SOURCE_BASELINE_REBUILD_PASS：精确Base正向应用、434一致、反向检查、Java/Web构建与测试通过。
- R3_RECEIVER_INTEGRATION_PASS / RECEIVER_BASELINE_INTAKE_PASS：21交集、42差异逐项核对（53项并集，10双方修改）；账号、录音、导出有效逻辑保留，来源恢复脚本账号授权遗漏已补回并验证；无未解决G1代码冲突。

安全集成候选位于 `/private/tmp/northstar-r3-rel-g1-integration-20261115`。未commit/merge/push/部署，原dirty树不变；这是正式源码接收签署，不是正式个人DB升级或最终发布签署。候选构建输入manifest SHA：`42b767a4c16fdb2797ebd47fbef1e9fd1677b3974b328c11565df17c6a0ff533`；集成JAR SHA：`84e9398310ea0038fc9bab0641e8866e5fedac865a2855bfc11855dbeab06c32`。固定来源434份重建一致；集成版本显式修改2份来源文件（恢复授权、过滤器新增测试）并新增1份旧录音测试，已独立冻结，不能谎称合成候选仍434份全等于来源。

G1_PASS / G2_MIGRATION_BLOCKED；RC_BLOCKED。R3-DB报告仍执行中：完整非空历史矩阵、账号014成功路线、正式三索引迁移与索引等价检查未闭环。R3-QA未交付绑定本次冻结源码/构建的正式回归签署。旧R2报告与R3-PERF历史容量均不能替代。

下一步可直接用此集成树接收DB/QA固定交付；先核验不可变SQL、支持/拒绝路线及SHA，再只在新隔离目标验迁移、非空升级与恢复。G2未满足，不执行冒充G3的最终容量/发布验收。全部原始命令、退出码、SHA、失败及复跑日志保留；旧拒收报告未覆盖。
