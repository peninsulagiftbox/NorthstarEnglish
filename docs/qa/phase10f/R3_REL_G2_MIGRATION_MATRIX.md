# R3_REL_G2_MIGRATION_MATRIX

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_MIGRATION: PASS。

| 路线 | 独立验证 | 逐值核对 |
|---|---|---|
| A 未014非空013.04 | teaching→019.03 | 61表1221单元格 |
| B 教学015.05非空 | teaching→019.03 | 77表8039单元格 |
| C 原账号014成功且原有FK索引 | account→017/018/019 | 63表1251单元格，owner无转换 |
| D 原账号014真实1553部分失败 | 保留现场；故障前dump→新卷→teaching | 恢复61表1221单元格完全一致，再合法升级 |

C不代表任意账号库支持升级，五项先存FK支撑索引前提有记录；误选teaching真实validate失败。只有A/B/D升级允许local→预留UUID映射，其他列不变。全部外键反连接通过，触发器恢复，重启/重复迁移通过。三V019字段顺序/BTREE/可见性与真实EXPLAIN保留；等价异名索引复用，未手工补性能索引。个人历史未读取。
