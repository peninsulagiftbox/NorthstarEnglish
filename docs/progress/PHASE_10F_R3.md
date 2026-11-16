# Phase 10F-R3 执行进度（未完成）

独立worktree：`phase10f-r3/NorthstarEnglish`。保留主目录及R2原状态，无commit/merge/push，无个人数据库操作，无部署。

1. 冻结1250份R2输入源码；归档原账号014.01。新增016协调迁移，合并账号代码并补齐教学/恢复点/报告/导出的账户范围，兼容旧录音路径，更新导入器最终schema识别。
2. 核心文件：`apps/api/src/main/resources/db/migration/V016*`、`apps/api/src/main/java/local/northstar/{teaching,study,practice,exportimport,catalog}/`、`scripts/phase10f-r3*`。证据：`docs/qa/phase10f/r3-evidence/`。
3. 原账号1553隔离复现、独立卷恢复、旧字段对账、016.02升级、重复执行和收藏正负SQL通过。Java单元26执行/41跳过，Node43、Python26、TypeScript、lint通过。失败首轮日志保留。浏览器/集成、容量、完整矩阵进行中，尚不能发布。
4. ENGINEERING NOT VERIFIED；INTEGRATION BLOCKED；PERSONAL_BETA NOT_READY；DEPLOYMENT NOT_AUTHORIZED。个人目标历史、真人审校、实体设备均未授权或未验证。继续当前R3，不进入R4。
