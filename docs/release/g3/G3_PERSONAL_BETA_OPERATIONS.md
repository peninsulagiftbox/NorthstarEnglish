# G3 个人Beta操作入口

2026-11-16。正式环境尚未安装，独立授权待用户批准。

统一入口为 `scripts/g3/personal-beta.py`，支持 preflight、install、start、stop、status、logs、backup、restore。对应普通用户的 .command 文件均已准备，最终版在专属v3隔离目录完成端到端演练。

首次安装与日常启动的区别、所有命令和操作顺序见 `G3_FIRST_INSTALL_OPERATIONS.md`。精确数据库、Compose、Volume、目录、端口、构建、迁移、失败保留与恢复流程见 `G3_DEPLOYMENT_APPROVAL_REQUEST.md`。日志轮转和空间/内存预算见 `G3_FRESH_RESOURCE_REPORT.md`。

stop保留卷，start校验自身身份及冻结迁移。backup先停写，restore始终创建独立新资源。按需启动，不安装开机常驻。生产服务与演练服务的root及campaign不同，正式入口当前尚未执行。

未来升级前先备份和克隆验证，选择匹配已安装history的唯一路线。首次安装的V000不能注入已有库，旧升级路线仍在历史方案中保留。
