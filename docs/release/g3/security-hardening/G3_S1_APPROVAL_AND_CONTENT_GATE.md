# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

正式install在创建目标目录/数据库/卷/服务前先验证独立审批JSON与独立内容签署JSON。CLI批准开关仅兼容解析，不能替代记录；Install.command要求操作者提供两份文件，不再默认传批准参数。默认不允许无课程正式安装；如需此方案必须另行审核和实现，不自行扩大范围。

安装记录绑定approval_id、approved_by、approval_time/expires_at、APPROVED状态、明确scope/actions、候选/JAR/Web/迁移/脚本哈希，以及项目、容器、卷、库、三个端口、数据根与媒体/录音目录。human_confirmation须由用户在独立确认步骤提供，格式APPROVE <approval_id> <installer_manifest_sha>。过期、撤销、空白、缺失和不匹配均拒绝。

内容记录绑定完整content逐文件SHA（覆盖v1/v2与音频），要求真人/时间、文本/题目/音文匹配、10段听审、文本和音频权利确认、权利凭据/范围及允许个人Beta使用。保留内容源releaseReady=false，不代改真人状态。

隔离正向只使用明确标注SYNTHETIC-NOT-A-HUMAN的夹具，强制仅能用于ROOT/.local/g3-s1子目录及northstar-g3-install-s1-*项目。正式入口拒绝synthetic_fixture=true。这是一套防误执行、可审计的人为确认协议，不宣称防御可任意改代码/记录的本机完全控制者；JSON没有外部密码学签名或可信签署人身份系统。

真人记录继续PENDING，正式部署NOT_GRANTED。模板为UNSIGNED/PENDING，空签字和默认开关都不是授权。审批门禁和课程门禁不能互相替代。

