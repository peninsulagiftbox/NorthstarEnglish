# R3_REL_G2_CAPACITY_REPORT

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

CAPACITY_GATE_PASS。最终JAR、100000条合成attempt、合法V019，无手工索引DDL；512MiB InnoDB Buffer Pool、Hikari4、Xms128m/Xmx768m、JDBC3000ms，预算500ms不变。每档先3次预热，再计30/30/30/32次暖请求。测量时无构建/迁移/其他回归。

| 并发 | 暖请求 | p95 ms | 错误/5xx | 全报告等价 |
|---:|---:|---:|---|---|
| 1 | 30 | 148.192 | 0/0 | PASS |
| 2 | 30 | 167.459 | 0/0 | PASS |
| 4 | 30 | 173.342 | 0/0 | PASS |
| 8 | 32 | 316.935 | 0/0 | PASS |

每次报告完整数据SHA一致，只排除生产实时时钟asOf；分子40000/分母80000/排除20000，每个请求保持一致，五层与exclusionReason/ID均参与比较。原始样本、参考JSON、EXPLAIN ANALYZE、真实索引/历史、ANALYZE TABLE、MySQL CPU/内存及语句计数、JVM GC与Hikari DEBUG日志保留。正常矩阵未见连接超时；结束和恢复后active=0/waiting=0、连接归还，无持续耗尽。受控停库503，恢复200且规范化报告SHA一致；故障不混入正常p95。

前一轮实时时钟未规范化造成consistent=false不是产品故障，该轮不能签PASS，原始数据保留。结果只代表本机单账号报告负载，不外推多用户线上容量。
