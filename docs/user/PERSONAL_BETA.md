# Northstar English 个人 Beta

个人 Beta 使用独立的 MySQL 8.4.9 与仅监听本机的 Web/API。以下流程适用于空库候选。旧版学习库升级属于独立工作。

## 从 Git 构建

准备 Java 21、Node 22、npm 10、Maven 3.9 和 Docker Compose。从候选提交创建干净检出。

```sh
python3 scripts/g3/candidate.py --java /path/to/jdk21/bin/java --node /path/to/node22/bin/node
```

这条命令使用锁文件安装依赖，构建 Java 和 Next.js，并将 Git 提交、源码清单、JAR、Web 构建和代理路由的身份写入 `.local/g3-candidate.json`。兼容的本机依赖缓存可用时，可以加 `--offline`。默认 Web 端口为 3100，API 为 51782。首次安装的数据库迁移使用 `V000` 和仓库的教学版迁移，近期验收版本为 `019.03`。

## 验收与正式安装

首次安装还需要本机的 Demo 01 音频。两版音频随本机课程包保存，Git 提供对应的内容清单。将课程包中的 `demo-01/v1/audio/` 和 `demo-01/v2/audio/` 分别放入检出的 `content/demo-01/` 对应版本目录，运行 `python3 scripts/validate-content.py content/demo-01/v1` 和 `python3 scripts/validate-content.py content/demo-01/v2`，确认两版音频完整且哈希相符。

在 macOS 上可用刚构建的候选创建独立合成实例，验证两账号导出、启停、备份和恢复。测试卷及证据保留在本机。

```sh
python3 scripts/g3/operations-rehearsal.py --install \
  --root .local/g3-s1/my-new-rehearsal --java /path/to/jdk21/bin/java --node /path/to/node22/bin/node
```

合成审校和审批记录仅用于演练。正式安装需要真人审核 Demo 01 文本、题目、十段音频和使用权，并独立确认绑定候选和目标资源的审批记录。先用 `personal-beta.py preflight --candidate . --java ... --node ...` 检查本机资源，再按确认范围运行 `scripts/g3/Install.command --java ... --node ...`。常规安装要求目标目录和卷均为空缺。首次个人使用的 Safari 播放与实体麦克风需要实际验收。

### 默认网络地址池耗尽后的续装

若首次安装在创建 Docker 网络时报告 `all predefined address pools have been fully subnetted`，用同一候选执行 `personal-beta.py preflight --resume-interrupted --candidate ... --java ... --node ...`。预检核对中断日志、候选构建、容器状态和卷标签，并以只读方式检查卷内没有文件。获得绑定当前安装器哈希的批准后，在安装命令中加入 `--resume-interrupted`。安装器将原目录完整保存在同级带 `-interrupted-` 时间后缀的目录中，从已核验候选重新复制发布文件，并复用已核验的空卷。归档包含本机凭据，应保留其私有权限。

## 学习 JSON 与备份恢复

- **学习 JSON**：设置页导出当前账户的服务端练习、进度和作文，可在同版本、同账户做格式检查。用它查阅或归档学习记录。
- **完整备份**：运行 `scripts/g3/Backup.command`。它停止写入并保存所有本机账户、MySQL 数据、课程与已保存录音。备份包含私人数据与配置，请妥善保管。备份结束后可用 `Start.command` 重新启动。
- **独立恢复**：运行 `scripts/g3/Restore.command` 并选择完整备份目录。校验结果会打印恢复实例的 `operationsRoot`。先用 `Stop.command` 释放原实例的 Web/API 端口，随后用 `python3 scripts/g3/personal-beta.py start --root <operationsRoot>` 启动副本，重新登录并核对进度、作文和录音。通过同一入口的 `stop --root <operationsRoot>` 停止副本。
- **浏览器未同步内容**：当前账号的本地草稿、录音缓冲和待发送操作保存在该账号的浏览器数据库。升级前的无归属数据可用本机首个账号在设置页下载归档，核对后手动复制自己的草稿。下载会保留原始记录。

旧阶段的 `scripts/backup.sh` / `scripts/restore.sh` 保留供历史工作流使用。
