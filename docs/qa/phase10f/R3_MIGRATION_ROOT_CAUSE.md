# R3 迁移根因（执行中）

原账号 V014.01 保留于 `scripts/phase10f-r3/immutable-account-history/`，SHA-256 为 `c7895f88b9dc4120dd9a1d56e48c06610eccb972af97cd7f7773fc68eb3d267b`，未修改。

真实隔离 MySQL 元数据见 `r3-evidence/r3-before-{foreign-keys,indexes,columns}.tsv`。`vocabulary_favorite.knowledge_point_id` 的主键同时支持**该表指向 knowledge_point 的出站外键**；不是已观察到其他表引用收藏表。改为 owner 前导复合主键后，失去 knowledge_point_id 前导索引，所以 MySQL 拒绝删除 PRIMARY。旧主键已保证旧数据无重复，旧 owner 统一映射到保留账户 UUID。

阅读进度、写作草稿、测验进度有相同前导列依赖；真实重演还确认 `writing_revision.uq_revision_number(task_id,version_no)` 支持 task_id 出站外键，直接改为 owner 前导唯一键也报 1553。失败日志保留，没有原地重试或 repair。

修复采用独立非唯一支持索引，保留外键及其 NO ACTION 行为；非唯一是为了允许两个账户收藏同一内容。V016.00 补 writing_revision 支持索引，V016.01 补其他索引并映射 owner，V016.02 恢复教学计划不可变触发器。迁移窗口应用必须停止；失败库拒绝启动，恢复到新目标再演练。

本轮新写的 V016.01 一旦执行即保持不变，后续确认的问题通过尚未占用的前置 V016.00 协调。旧 014/015 SQL 未重写。应用正式加载路径仍只含教学分支的 014.01。

已通过恢复副本上的重复收藏拒绝、孤儿拒绝、被引用父记录删除拒绝、不同 owner 同内容收藏（事务回滚）测试。见 `r3-evidence/r3-sql-checks.json`。完整账号会话、历史作文/录音与非空教学分支组合尚待验证，不能用当前有限 fixture 替代全部验收。
