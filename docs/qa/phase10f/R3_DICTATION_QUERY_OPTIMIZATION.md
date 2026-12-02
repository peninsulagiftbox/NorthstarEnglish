# Dictation 去重查询

隔离性能及语义验收 PASS。

最终SQL为 `SELECT COUNT(*) FROM (SELECT owner_key,exercise_id FROM exercise_attempt WHERE owner_key=? AND exercise_id IS NOT NULL GROUP BY owner_key,exercise_id) targets`。课程/版本条件继续应用于内层。固定owner后按完整联合前缀分组，执行计划使用覆盖索引的去重跳读。显式排除NULL，维持COUNT DISTINCT的NULL和owner语义，课程筛选在去重之前执行。

五组各30次暖查询，数值完全一致。测量含TCP客户端启动和认证，EXPLAIN单独保存。

| 方案 | p50 ms | p95 ms | max ms |
|---|---:|---:|---:|
| original | 101.164 | 104.439 | 115.041 |
| original-rewrite | 107.131 | 114.004 | 114.839 |
| covering | 24.981 | 26.540 | 28.339 |
| covering-rewrite | 23.469 | 24.210 | 25.203 |
| covering-prefix-rewrite | 13.396 | 13.884 | 15.017 |


索引候选为 `idx_attempt_owner_exercise(owner_key,exercise_id)`。与原owner/time索引的前缀及覆盖列不同。候选DDL统一位于 `R3_PERF_INDEX_CANDIDATES.sql`，正式迁移编号交R3-DB协调。

写入实验每次创建100条command_receipt、exercise_attempt和attempt_context，事务结束回滚新增夹具，各组三次预热后30样本，统计为服务端事务耗时并包含回滚。原索引p50 8.010ms，仅增加Dictation索引 8.387ms，三个实验索引全部加入后 8.890ms。p95及原始样本位于索引成本JSON。该测量覆盖批量写入和回滚的成本，持久提交fsync的变化尚未单独量化。

100k数据上的索引空间记录如下，单位bytes。

```text
attempt_context	idx_context_purpose_baseline	6848512
exercise_attempt	idx_attempt_owner_exercise	12140544
exercise_attempt	idx_attempt_owner_report	10010624
```

最终容量运行 `r3-capacity-82518000`，原始证据位于 `r3-evidence/`。最终 JAR SHA-256 为 `6be8cf847ee5436f2d77defa731eb3f060f8e0b0a0b4ecd93e81ae44f8b0d261`。
