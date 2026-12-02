# Objective 查询与学习证据一致性

隔离验收 PASS。同库同池30次完整方法对照的p95为 274.173 → 136.887ms。

`IndependentEvidence` 对没有关联延迟/迁移作答的即时证据执行全量计数与保持窗口累计。两个有序摘要查询各取已有上限100条，`NO_BNL(linked)`使索引顺序和LIMIT提前结束得以保留。关联复测、迁移及其基线由UNION去重后物化，再执行原EvidencePolicy和baseline_group/id分组。即时摘要合并后按id排序。

所有作答计入样本总数。只有摘要列表保留既有100条上限。即时资格条件对应local_evidence_v1的曝光、提示和首次独立作答规则。曝光未知的旧记录维持unknown，排除原因由原EvidencePolicy生成。延迟与迁移路径继续使用原判定。多概念匹配维持EXISTS语义，真实双概念迁移用例已核验总体分母为1。

复测缺测/未到期累计只对无关联即时基线汇总，关联基线继续进入原分组过程。服务端时间列为DATETIME(3)。age<k等价于measured_at>floor_millis(asOf)-k秒，age>k等价于measured_at<=floor_millis(asOf)-(k+1)秒，避免每行重复时间差计算。六个Clock时点包含亚毫秒边界并已完整对账。

报告使用REPEATABLE_READ只读事务，在同一个快照中组合计数、摘要及关联复测。计数查询使用有效SELECT hint、32MiB join_buffer和哈希连接，避免100k次context主键回表。全量context扫描仍约100k行，属于该全历史报告的本次执行路径。

实际参数化模板及参数类型位于JDBC测量JSON。容量脚本通过已编译Java方法导出全部真实查询，逐条保存SQL与EXPLAIN ANALYZE。查询计时区间排除EXPLAIN。

R2原实现的PreparedStatement通过编译其源码并执行真实SQL构建回调捕获，保留原提示和fetchSize。R2、R2去提示、R3原查询在同一单owner100k库上的分析计划位于 `r3-r2-plans-1794725998409646000`。R2全局查询没有owner参数，该库单owner分布已验证。a.id与c.attempt_id采用CHAR(36)/ascii_bin关联类型，基线关联列相同。

96组边界夹具、100k混合数据的84组旧新报告完整JSON对账均通过。字段包括asOf、政策版本、分子分母、缺测、未到期、证据ID及其顺序、排除项、手工输出等。浏览器对账还覆盖跨情境来源、版本隔离和重启恢复。

JDBC剖析为30次带代理观测的诊断，读取行数为 [205]。Statement执行含服务端与初次传输，next含后续读取，getter含类型转换。Java剩余项含控制器、JdbcTemplate和事务处理的余量。JSON测量使用相同Jackson库单独序列化完整报告，原始值可核验，代理观测开销包含在诊断数据中。

| 阶段 | p50 ms | p95 ms |
|---|---:|---:|
| reportNanos | 131.657 | 141.088 |
| connectionAcquireNanos | 0.011 | 0.024 |
| jsonNanos | 0.288 | 0.502 |
| otherJavaNanos | 5.834 | 12.547 |
| executeNanos | 124.390 | 127.585 |
| nextNanos | 0.112 | 0.417 |
| getterNanos | 0.453 | 1.655 |

同一测量时间段的MySQL digest前后差值保存在剖析目录，9条报表语句每条33次，服务端累计平均每份报告约120.878ms。execute与next的边界受驱动预读取影响，服务端时间和网络时间的精确差值需要进一步的包级分析。

最终容量运行 `r3-capacity-82518000`，原始证据位于 `r3-evidence/`。最终 JAR SHA-256 为 `6be8cf847ee5436f2d77defa731eb3f060f8e0b0a0b4ecd93e81ae44f8b0d261`。
