# G3 正式安装预检

2026-12-01，Asia/Shanghai。用户同意推进正式部署，并授权推送方案 B 分支。GitHub 源码分支与本机正式安装分别核对。

## 变更与验证

- 补充 `docs/user/PERSONAL_BETA.md` 的本机音频准备步骤。干净检出包含课程清单，两版音频需要从本机课程包对应目录补齐。
- 对候选源码 `4c34560` 执行 Git 构建身份校验。将本机候选音频逐文件对照 SHA 后放入独立候选目录，31 个内容文件与审校清单一致。两个版本分别执行 `scripts/validate-content.py`，10 段音频及内容结构校验均通过。
- 执行 `scripts/g3/personal-beta.py preflight --candidate <已构建候选> --java <Java 21> --node <Node 22>`。预检在磁盘预算处停止。复测可用约 10.19 GiB，所需约 10.97 GiB。正式实例尚未安装，本阶段无新增界面截图。

## 清理磁盘后复检

同一候选使用 Java 21 和 Node 22.23.2 重跑上述预检，退出码为 0。峰值预算检查时可用约 11.84 GiB，需要 10.97 GiB，余量约 0.87 GiB。端口 3100、51782、3308 均空闲，候选身份、运行时、Docker 镜像、正式容器名和卷名检查通过，正式安装目录尚不存在。

## 正式安装执行结果

USER 已确认 Demo 01 人工审校和本机安装，审批号为 `northstar-local-beta-20261201`。正式安装器通过了签署、候选绑定和资源检查，并写入正式目录。Docker Compose 创建默认网络时报告 `all predefined address pools have been fully subnetted`，安装退出码为 1。

中断后核对到正式数据卷已存在，正式 MySQL 容器、operations.json 和 install-acceptance.json 均未生成。数据库迁移和 Demo 01 初始化尚未执行。安装日志保存在正式目录的 `logs/operations/install/0002-compose-up.log`。当前安装器要求全新的目录和卷，恢复需同时解决 Docker 网络分配和部分安装状态。现有卷及安装现场已保留。

## 网络修复与续装验收

正式安装和独立恢复现在自动从 10.231.0.0/16 中选择可用的 /28，排除 Docker 网络和主机的具体私网路由。显式续装仅接受上述网络耗尽中断，验证候选、项目和空卷后归档旧目录并重新安装。

正式目标执行 preflight --resume-interrupted 通过，3100、51782、3308 空闲，原卷标签正确、未挂载且内容为空。独立演练 northstar-g3-install-s1-resume-1796130364084706000 实际复现 Docker 默认地址池耗尽，使用同一个演练卷完成续装，71 项迁移和合成课程初始化通过，演练实例停机。Python 编译及 git diff --check 通过。正式实例等待新安装器哈希的独立批准，未执行续装。

## 正式续装与启动

USER 批准 northstar-local-beta-resume-20261201 后，使用绑定的安装器和已签署的 Demo 01 审校记录完成正式续装。正式验收文件记录 PASS、初始表数 0、成功迁移 71 项、synthetic=false。安装结果为 REVIEWED_DEMO_INITIALIZED。启动后 Web、API 和 MySQL 均在运行。本机 3100 首页返回 HTTP 200，经 Web 代理和直连 51782 的健康接口均返回 HTTP 200 和迁移版本 019.03。Safari 播放与实体麦克风仍待人工验收。
