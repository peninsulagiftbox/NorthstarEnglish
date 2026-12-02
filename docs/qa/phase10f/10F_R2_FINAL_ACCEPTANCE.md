# 10F-R2 最终验收

运行标识 `northstar-phase10f-r2-1113`，2026-11-13（Asia/Shanghai）。

| 条目 | 结果 |
| --- | --- |
| R2-01 | 教学路径通过隔离验证。账号分叉复现部分 DDL，目标历史 BLOCKED |
| R2-02 | 100k 两种样本在较低争用时低于 500 ms，固定时钟报告对账相同，高争用超预算，完整容量验收未关闭 |
| R2-03 | Chrome 迁移正负例与 HTTP 延迟边界通过，完整矩阵部分覆盖 |
| R2-04 | V1 非零偏移与 V2 隔离通过，复习跨版本及 CAS 通过，剩余组合见兼容性报告 |
| R2-05 | Chrome 合成设备、权限拒绝和 WebKit 冒烟通过。Firefox 环境阻塞，实体 Mac 与真人审校待验收 |
| R2-06 | 教学 JAR 已绑定哈希，隔离恢复 78 表通过。前端按独立端口构建，多个 BUILD_ID 的浏览器证据不能作为单一整合发布候选 |

Java 教学组 5 项、主组复跑 52 项、10E-R1 5 项通过，其余 catalog、normalization、sources、concept、multi 分库组通过。Node 43、Python 26、TypeScript 和生产 build 通过，lint 0 错误、1 个既有警告。失败及复跑日志随包保留。

结论见 [Beta 发布门禁](NORTHSTAR_BETA_RELEASE_GATE.md)。
