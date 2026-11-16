# G3 本地测试服启动

2026-11-16 Asia/Shanghai。用户明确授权“授权部署本地测试服”。

复用G3-S1既有v5隔离测试实例，不运行正式install，不创建正式personal-beta目录/Volume，不代签课程。保留既有合成测试数据；如注册试用账号，数据只进入这个测试实例，不自动迁入未来正式库。不要当作唯一个人学习资料存储。

入口 http://127.0.0.1:3100；API 127.0.0.1:51782；测试MySQL 127.0.0.1:53308。容器northstar-g3-install-s1-20261116-v5-source，卷同名加-data。仅启用了该测试实例，没有启停/修改其他项目资源。

执行前重新核对S1安装器23文件与canonical SHA、Java21/Node22、三个测试端口、现有容器身份及loopback映射。可用磁盘约15.84GiB。本轮未创建新数据库卷。

安全入口 personal-beta.py start --root <S1工作树>/.local/g3-s1/full-20261116-v5/target 退出0。API及Web代理health均HTTP200、DB UP、migrationVersion 019.03；登录页HTTP200。原始结果见docs/release/g3/activation/local-test-{start,smoke}.json。没有执行登录作答、Safari实体设备/麦克风或真人课程验收。

新增scripts/local-test/Start.command、Stop.command、Status.command，固定调用已核对的S1安全入口和此测试root；停止保留Volume。脚本zsh语法及git diff --check通过。未改安装器或业务代码，无需重新编译业务；未commit/merge/push。

仍需：真人内容审核/权利确认、正式安装独立批准、真实学习与个人备份恢复。主G3状态继续AWAITING_CONTENT_REVIEW，LOCAL_TEST_SERVER单独记录RUNNING，不提前签PERSONAL_BETA_IN_USE。独立安全工作树及其测试数据目录必须保留。旧脱敏包是之前准备阶段快照，本轮结果另存本地，未把测试数据打包。
