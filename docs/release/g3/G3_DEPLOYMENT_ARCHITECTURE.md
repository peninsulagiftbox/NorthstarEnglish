# G3 首次个人 Beta 安装架构

2026-11-16。方案待用户批准。原架构报告保存在 `history/20261116-before-fresh/`。

MacBook Air M3、16 GiB 使用按需启动的本地单体。MySQL 运行于 Docker Compose，Java 21 JAR 与生产 Next.js 原生运行。启用时依次启动数据库、API、Web，停止时依次停止 Web、API、数据库。Mac 开机后由用户手动启动，无 LaunchAgent 或登录项。

浏览器访问 `http://127.0.0.1:3100`，同源 `/api/v1` 转发到 `127.0.0.1:51782`，API 连接专属 MySQL 的 `127.0.0.1:3308`。三个服务均只绑定 loopback。3308 是主机本地访问映射，数据库没有公网监听。API51782已写入冻结 Web 产物。端口冲突时停止安装并重新确定方案，禁止终止占用进程。

| 资源 | 待批准的精确身份 |
| --- | --- |
| Compose 项目 | northstar-personal-beta-v1-source |
| MySQL 容器 | northstar-personal-beta-v1-source |
| 数据库 | northstar_english，位于上述专属实例 |
| Docker Volume | northstar-personal-beta-v1-source-data |
| 资源 campaign 标签 | local.northstar.campaign=northstar-personal-beta-v1 |
| MySQL 镜像 | mysql:8.4.9@sha256:c36050afdca850f23cef85703f84c7531a5ae155a11b5ee1c60acb09937c4084 |
| 私有数据根 | ~/Library/Application Support/NorthstarEnglish/personal-beta |
| Compose 与数据库秘密 | 数据根/source/compose.json、source/mysql.env |
| 媒体、用户录音 | 数据根/source/media、source/recordings |
| 运行配置、PID | 数据根/operations.json、processes.json |
| 生产构建与依赖 | 数据根/release、runtime |
| 迁移目录 | 数据根/fresh-route，另存逐文件 manifest |
| 服务日志 | 数据根/logs/api.log、web.log |
| 运维日志 | 数据根/logs/operations/<本次操作ID> |
| 备份 | ~/Library/Application Support/NorthstarEnglish/personal-beta-backups/backup-<ID> |
| 独立恢复 | 数据根/restore-<ID>，另建 Compose 项目和 Volume，随机空闲 loopback MySQL 端口 |

目录0700，秘密及运行状态文件0600。安装复制冻结 JAR、Web .next、Next依赖及配置，源工作树变更不用于重建。保留667项源码与构建身份核验。Java21仅使用项目现有路径，Node22仅对命令指定路径，无全局版本变更。

MySQL 内存上限1200MiB、2 CPU、512MiB InnoDB buffer pool、40连接，Hikari4连接。Java Xms128MiB、Xmx512MiB、MaxMetaspaceSize256MiB。Next 使用生产 start，Node最大旧生代512MiB。Docker 日志10MiB×3，Java与Web日志各10MiB×4滚动。资源实测与空间预算见 `G3_FRESH_RESOURCE_REPORT.md`。

首次安装通过 V000 加 teaching 路线完成全量初始化，再通过单独的一次性命令初始化已人工审核的 Demo。日常启动只校验冻结迁移、内容及数据身份。G2 ContentSeeder 必须有 Flyway Bean，启动保持 Flyway 校验，最新迁移已完整执行。课程审校尚待签署，当前正式安装入口要求单独确认已审核 Demo。四册继续 catalog_only。

运行账户、内容导入账户及迁移账户职责分离。运行账户收敛到 G2 permissions 白名单。root秘密仅供本地 Docker 内管理，不进入浏览器。媒体通过鉴权API读取。PID记录含自身日志路径标识，停止前核对PID、容器ID、卷挂载、campaign标签，数据库启动后核对server_uuid。停止保留卷和数据。
