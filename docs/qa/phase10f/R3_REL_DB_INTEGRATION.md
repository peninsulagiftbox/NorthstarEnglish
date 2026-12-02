# R3-REL 数据库依赖

**MIGRATION_DEPENDENCY_BLOCKED**。

R3-DB 的 R3_MIGRATION_RECONCILIATION.md、R3_MIGRATION_ROOT_CAUSE.md、R3_FLYWAY_FAILURE_RECOVERY.md 均标记执行中。已识别账号/教学 V014.01 分叉和外键前导索引错误 1553；来源新增 V016.00/01/02 协调账号，但不能据此声明完整历史矩阵通过。

未执行014路径的 V008、独立非空教学014路径、账号014成功路径、旧 Attempt/Quiz/作文 Revision/录音/概念/教学计划完整恢复仍缺最终证据。账号成功路径被来源明确拒绝自动升级。

idx_attempt_owner_exercise(owner_key,exercise_id)、idx_attempt_owner_report(owner_key,id,correct)、idx_context_purpose_baseline(purpose,baseline_attempt_id) 尚未进入正式迁移。责任模块 R3-DB 需交付不可变 SQL 清单/校验和、支持与拒绝路径、独立恢复及完整性对账，然后才能开始最终发布迁移演练。未自行编号或改写历史 SQL。

**PERSONAL_TARGET_MIGRATION_NOT_VERIFIED**；未连接个人数据库。
