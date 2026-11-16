# R3-DB G2 迁移目录合同

这两个目录是互斥的 Flyway locations，不能同时加载，不能与根目录现存账号 014 混用。
根工作树业务修改和原账号 SQL 保持不动；R3-REL 将选定目录整体集成到其已验收候选，并独立复验。

| 已核实历史 | 实际执行路线 | 限制 |
| --- | --- | --- |
| 未执行 014（本次非空起点 013.04） | teaching：原教学 014/015 → 原 016.00/01/02 → 019.01/02/03 | 全部旧迁移 checksum 必须匹配 |
| 教学 014 已成功（本次非空起点 015.05） | teaching：validate → 后续 016 → 019 | 不重新执行/改写 014 |
| 原账号 014 已成功 | account：原账号 014 校验 → 新 017.01–05、018.01–06 → 019 | 017/018 为账号支线的新教学迁移；从不改名数据库历史。成功历史夹具在执行原014前有外键支持索引，实际目标必须验证这些依赖 |
| 原账号 014 部分 DDL 失败 | 保留原实例及 success=0；从故障前完整备份恢复到全新空卷 → 校验 → teaching 路线 | 无故障前备份不支持自动恢复；禁止把部分 DDL 库当作成功历史升级 |
| 未核实/不明/混合历史 | TARGET_HISTORY_NOT_VERIFIED / BLOCKED | 禁止推断个人环境可升级 |

账号成功路线的 017.01 和 018.01 在**新建**教学 owner 字段时直接使用 CHAR(36)，不再建立 local-only CHECK；其余教学 SQL 来自已验收集成候选。018.06 补账户维度的评测观察。教学路线保留已经存在的 016 原件：016.00 先保留 writing_revision.task_id 前导索引、暂卸 plan_instance 不可变触发器；016.01 补其余外键支持索引、映射明确的 local owner；016.02 立即恢复不可变触发器。执行期间应用必须停止，任何失败先保留现场，以备份在新卷恢复，不启动部分迁移状态应用。

1553 根因：外键子表索引必须以外键列开头。收藏主键由 knowledge_point_id 改为 (owner_key, knowledge_point_id) 后不再支持原外键。reading_progress、writing_draft、quiz_progress 和 writing_revision 唯一键也存在同类依赖。修复保留非唯一的旧前导列索引，允许多个账户独立收藏相同内容，不删除外键，不关闭 FK 检查。

019 三条正式性能迁移：

- exercise_attempt(owner_key, exercise_id)
- exercise_attempt(owner_key, id, correct)
- attempt_context(purpose, baseline_attempt_id)

前两条依赖账户 owner_key；第三条依赖教学 attempt_context。SQL 按有序列前缀检查可见、无前缀长度、升序 BTREE 索引，有等价索引则复用，名称相同但定义不兼容时执行失败并停止，不静默替换。

独立空库引导沿用项目 project_identity 约定：在真正空 schema 上让 Flyway 以空 location 创建零条迁移的 history，再创建 project_identity，然后加载正式 location。没有 baseline，没有伪造已执行迁移。备份恢复不使用此引导，目标必须完全为空，恢复真实备份中的 history。

恢复保留原 mysqldump 与触发器 dump；因 lesson/current-version 循环外键，将外键定义延迟到全部表和数据装载后逐条 ADD，始终启用 FK 检查，最后恢复触发器。对所有外键执行反连接完整性检查。逐值对账逐列 HEX，保留 NULL/JSON/毫秒时间，唯一允许的旧值映射为 local → 预留账户 UUID；恢复/重启则无任何值转换。

完整脚本：scripts/r3-db-g2/verify.py。依赖 Python 标准库、Docker mysql:8.4.9、项目级 Java21、Maven Wrapper3.9.9及既有Maven依赖缓存。候选是 R3-REL G1-02 已验收后端（包中提供源码快照）；历史前置 jar、教学 a/b 合成包、WebM夹具及本地内容一并封装。不会读取 .env，不接受任意目标数据库参数，只创建唯一标签的新容器/卷；结束只停止本次容器，保留卷和失败现场。测试账户权限仅用于隔离验收，正式运行应沿用 R3-REL 已签署的最小权限配置。

原始依据：[MySQL 外键索引要求](https://dev.mysql.com/doc/refman/8.4/en/create-table-foreign-keys.html)、[Flyway Validate](https://documentation.red-gate.com/flyway/reference/commands/validate)、[Flyway MySQL DDL 事务限制](https://documentation.red-gate.com/fd/frequently-asked-questions-277579363.html)。
