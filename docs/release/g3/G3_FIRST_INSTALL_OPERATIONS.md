# 首次安装与日常入口

2026-11-16。精确资源和授权边界以 `G3_DEPLOYMENT_APPROVAL_REQUEST.md` 为准。安装授权待用户单独批准。

| 使用场景 | 入口 | 结果 |
| --- | --- | --- |
| 安装前只读检查 | python3 scripts/g3/personal-beta.py preflight | 显示资源与端口 |
| 第一次安装 | Install.command | 创建新专属资源，初始化一次，保持停止 |
| 日常启动 | Start.command | 校验身份/构建/迁移后依次启动DB/API/Web |
| 安全停止 | Stop.command | 先停止写入服务再停DB，保留卷 |
| 状态 | Status.command | 检查自有PID和数据库状态 |
| 日志 | Logs.command | 显示日志位置与末25行 |
| 备份 | Backup.command | 停写备份，输出目录，保持停止 |
| 独立恢复 | Restore.command | 输入备份目录，新建独立资源并校验，保持停止 |

命令入口均在 `/Users/wangshiqi/Project/NorthstarEnglish/scripts/g3/`。双击入口仅用于安装完成后的日常使用。首次Install需先取得具体安装授权及内容审核签署。日常Start不重复初始化。脚本未注册登录项，Mac重启后按需启动。

固定学习地址为 `http://127.0.0.1:3100`。第一次注册本人账号，后续登录同一账号。保存后等到服务器确认，再退出或停止。未同步草稿应在原浏览器/origin保留，连通后重试。停止及Mac重启保留Docker Volume和录音目录。

本轮脚本仅在 `.local/g3/operations-rehearsal-20261116-v3` 等专属隔离目录运行。普通用户无需运行演练脚本。若需要在正式安装前做真人Safari/麦克风检查，可使用指定隔离目录启动，测试账号和录音不会写入未来正式库。

```sh
python3 scripts/g3/personal-beta.py start --root /Users/wangshiqi/Project/NorthstarEnglish/.local/g3/operations-rehearsal-20261116-v3
python3 scripts/g3/personal-beta.py stop --root /Users/wangshiqi/Project/NorthstarEnglish/.local/g3/operations-rehearsal-20261116-v3
```

遇到故障先用Status和Logs记录时间、错误与页面，再按审批单失败停止流程处理。端口被占用时保留占用进程，当前启动失败会停止已启动的自有服务。PID身份不符时停止脚本并保留现场。日志有轮转上限，备份归档需自行妥善保管。

恢复默认不会切换学习入口。备份SHA256、数据摘要或媒体校验不通过时保留新恢复卷及日志。通过后使用恢复输出的operationsRoot显式启动副本读取。原卷和备份始终保留，副本冒烟完成后由用户确定后续使用目标。
