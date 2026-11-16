# R3_REL_G2_FINAL_ACCEPTANCE

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

**G2_INTEGRATION_PASS**

- `G1_PERF_INTAKE: PASS`
- `G2_DB_INTAKE: PASS`
- `G2_QA_INTAKE: PASS`
- `G2_SOURCE_INTEGRATION: PASS`
- `G2_MIGRATION: PASS`
- `G2_FINAL_ARTIFACT: PASS`
- `G2_CAPACITY: PASS`
- `G2_QA_FINAL: PASS`
- `G2_RESTORE: PASS`
- `G2_INTEGRATION: PASS`
- `G3_RELEASE_CANDIDATE: PENDING`

DB/QA由R3-REL独立正式接收；PERF/DB/QA进入同一候选；全部必要工程门禁本轮实跑。无未解决源码冲突，已测范围未解决产品P0/P1为0。未以旧专项成绩替代统一候选成绩。

G3仍待：用户审核最终候选与部署授权；实际个人目标history/Schema/依赖/可信备份核验及合法路线选择；真实设备/麦克风与Safari手工检查、真人课程和素材授权审校；部署/端口/媒体权限/回滚与目标环境复验。没有自动部署或RC_READY_FOR_APPROVAL签署；G1既有签署持续有效。


环境记录：并行隔离矩阵期间qa-core与qa-teaching容器其后被Docker OOM停止；对应Java组及策略/分页测试在此前已完整通过。最终容量使用新独立库、无同时构建/迁移/其他测试，未出现OOM；最终JAR恢复与浏览器另行通过。关闭记录保留各容器State/OOMKilled，全部本轮容器停止、卷保留。不把环境OOM隐藏或冒充产品稳定性长期证明。
