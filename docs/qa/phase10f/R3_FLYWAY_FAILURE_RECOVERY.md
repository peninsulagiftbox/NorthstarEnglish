# R3 故障恢复（执行中）

执行脚本：`scripts/phase10f-r3-migrations.py`；日志、history、列/索引/外键拓扑、逐列HEX数据快照、故障前合成SQL备份在 `r3-evidence/`。

已确认原账号014.01在收藏表报1553，history success=0，前序DDL提交。故障现场未repair。新建独立容器/卷，从故障前013.04完整备份恢复；课程与当前版本存在循环引用，故采用新空目标建表/载入数据后逐条ADD FOREIGN KEY的路线，每条约束启用校验。应用触发器最后恢复。未执行备份中的 FOREIGN_KEY_CHECKS=0，不丢弃最终约束。

恢复前后全部旧表数据逐列HEX对账一致；升级至016.02后，按原列投影逐值比较，唯一允许的转换是 local owner → 固定保留账户UUID。再执行迁移返回无待迁移。机器可读结果：`r3-evidence/r3-migration-result.json`。

限制：当前合成旧库主要包含Demo、收藏、阅读进度、写作草稿和恢复点。非空旧Attempt、录音、作文Revision、概念卡与教学计划组合仍需补齐；当前PASS只覆盖已明确执行的数据集。
