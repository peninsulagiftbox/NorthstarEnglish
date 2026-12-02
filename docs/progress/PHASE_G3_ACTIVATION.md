# G3-PROD Stage A/B 准备报告

2026-11-16 Asia/Shanghai。当前AWAITING_CONTENT_REVIEW；独立部署授权NOT_GRANTED。

修改：新增docs/release/g3/activation内12份要求文档、完整课程HTML、两份未签JSON模板、SHA清单及核验记录；更新G3_STATUS.json、旧审批入口警示和个人指南。未修改业务代码/安装器/G2候选，原dirty状态保留。未commit/merge/push。

决定：当前主目录是旧安装器；在已存在g3-s1-security独立工作树发现正式G3-S1，核对23个安装文件及canonical清单SHA相符；审批固定到该位置，不从旧工作区执行。需保留该工作树。

实际验证：667源码逐项SHA、冻结manifest/JAR/Web/路由SHA、71迁移和完整课程清单相符；validate-content.py退出0（结构/音频SHA及解码时长，不代表听感/合法性）。S1 preflight首次退出1：独立工作树没有JDK；显式指定本项目已有Java21后退出0，未改全局版本。Docker只读容器/卷/镜像核查、端口3100/51782/3308空闲、正式根不存在。峰值预算约10.98GiB，可用约16.93GiB；swap约8.47GiB。完整采样见activation，只读快照不代替安装前复测。

本轮只有文档/审核产物，无业务改动，未重复Java/Next构建和G2全量测试。HTML静态结构及本地资源引用核查、JSON解析、证据包CRC和SHA及敏感项检查、git diff --check结果见activation/artifact-validation.json。未做Safari播放听感、实体麦克风、个人学习或备份恢复；没有新增运行截图。

审核入口G3_DEMO01_REVIEW.html提供10段音频、全文中英文、词汇/逐句讲解及所有题干/选项/答案/写作目标，原始v1/v2及teaching附件完整列出。权利仍unknown/null、local_test_only，AI未代签。HTML本机路径播放不需要启动服务；页面临时勾选不构成审批。

下一步：真人审核课程及提供文本/音频凭据，确认签署范围（含v1归档及附加内容）；通过后再请求绑定SHA/资源/有效期的独立安装批准。C/D/E文件全为NOT_EXECUTED，最终PERSONAL_BETA_IN_USE=NOT_YET。保留失败日志；原始环境资源清单只留本机，不入脱敏包。
