> 本地测试服已按用户授权启动：[打开测试服](http://127.0.0.1:3100)。可注册专用试用账号。日常双击项目 `scripts/local-test/Start.command`、`Stop.command`、`Status.command`；这是既有隔离测试实例，含合成测试数据，停止保留数据。正式个人安装及课程审核状态见下文，测试记录不会自动迁入正式库。

# Northstar English 个人Beta使用说明

当前：AWAITING_CONTENT_REVIEW，尚未正式安装。第一步只需打开 [Demo01课程审核页面](../release/g3/activation/G3_DEMO01_REVIEW.html)，逐段听10个音频并检查全文、词汇语法、题目答案，再提供文本/声音权利凭据与允许范围。页面勾选不自动保存，也不是签署。来源或权利不明继续待核实；v1归档及完整附加内容在同页附件中。

审核完成后，按 [真人签署表](../release/g3/activation/G3_CONTENT_HUMAN_SIGNOFF.md) 独立确认；随后再批准 [具体安装清单](../release/g3/activation/G3_FINAL_DEPLOYMENT_APPROVAL.md)。两项批准独立，AI不代签。当前不要运行主项目scripts/g3中的旧Install/Start等入口。

正式操作只使用 `/Users/wangshiqi/.codex/worktrees/g3-s1-security/NorthstarEnglish/scripts/g3/` 安全版本（G3-S1-20261116.1）。日常使用Start.command启动、Stop.command停止、Status.command查看状态、Logs.command看日志；只安装一次，不用install恢复日常运行。该工作树需保留。安装及操作前重新核对SHA。

获批安装后，实际入口预计 http://127.0.0.1:3100；由本人在Safari完成注册/登录、播放、Quiz、退出重登及真实麦克风拒绝/授予、录音回放和保存重读。具体步骤在activation/G3_REAL_SAFARI_MICROPHONE.md。

首次学习应完成全文/听音、词汇语法、听写或阅读、Quiz、原创写作和真实口语，查看复习及报告，刷新/重登后继续。讲解是本地预置，口语是录音回放/人工自评；未到期测验不产生虚构成绩。等待保存成功，断网保留草稿和原浏览器数据，恢复后重试。

个人数据备份及新卷独立恢复另行明确授权。Backup会停写并保持服务停止；Restore不覆盖原库。私有配置/数据库/录音仅本机保存，不进证据包、不上传。停止服务不删除Volume。恢复副本清理另批。

故障时记录时间与提示，保留草稿及日志；身份/hash/迁移/健康失败立即停止后续操作，不自动clean/repair/删卷。真实使用与备份恢复及用户确认前，不签PERSONAL_BETA_IN_USE。
