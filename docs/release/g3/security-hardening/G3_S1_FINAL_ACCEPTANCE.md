# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

P1_A_CREDENTIAL_ISOLATION: PASS
P1_B_OPTIMIZATION_SAFE_GUARDS: PASS
P1_C_INSTALL_APPROVAL_GATE: PASS
P1_C_CONTENT_SIGNOFF_GATE: PASS
P2_PREFLIGHT: PASS
P2_RESOURCE_OWNERSHIP: PASS
FRESH_71_MIGRATIONS: PASS
ROLE_AUTHENTICATION_TESTS: PASS
FINAL_JAR_SMOKE: PASS
INSTALL_START_STOP: PASS
BACKUP_RESTORE: PASS
NEGATIVE_TESTS: PASS
EVIDENCE_INTEGRITY: PASS
G3_SECURE_INSTALL_GATE: PASS
CONTENT_HUMAN_REVIEW: PENDING
SAFARI_REAL_DEVICE: PENDING
PHYSICAL_MICROPHONE: PENDING
DEPLOYMENT_AUTHORIZATION: NOT_GRANTED
PERSONAL_BETA_IN_USE: NOT_YET

三个P1已通过实际整改与定向回归。普通/-O/-OO/两种环境优化均拒绝无效输入；app密码无法登录迁移账户；运行时仅app凭据，受控迁移DDL及时撤回；未经独立审批的install和未经真人内容记录的正式初始化拒绝。真实资源身份保护、71迁移、Java/Web、启停、备份/独立恢复均已复验。没有在本轮测试中发现未解决的新安装P0/P1；该结论限于已列明的本地信任模型及覆盖范围，不是任意恶意本机操作者安全证明。

可以签署技术安全门禁G3_SECURE_INSTALL_GATE_PASS；不代表已批准部署或课程已审。用户下一步需核对新脚本SHA和具体正式资源清单，真人阅读课文并逐段听审10段音频、核实文本/声音使用权、填写独立内容签署；再单独明确批准绑定本候选的安装记录及有效期。之后才允许实际安装。Safari和实体麦克风、睡眠唤醒与长期资源/电池影响按真实使用阶段另验。无课程安装不在当前授权范围。

