# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

正式运维入口stop先停写，备份SHA验证后恢复到新专属卷/新UUID/新凭据。真实核验79张业务表、8725单元格逐值一致；Flyway history、媒体/合成录音逐文件SHA和147外键零孤儿通过。FK分批建立并校验，未关闭外键检查。schema转储不包含mysql账号表，旧私有配置不覆盖新凭据。

源库/恢复库SHOW GRANTS与认证负向测试均通过。恢复副本通过自己的operationsRoot启动最终Java/Web、重新登录并读取原作文与进度，随后安全停止。服务启停保留所有卷。完整比较见operations-retest-results.json、operations-restore-exact-comparison.json和restored-role-results.json。

实际私有备份、配置和SQL/单元格原始数据仅存于.local/g3-s1/下0700目录/0600文件，不进入公开证据包。证据包只收摘要、脱敏认证结果、执行命令、迁移与选定失败/技术日志；不声称全部原始私有日志随包提供。未来个人真实备份仍需获批后另验，当前仅合成数据。

