# 10F-R2 Flyway 分叉对账

`TARGET_FLYWAY_HISTORY_NOT_VERIFIED`。审计了本地工作树、Git 引用及 R1 冻结证据。两个文件来自共享提交上的不同未提交工作区。

| 原始迁移 | SHA-256 | Flyway checksum |
| --- | --- | ---: |
| 教学 `V014_01__teaching_plans_and_evidence.sql` | `0e49a5506d0f06a3929aec1c3d178e67c40547f1d25017735f47154d1cca50e6` | -1260699009 |
| 账号 `V014_01__accounts_and_auth_sessions.sql` | `c7895f88b9dc4120dd9a1d56e48c06610eccb972af97cd7f7773fc68eb3d267b` | 1429716001 |

教学候选保持原 SQL，空隔离库升级至 015.05。非空 013.04 升级后，61 张旧表逐值摘要及旧媒体摘要一致。合成 V008 备份恢复到新容器再升级，35 张旧表逐值一致。教学故障夹具保留失败 history 和部分 DDL。

账号 SQL 在新建隔离库原样执行，到第 55 行修改 `vocabulary_favorite` 主键时返回 MySQL 1553。此前账号表、会话表及旧 owner 重写已提交。Flyway 记录 `014.01 success=0`，切换到教学候选时校验拒绝。见 `evidence/r2-account-history.tsv`、`r2-account-schema.tsv` 和 `r2-account-audit.json`。这个失败只描述合成隔离库。

| 起点 | 路径 |
| --- | --- |
| 空库或确认止于共同前缀 | 教学 015.05 路径已在合成库验证 |
| 教学 014.01 | 保留原 SQL 与后续教学迁移，目标实际历史待核验 |
| 账号 014.01 成功 | BLOCKED，保留原文件和 history，需按实际 Schema 演练独立恢复或专用升级路径 |
| 账号部分 DDL 或失败 history | BLOCKED，从分叉前可信备份恢复到独立实例，逐值核对后再审定切换 |
| 账号从未执行且最终需合入 | 待核实后分配合法新版本，先解决外键所需索引、教学表固定 local owner 和课版恢复回填，再验证数据映射与账号边界 |

取得只读授权后，在用户指定实例执行以下查询，并从 information_schema 取相关列、索引、外键、检查约束及触发器。返回迁移元数据即可。

```sql
SELECT @@server_uuid, VERSION(), DATABASE();
SELECT installed_rank, version, description, script, checksum, success
FROM flyway_schema_history ORDER BY installed_rank;
```

比对 user_account、auth_session、vocabulary_favorite、study_resume、exercise_attempt、learning_plan、plan_instance 和 lesson_version_resume，并核对是否有 DDL 对象领先于成功 history。
