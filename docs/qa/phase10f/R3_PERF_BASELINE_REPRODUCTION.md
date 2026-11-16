# R3-PERF 基线与复算

执行日期为 2026-11-15，业务 Clock 固定为 2026-11-14T00:00:00Z。工作区为独立 `phase10f-r3/NorthstarEnglish`，HEAD 为97e4977，包含未提交改动。完整源码清单与包内 SHA-256 校验位于证据包，运行源码和类文件摘要位于 `r3-capacity-82518000-candidate.json`。

环境使用私有 JDK21、MySQL8.4.9、Connector/J9.7.0、HikariCP7.0.2、Spring Boot4.1.1。依赖实物版本记录位于 `r3-perf-closeout/dependency-versions.json`。硬件与Docker记录位于 `r3-perf-host.txt` 和 `r3-perf-docker-host.json`。Docker分配8个CPU和约7.75GiB内存，主机16GiB。JVM为-Xms128m -Xmx768m -Xlog:gc。池大小4，连接获取超时3秒，JDBC socketTimeout3秒，MySQL buffer pool实验值512MiB。

确定性生成器为 `scripts/phase10f-r1-capacity.py` 的 seed_rows。n=1..100000，单owner单exercise，正确标记为MOD(n,2)=0，曝光未知为MOD(n,5)=0，其余确认曝光独立作答，时间固定2026-01-01。预期分子40000、分母80000、排除20000。生成过程采用整数规则。

建库流程执行两次完整迁移后生成数据并刷新 `ANALYZE TABLE exercise_attempt,attempt_context`。每轮数据库UUID、DDL、索引、迁移记录、分布、原始SQL和EXPLAIN独立保存。装载后未刷新统计时曾选中旧owner/time索引并回表，刷新统计后选择owner/id/correct覆盖索引。

复算命令为 `R3_BUFFER_POOL_BYTES=536870912 R3_POOL_SIZE=4 R3_SOCKET_TIMEOUT_MS=3000 R3_FAULTS=true python3.14 scripts/phase10f-r3-capacity.py`。正常矩阵各档3次预热后计30/30/30/32个请求。建库、迁移、编译、EXPLAIN和故障恢复均在计时区间之外。

历史64047000及55991000数据保留其原环境含义。本轮同条件A/B使用冻结R3运行源码，保持相同数据、4连接池、索引、Clock及读快照，交替顺序，3次预热后各30次。其参考/候选p95分别为 274.173/136.887ms，计入控制器与JSON序列化。该对照独立于HTTP容量矩阵。

512MiB缓冲区和三个索引为隔离环境条件，正式部署前需协调相应配置和迁移。

最终容量运行 `r3-capacity-82518000`，原始证据位于 `r3-evidence/`。最终 JAR SHA-256 为 `6be8cf847ee5436f2d77defa731eb3f060f8e0b0a0b4ecd93e81ae44f8b0d261`。
