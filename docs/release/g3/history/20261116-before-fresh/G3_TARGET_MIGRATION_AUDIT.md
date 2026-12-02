# G3_TARGET_MIGRATION_AUDIT

日期：2026-11-16（Asia/Shanghai）。范围：G3 准备；未获个人目标读取及部署授权。

PERSONAL_TARGET_HISTORY_NOT_VERIFIED / G3_APPROVAL_BLOCKED_TARGET_HISTORY。

只读目标数据库核验没有获准，也没有连接。实际数据库名、server_uuid、容器/实例、Flyway history、Schema、账号/教学结构、媒体关联、未同步记录均未知。不得把.env默认值或测试容器名字当目标身份。

授权后一次只读核验范围：确认明确指定的容器ID及卷挂载、SELECT VERSION()/@@server_uuid/DATABASE()、project_identity、Flyway installed_rank/version/type/script/checksum/success、information_schema的表/列/索引/外键/触发器/授权元数据；必要时只查关联完整性计数，不读取作文正文、录音内容或密码。浏览器未同步草稿由用户在原origin检查，不能用SQL推断IndexedDB为空。不执行启动应用、migrate、repair、clean、UPDATE或备份。

离线复用 `python3 scripts/r3-db-g2/select-history.py <明确获准导出的history.tsv>`；结果HISTORY_SIGNATURE_MATCH_ONLY只是签名匹配，仍需完整Schema依赖和真实Flyway validate。G3已对本轮合成历史执行，选择teaching；与个人目标无关。

| 目标历史 | 唯一可支持动作 |
| --- | --- |
| 非空013.04且014未执行 | 校验全部旧checksum，teaching至019.03 |
| 已成功教学014/015 | teaching，继续016/019，不改写014 |
| 原账号014成功 | account，后续017/018/019；必须有受支持FK前导索引 |
| 账号014部分DDL失败 | 保留现场；需故障前可信完整备份，新空目标恢复后teaching；无备份则BLOCKED |
| 未知、混合、checksum不符、索引不支持 | BLOCKED，另做隔离验证 |

账号C路径必须核对vocabulary_favorite(knowledge_point_id)、reading_progress(exercise_id)、writing_draft(task_id)、quiz_progress(version_id)、writing_revision(task_id)等实际外键支撑索引的列顺序；合成成功不能外推。禁止同时加载account/teaching或根工作区冲突的014。G2完整矩阵为历史证据，见docs/qa/phase10f/R3_REL_G2_MIGRATION_MATRIX.md；本轮不重复全矩阵，不声称个人路线已确定。
