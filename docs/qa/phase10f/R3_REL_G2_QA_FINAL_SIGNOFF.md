# R3_REL_G2_QA_FINAL_SIGNOFF

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_QA_FINAL: PASS，QA01–QA13全部重放通过，绑定本轮manifest/JAR。

| 编号 | 本轮检查 | 证据 | 结果 |
|---|---|---|---|
| QA01 | 跨课/概念/真实报告 | r3-transfer-browser.json, policy-results.json | PASS |
| QA02 | 曝光及可信hint排除 | extended-results.json, final-jar-hint-results.json | PASS |
| QA03 | 仅音量变化不构成迁移 | audio-only-results.json | PASS |
| QA04 | easy拒绝，自评不计客观分数 | audio-only-results.json | PASS |
| QA05 | unknown/重复/无基线排除 | policy-results.json | PASS |
| QA06 | 23h/24h/72h/+1s、5d/9d/+1s | policy-results.json | PASS |
| QA07 | V1/V2/Revision/非零offset/API重启 | r3-coexist-browser.json | PASS |
| QA08 | 断网outbox沿用eventId | final-jar-extended-results.json | PASS |
| QA09 | 双标签CAS/复习幂等 | final-jar-extended-results.json, tests-concept日志 | PASS |
| QA10 | 83来源5页无重漏 | queue-results.json | PASS |
| QA11 | 22卡及旧卡due/reps不变 | queue-results.json | PASS |
| QA12 | 登录/退出/过期身份头/A重登 | final-jar-extended-results.json, LocalAccessFilterTest | PASS |
| QA13 | A/B报告/实例/来源/录音隔离 | final-jar-extended-results.json | PASS |

Java核心/教学/概念与相关目录、音频、来源、导入、R1原子性、测验规模回归已实跑。Node43、Python3、typecheck/lint/build通过。原4项SKIP中：CoreContent两项资源条件已在catalog运行，TeachingContract已在teaching运行；ContentImportBaselineWindowTest是旧漏洞复现（预期已提交错误窗口），不适用于已修复最终代码，明确不执行/不计通过，其修复由ContentImportR1IntegrationTest覆盖。ContentImportRestoreIntegrationTest专用旧恢复入口以本轮新卷完整恢复、正式JAR和逐值对账替代，不伪称该测试类运行。

Chrome固定时钟用于边界，最终JAR Chrome/WebKit用于生产产物，不互相冒充。无真实hint UI、实体麦克风/真实Safari/真人课程审校结论。已测范围未发现未解决产品P0/P1。


环境记录：并行隔离矩阵期间qa-core与qa-teaching容器其后被Docker OOM停止；对应Java组及策略/分页测试在此前已完整通过。最终容量使用新独立库、无同时构建/迁移/其他测试，未出现OOM；最终JAR恢复与浏览器另行通过。关闭记录保留各容器State/OOMKilled，全部本轮容器停止、卷保留。不把环境OOM隐藏或冒充产品稳定性长期证明。
