# G3 首次个人安装决策

2026-11-16，Asia/Shanghai。

`FRESH_PERSONAL_INSTALL_CONFIRMED`。用户确认首次正式安装，创建全新的个人学习数据库。没有旧个人学习记录或旧录音需要继承。本次无需旧个人库身份、只读核验授权或 Flyway 历史协调。

本轮授权覆盖隔离安装验证、运行方案、脚本演练及审批材料。`DEPLOYMENT_AUTHORIZATION=NOT_GRANTED`。正式目录、正式 Compose 资源和个人服务须在用户另行明确批准具体清单后创建。

初版 G3 报告与全部旧库兼容方案保存在 `history/20261116-before-fresh/`。历史教学与账号路线继续用于未来升级或其他环境，不作为本次前置条件。当前入口以本目录更新文档、`fresh-install-result.json`、`operations-result.json` 和 `G3_STATUS.json` 为准。

首次路线采用新增 V000 建立项目身份，再执行冻结 G2 teaching 路线 V001–V019.03，共 71 条迁移。V014.01 建教学系统，V016.01/V016.02 建账号及账号所有权，V019.01–03 建性能索引。account 路线不进入首次安装目录。旧迁移文件保持冻结校验值。没有使用 repair、clean 或 baseline。

数据库名选择 `northstar_english`，因为冻结 G2 JAR 的 DatabaseGuard 明确支持此名称。独立性由专属实例、Compose 项目、容器、Volume 和私有数据目录共同提供。同名数据库不连接其他实例。曾尝试的 `northstar_personal_beta` 测试库被该 guard 拒绝，失败日志保留，后续使用受支持名称。
