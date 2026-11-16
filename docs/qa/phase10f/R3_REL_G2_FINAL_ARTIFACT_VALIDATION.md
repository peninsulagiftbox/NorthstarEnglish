# R3_REL_G2_FINAL_ARTIFACT_VALIDATION

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_FINAL_ARTIFACT: PASS。项目级Java21.0.12.1、Maven3.9.9，真实package含单测成功；Node22.23.2/npm10，离线npm ci、typecheck、43测试、lint、production build退出0。未改全局版本。

最终JAR以java -jar在本轮恢复库运行：登录/退出401、目录、教学计划/五层报告、历史录音读取、真实Quiz提交/重复同event幂等、API重启前79表逐值一致及重启后再次读取通过。最终Web+JAR Chrome/WebKit登录、五层报告通过；正式JAR扩展Chrome断网重放、双标签200/412、Quiz/Assessment提交、账号A/B/来源/录音隔离、A重登及hint排除通过。版本、作文Revision、非零offset与迁移/保持边界另由同源码固定时钟QA与非空矩阵覆盖，不冒充正式JAR可控制系统时间。

证据：final-jar-restored-http.json、final-jar-extended-results.json、final-jar-hint-results.json、final-chrome/webkit-result.json、owned-processes.jsonl及原始启动日志。生产JAR故障恢复503/200见容量fault。
