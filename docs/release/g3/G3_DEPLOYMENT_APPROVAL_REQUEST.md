> 2026-11-16 G3-PROD更新：以下旧审批正文/命令仅留作历史，不可执行。主工作区安装器为G3-S1之前版本。当前准确清单为 [最终部署审批清单](activation/G3_FINAL_DEPLOYMENT_APPROVAL.md)，仅使用其中指定的g3-s1-security工作树及独立JSON审批/内容签署参数。当前 AWAITING_CONTENT_REVIEW，部署 NOT_GRANTED。旧CLI开关不能代替授权。个人备份/恢复需另行明确授权。

# G3 首次安装审批单

2026-11-16，Asia/Shanghai。`FRESH_PERSONAL_INSTALL_CONFIRMED`。

`G3_FRESH_INSTALL_READY_FOR_APPROVAL` 表示技术准备材料可供审核。`DEPLOYMENT_AUTHORIZATION=NOT_GRANTED`，`PERSONAL_BETA_IN_USE=NOT_YET`。本单生成不会执行安装。首次课程的真人文本/音频审校与使用权确认仍为 pending_review。正式安装前需签署内容表，首次正式学习前需完成真实设备表。

用户已确认新建个人学习库，无旧个人库、旧录音或学习记录需要继承。本单取消旧库身份、旧库只读授权及旧历史协调前置条件。初版审批单与历史迁移方案完整保存在 `history/20261116-before-fresh/`。

## 审批覆盖的具体操作

| 项目 | 精确清单 |
| --- | --- |
| 新 Compose 项目和容器 | northstar-personal-beta-v1-source |
| 新数据库 | 专属 MySQL 实例中的 northstar_english |
| 新 Volume | northstar-personal-beta-v1-source-data |
| 镜像 | mysql:8.4.9@sha256:c36050afdca850f23cef85703f84c7531a5ae155a11b5ee1c60acb09937c4084 |
| 标签 | local.northstar.campaign=northstar-personal-beta-v1 |
| 写入数据根 | /Users/wangshiqi/Library/Application Support/NorthstarEnglish/personal-beta |
| 媒体和录音 | 数据根/source/media、source/recordings |
| 配置和秘密 | 数据根/operations.json、source/mysql.env、source/compose.json |
| 构建、迁移、日志和PID | 数据根/release、runtime、fresh-route、logs、processes.json |
| 备份目录 | /Users/wangshiqi/Library/Application Support/NorthstarEnglish/personal-beta-backups/backup-<操作ID> |
| 恢复目录/资源 | 数据根/restore-<操作ID>，新项目/容器 northstar-personal-beta-v1-restore-<操作ID>，新卷同名加-data |
| 端口 | Web 127.0.0.1:3100，API 127.0.0.1:51782，MySQL 127.0.0.1:3308 |
| 启动服务 | MySQL 8.4.9、原生 Java21 最终JAR、生产 Next.js16.4.2 |
| 空库迁移 | 新 V000 + 冻结 G2 teaching 70条，V001起执行至V019.03，共71条 |
| 课程初始化 | 签署人工审校与使用权后，显式初始化原创Demo01 v1/v2，活动v2，保留来源字段。四册catalog_only |
| JAR SHA256 | cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88 |
| Web BUILD_ID | aBTmXloOWxhDVxC7oGAjD，冻结API代理51782 |
| G2 candidate manifest SHA256 | ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9 |
| Fresh迁移 manifest SHA256 | 40a6bcc59aac0f58db25459c1cdecb716b8c15a38d911a58eb186a267adc37d9 |

构建输入来自 `/Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish`，安装时校验667项冻结输入、JAR与Web身份并复制运行产物。当前dirty工作区业务改动不参与构建。脚本位于本项目 `scripts/g3/`，脚本及V000身份另列 `fresh-release-files.json`。

MySQL数据库名称采用G2支持的 `northstar_english`。安装只连接新容器映射地址及其新server_uuid，容器ID、标签与专属卷全部登记。对其他项目的已有实例、容器、卷或端口占用者不执行启停、迁移或清理。

## 安装前检查

1. 用户单独明确批准本单具体资源清单和安装行为，记录批准日期。签署 `G3_CONTENT_REVIEW.md` 的人工文本、逐段听审及权利表。未知权利继续 pending_review，安装停在执行前。
2. 运行 preflight，重新核对 Docker、Node22、Java21、磁盘、内存及3100/51782/3308。确认正式数据根和专属卷不存在。脚本拒绝覆盖已有安装目录或已有卷。
3. 确认可用磁盘至少15GiB，并结合源卷、媒体、备份和独立恢复预算。当前短时实测见资源报告，安装时以新采样为准。
4. 核对冻结候选和首次迁移SHA256。API51782冲突时重新评审端口和Web构建，安装不能仅换API_PORT。
5. 首次不停止任何既有个人或其他项目服务。全部原有容器继续保持自身状态。

