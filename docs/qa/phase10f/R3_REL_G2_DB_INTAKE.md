# R3_REL_G2_DB_INTAKE

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_DB_INTAKE_PASS。DB ZIP固定SHA `122fb1031ce46375cb18b4c8947378bcdab04487fefa058b008b2ba2f1acdcc9` 匹配；3208条目，3207文件、200候选文件、2515条命令日志SHA逐项核实。SQL全部对照MIGRATION_SIGNATURES原SHA，已执行历史不改写。

独立campaign 1794800532459836000完成A/B/C/D、1553真实重现/合法修复、非空升级恢复、等价索引复用、两线Schema收敛及恢复库HTTP/重启复验，RESULT/QUALIFICATION均PASS。脚本先审计：新建唯一标签容器/卷，个人库无连接入口；凭据仅私有.local，不打包。

历史选择器只提供checksum匹配路线，仍要求Schema清单、可信完整备份及真实Flyway validate；它不证明任意C历史满足依赖。失败历史返回RESTORE_REQUIRED，未知历史拒绝。个人目标仍PERSONAL_TARGET_HISTORY_NOT_VERIFIED。
