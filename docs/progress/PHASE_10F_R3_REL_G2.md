# Phase10F R3-REL G2

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

结果：G2_INTEGRATION_PASS；G3_RELEASE_CANDIDATE_PENDING。

修改仅在新G2树：ContentImport两处019.03适配、三条V019、双迁移路线、DB/QA验收脚本/夹具及本阶段报告。保留G1全部已签署dirty业务。

验证：真实Java21 package、MySQL A/B/C/D/恢复及逐值核对、Java相关回归、Node22 ci/typecheck/43测试/lint/build、Python3项、Chrome/WebKit、QA01–13、正式JAR HTTP/重启/账号/录音/断网/CAS；100k并发p95 148.192/167.459/173.342/316.935ms。全部实际日志和失败复跑保留。截图：docs/qa/phase10f/r3-rel-g2-evidence/final-chrome.png、final-webkit.png、extended-browser.png及output/playwright/phase10f。

所有条件SKIP、失败原因、时钟/脚本修正和测试夹具污染见G2_QA_FINAL_SIGNOFF、FINAL_ARTIFACT_VALIDATION及原始日志。未解决产品P0/P1（已测范围）0。个人目标未核验，实体麦克风/Safari和真人审校未测；下一步G3需另行审核，未部署。
