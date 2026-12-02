# 最终部署审批清单（未签署，暂不可执行）
status: NOT_GRANTED；先完成内容审核，再发起独立批准。本文件不代表批准。
安装器位置 `/Users/wangshiqi/.codex/worktrees/g3-s1-security/NorthstarEnglish`，版本 G3-S1-20261116.1。
安装器清单 canonical SHA256 `d9918827d7d9691ff59f423eb347d83962331a3329b75a393a4b873eab3a4702`。
personal-beta.py SHA256 `b458de979da77e14d48960f3c423faa7fc9f9ca88d0d5ac4d415bd0d7657a6d8`。
G2 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`。
JAR SHA256 `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。
71迁移=新V000+冻结teaching 70条；逐文件见migration-sha256.json；canonical SHA `fa389376c8a854a85d59708872e994a6dbcfd9395d6c9db656e8e474ce92a011`；原manifest文件SHA `40a6bcc59aac0f58db25459c1cdecb716b8c15a38d911a58eb186a267adc37d9`。这两个哈希算法不同，审批字段使用canonical值。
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


安全合同：四角色独立密码、app运行最小权限、migrator/importer仅受控操作，秘密留本机私有配置。只创建上述专属新实例，不操作其他项目。
配置、release、runtime、fresh-route、logs、processes.json及7个.command入口均仅获批后按安全版本运行；无登录项、无公网部署。当前未创建正式目录/文件/服务。
失败即停后续，保留卷/日志；不得repair/clean/覆盖/自动清卷。个人数据产生后另授备份和独立恢复授权，不能将安装批准扩展为个人数据备份许可。备份包含私密数据和凭据，不进证据包；恢复新容器/卷/目录，原库不覆盖；删除副本需另批。
UNSIGNED JSON准确绑定所有资源，approval_id待确定、approved_by/approval_time/expires_at均空；不预填真人确认。真人内容审核完成后，用户主动确认 `APPROVE <approval_id> d9918827d7d9691ff59f423eb347d83962331a3329b75a393a4b873eab3a4702` 及批准人/时间/有效期，才可创建独立有效批准记录。
当前不请求跳过课程审核的安装批准。允许的未来命令形态（NOT_EXECUTED）：
```sh
PYTHONDONTWRITEBYTECODE=1 python3 '/Users/wangshiqi/.codex/worktrees/g3-s1-security/NorthstarEnglish/scripts/g3/personal-beta.py' install \
  --candidate '/Users/wangshiqi/.codex/worktrees/northstar-r3-rel-g2/NorthstarEnglish' \
  --java '/Users/wangshiqi/Project/NorthstarEnglish/.local/jdk21/jdk-21.0.12.1+1/Contents/Home/bin/java' \
  --approval-record '<真人独立批准记录绝对路径>' \
  --content-signoff '<真人独立内容签署记录绝对路径>'
```
CLI开关不构成批准。日常入口也只能使用S1同一工作树/版本；该工作树不得删除，后续如迁移安装器位置需重新核对身份及批准清单。
