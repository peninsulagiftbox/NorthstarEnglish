# G3 首次安装发布候选

2026-11-16。`G3_FRESH_INSTALL_READY_FOR_APPROVAL`。`G3_FRESH_INSTALL_RC=READY_FOR_APPROVAL`。

用户已确认首次个人安装。技术准备具备可供审批的精确清单，详情见 `G3_DEPLOYMENT_APPROVAL_REQUEST.md`。内容/音频权利和真人审校PENDING，Safari/实体麦克风PENDING，正式安装授权NOT_GRANTED，个人Beta使用NOT_YET。

冻结G2 JAR SHA256为 cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88，Web BUILD_ID为aBTmXloOWxhDVxC7oGAjD，候选manifest为ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9。667项输入与构建身份重算匹配。新增V000和G3运维文件单独列SHA256。

本轮验证空库71条迁移、账号与教学完整Schema、三条V019索引、147个FK、93个UNIQUE约束、80个主键、103个CHECK及65个触发器的元数据。唯一邮箱、未知账号FK和冻结题集更新有精确错误诊断及数据未变检查。原始Schema与恢复副本的约束/触发器定义一致。

生产JAR合成HTTP、Quiz/作文/录音/复习/教学测验/五层报告、A/B账号及媒体隔离、事件幂等、DB/API重启、重复迁移、独立恢复均有实际证据。最终用户入口完成一次安装、启停、状态、日志、停写备份、新卷恢复及恢复副本重新登录读取作文。Chrome课程音频进入播放状态、刷新和网络恢复通过。

没有重新编译冻结G2业务产物。G2编译、单元测试、43项前端测试及100k容量仍引用G2历史报告。本轮Java新增迁移runner由Java21实际编译执行，Python和shell入口通过语法检查，真实MySQL、最终JAR/Web及Chrome做针对性运行验证。

正式安装前需单独明确批准审批单，完成课程真人审校及使用权签署，并重新核对端口/资源。第一次正式学习前完成Safari与真实麦克风检查。最终产品验收与PERSONAL_BETA_IN_USE继续待正式执行及真人签署。

初版G3报告及旧环境迁移方案保存在 `history/20261116-before-fresh/`，供历史审计和未来升级参考。
