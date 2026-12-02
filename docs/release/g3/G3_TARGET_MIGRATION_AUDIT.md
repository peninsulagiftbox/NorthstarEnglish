# G3 首次安装迁移核验

2026-11-16。决策为 `FRESH_PERSONAL_INSTALL_CONFIRMED`。旧个人数据库迁移核验不再是本次安装前置条件。历史审计全文与兼容路线保存在 `history/20261116-before-fresh/G3_TARGET_MIGRATION_AUDIT.md`。

## 唯一初始化路线

1. 新建独立 MySQL 8.4.9 实例及空数据库，查询 information_schema 确认为 0 表，无 Flyway history。
2. 将 `database/fresh-install/V000__project_identity.sql` 与冻结 G2 的 `database/r3-g2/teaching/V*.sql` 暂存到独立目录。`scripts/g3/fresh-route.py` 输出逐文件 SHA256。仅这一目录传入 Flyway。
3. `FreshMigrate.java` 直接执行 Flyway migrate。clean 禁用，baseline-on-migrate=false，validate-on-migrate=true。V000 后从 V001 执行完整既有迁移。
4. 最终版本 019.03，71 条成功历史。80 张表包含 Flyway history、账号、鉴权、教学、Quiz、作文、录音、复习和证据报告所需结构。
5. 启动 G2 最终 JAR，验证账号与教学共存，进行真实 HTTP 合成测试。重复 migrate 后历史及全表数据保持一致。

原 V001 引用了项目身份表，旧工具在 Flyway 外预建该表。本轮通过新增仅用于空库的 V000 消除这个隐含步骤。已有环境继续使用原路线，不能向已有 history 注入 V000。

三条 V019 索引逐列实测通过。

| 索引 | 表 | 列顺序 |
| --- | --- | --- |
| idx_attempt_owner_exercise | exercise_attempt | owner_key,exercise_id |
| idx_attempt_owner_report | exercise_attempt | owner_key,id,correct |
| idx_context_purpose_baseline | attempt_context | purpose,baseline_attempt_id |

实测导出 593 个列、423 个约束元数据行、65 个触发器。147 个外键逐个反连接检查为 0 孤儿。恢复后所有约束及触发器定义与源一致。元数据及恢复摘要详见 `fresh-install-result.json`，逐迁移 SHA256 见 `fresh-route-manifest.json`。

本轮从空库执行至生产 JAR、账户 A/B、听写幂等、Quiz、作文、合成录音及字节回读、复习、教学测验与五层报告。延迟窗口尚未经过，报告保持未到期语义。API/DB 重启、重复 migrate、独立恢复后均重新读取。

复现命令在项目根执行。

```sh
python3 scripts/g3/fresh-install-rehearsal.py --candidate /Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish
```

该命令只接受冻结候选，自动新建带 campaign 标签的隔离测试资源。退出停止本轮容器，保留卷及失败现场。正式安装命令见审批单。
