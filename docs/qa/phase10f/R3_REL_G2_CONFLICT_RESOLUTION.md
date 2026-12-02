# R3_REL_G2_CONFLICT_RESOLUTION

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_SOURCE_INTEGRATION: PASS。

| Base/G1与输入 | Resolution | Verification |
|---|---|---|
| ContentImport G1/QA相同；DB两处差异 | 精确断言仅增加019.03白名单及教学快照表；非整文件盲覆盖 | package、内容导入/恢复7项、R1历史原子性 |
| G1/QA其余498输入一致；DB其余200输入对应一致 | 保留G1全部53项既有整合成果 | signed478及转移1334哈希对比 |
| LocalAccessFilter/EvidenceReportController/AssessmentController、owner/Quiz/Attempt、录音/概念来源/版本恢复 | 原样保留G1 | 核心16、教学5、概念、QA01–13及正式JAR容量/浏览器 |
| Flyway/锁文件/构建 | 新增V019原字节；同时保存两套互斥目录；JAR默认teaching，account须独立覆盖location | A/B/C/D、错误路线validate拒绝、EXPLAIN及索引复用 |

没有修改已执行SQL；不存在未解决源码冲突。旧目录大组测试出现夹具污染和连接超时，改为分库后全部复验通过，不改生产代码。
