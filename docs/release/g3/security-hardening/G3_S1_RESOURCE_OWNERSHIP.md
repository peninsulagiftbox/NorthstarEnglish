# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

资源创建前检查精确Compose项目、容器名、新卷名未占用；已存在目标拒绝。所有Docker变更使用登记的项目/容器ID，不模糊停止名称。对已创建对象每次SQL/Compose操作检查容器ID、名称、campaign及Compose标签、实际卷挂载、卷标签与固定MySQL镜像ID。迁移前检查server_uuid；服务停止先验证Docker身份再验证service-runner.py、日志标记与PID，不发送未知PID信号。

没有prune、down -v、自动删卷或递归删除目录。异常保留现场。实际未知标签/卷/容器ID和已占用卷拒绝测试的资源状态哈希前后相同；测试只读检查其他资源状态，没有操作其他项目。

实际Java路径由--java或项目JDK21定位，校验存在/可执行/Java21/本机架构，安装与启动记录同一路径；Node22及相邻npm实际执行检查。install在所有必要检查后才创建目录。

峰值预算：artifactBytes=527447197；requiredFreeBytes=11792312634；actualFreeBytes=20314886144；Docker memory=8319705088字节。包含产物双份、数据库/恢复/转储及日志/OS余量。备份/恢复另按实际卷和媒体量重算。当前可用不是未来容量保证；swap采样见preflight-results.json，不把短时PASS当长期稳定性PASS。

