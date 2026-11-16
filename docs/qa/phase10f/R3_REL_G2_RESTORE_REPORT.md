# R3_REL_G2_RESTORE_REPORT

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_RESTORE: PASS。campaign新MySQL8.4.9、新卷、非空全量dump及实际合成媒体/录音；保留原history/trigger dump，不使用repair/clean/baseline、不关闭外键。循环依赖先装表与数据，逐条ADD FK真实校验。79表8075单元格恢复/重启完全一致，全部FK无孤儿，媒体/录音逐文件SHA一致。

旧课程/Attempt/AttemptContext、Quiz、学习实例、Revision、概念来源/卡、旧句卡、媒体、恢复点和owner数据均在全表逐PK/逐列HEX快照内。原始NULL/JSON/毫秒保留，不只比较行数。最终JAR在该恢复库真实读取录音、提交Quiz、重复event返回同结果、重启前后逐值再次一致。登录会新增auth_session，最终对账明确在重启后重新登录前执行，避免把合法新增会话当数据漂移；登录后的真实读取/幂等另留HTTP证据。所有失败和卷保留。
