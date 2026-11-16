# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

95项人工门禁/内容拒绝 + 65项产物/资源/运维守卫 = 160项，通过全部五种Python模式。详尽逐项expectedRejection、exitCode、errorType、resourceBefore/After与副作用结果分别见negative-results.json和guard-results.json。

覆盖缺失/空白/CLI-only审批、错误候选/JAR/迁移/脚本/卷/路径、撤销/过期、无内容审校、内容hash变化、音频权利与逐段审核缺失、合成审批不能授权正式资源、既有目录、非法目标、缺失Java；并覆盖实际JAR/SQL/manifest摘要错误、错误Docker标签/卷身份/容器ID、既有卷、磁盘不足、非法候选路径、损坏备份、恢复摘要不一致和未知PID。

四角色认证和SQL越权另在源库与恢复库真实执行；schema值快照相等。所有失败测试均直接失败，不skip、不转PASS。最初非法路径夹具仍位于允许范围、资源快照使用动态运行时长的测试误报已修正，原失败日志保留在failures/，不计入最终通过数。