```sh
cd /Users/wangshiqi/Project/NorthstarEnglish
python3 scripts/g3/personal-beta.py preflight
```

## 批准后一次安装

以下命令当前尚未执行，只有独立安装授权及内容签署后才执行。

```sh
cd /Users/wangshiqi/Project/NorthstarEnglish
python3 scripts/g3/personal-beta.py install \
  --execute-approved-install --initialize-reviewed-demo \
  --candidate /Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish
python3 scripts/g3/personal-beta.py start
python3 scripts/g3/personal-beta.py status
```

也可在上述条件满足后双击 `scripts/g3/Install.command`，日常双击 `Start.command`。安装生成新秘密、专属Compose和空库，执行71条迁移、一次性初始化已审Demo、收敛运行权限，最后保持停止状态。start启动完整服务。重新使用时只运行start，不能再运行install或initialize-content。

## 安装后冒烟与首次学习门禁

1. 从固定入口注册本人账号，打开Demo01并播放10句，确认课程hash与签署记录一致。
2. 听写/Quiz提交，作文草稿与正式版本，真实录音与人工自评、复习来源、五层报告逐项检查。浏览、播放和跳过不计练习完成。
3. 刷新、退出重登、A/B账号切换，确认作文和媒体隔离。保存完成后安全停止，再启动验证进度和录音仍可读取。
4. 按 `G3_REAL_MAC_BROWSER_AUDIO_TEST.md` 完成 Safari、麦克风拒绝/授予、本人声音回放和保存重读。真实设备状态由操作者填写。
5. 执行备份，并先恢复到独立新资源完成哈希/逐表数据摘要/FK与应用读取，原卷保留。合成演练结果不能替代这次个人备份验证。

## 日常备份与独立恢复

```sh
python3 scripts/g3/personal-beta.py backup
python3 scripts/g3/personal-beta.py restore --backup-folder '<上一步输出的完整备份目录>'
```

备份先停止Web/API写入，再启动自有DB生成事务一致SQL、触发器、媒体/录音、history、逐表数据摘要、配置归档和SHA256清单。完成后服务保持停止。备份目录0700，文件0600，私有配置归档含数据库凭据，不进入脱敏证据包。

恢复始终新建卷、容器、UUID和目录。校验备份SHA256，在空库恢复表/数据后逐条重建FK，再恢复触发器，核对逐表摘要、history、所有媒体哈希和FK零孤儿。恢复完成保持停止，并输出 `operationsRoot`。原服务停止后可指定该目录启动恢复副本进行读取验证。

```sh
python3 scripts/g3/personal-beta.py stop
python3 scripts/g3/personal-beta.py start --root '<恢复结果 operationsRoot>'
python3 scripts/g3/personal-beta.py status --root '<恢复结果 operationsRoot>'
python3 scripts/g3/personal-beta.py stop --root '<恢复结果 operationsRoot>'
```

## 失败停止与资源保留

迁移失败、身份/hash不符、端口冲突、空间不足、健康失败或账号隔离失败立即停止。安装失败保留日志、已创建卷和目录，不反复执行失败DDL。使用 `stop` 停止登记的自有服务。若失败发生在operations.json生成前，按日志核对精确campaign标签和容器ID，再只对本单自有Compose执行stop。

首次失败且确认尚无个人写入时，可在获得该次清理授权后移除本单精确Compose容器及新卷。先用 `docker inspect northstar-personal-beta-v1-source` 核对标签、卷名与创建时间，再执行受限清单。

```sh
docker compose -p northstar-personal-beta-v1-source \
  -f '/Users/wangshiqi/Library/Application Support/NorthstarEnglish/personal-beta/source/compose.json' down
docker volume rm northstar-personal-beta-v1-source-data
```

以上清理命令本轮未执行。目录保留用于诊断，不提供自动递归删除。出现任何个人学习写入后，先停写和完整备份，保留当前卷、录音、作文版本和eventId。恢复到独立目标核对，不通过重新安装或旧备份覆盖当前记录。

## 审核记录

- 安装清单批准人 ______，批准时间 ______，批准范围 ______。
- 内容/音频权利签署记录 ______。
- 真实设备结果 ______，首次学习前需完成的条目 ______。
- 正式执行记录、数据库UUID和备份验证将由获批后的安装阶段填写。

截至本单生成，正式数据库、正式Volume、正式目录和个人服务均未创建，个人Beta尚未启用。
