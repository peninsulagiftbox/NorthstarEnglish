# G3_DEPLOYMENT_ARCHITECTURE

日期：2026-11-16（Asia/Shanghai）。范围：G3 准备；未获个人目标读取及部署授权。

当前个人服务未部署；以下是待批准架构。已实际演练同构的原生Java/生产Next/独立MySQL链路。

浏览器 → 127.0.0.1:3100 生产Next → 同源/api/v1 → 127.0.0.1:51782 Java21 JAR → 127.0.0.1:3308 MySQL8.4.9；媒体由已鉴权API读取，不映射公共静态目录。数据库用Compose专用命名卷，映射只绑定127.0.0.1，沿用项目锁定镜像digest；个人目标是否复用现有卷须先核验，不能创建同名卷冒充原环境。

采用按需启动，暂不安装LaunchAgent、不修改登录项，不要求全天常驻。Mac重启后由一个受控入口按数据库→API→Web启动；异常先看日志，用户显式重启。该使用方式需用户确认，登录自启及KeepAlive如有需要另行审核；本轮未安装、未测试其效果。

运行配置只在私有env/配置文件；不得source整个.env。DB迁移账号与运行账号分离，运行账号不授DDL；G3隔离演练迁移后实际调用G2 permissions.py收敛运行权限。正式配置与授权命令需根据目标身份生成，不能直接照搬隔离root/合成密码。端口、DB_UUID、数据库名、媒体目录和备份目录全部固定到最终批准清单。

复用冻结JAR与Web产物，不从dirty工作区构建。冻结Web绑定API51782；换端口必须重建Web、更新BUILD_ID和hash、重跑浏览器及重新审批。数据库线路互斥，Flyway validate-on-migrate=true、clean-disabled=true、baseline-on-migrate=false。初始化内容仅隔离演练开启，正式启动默认关闭；未审核内容不自动发布。

拟用数据根：~/Library/Application Support/NorthstarEnglish/personal-beta（未创建），含配置/媒体/录音/日志/运行PID。备份另放用户批准目录，优先不同物理盘；同机另一目录只能隔离卷损坏，不能抵御整盘损坏。私有配置/备份0700目录、0600文件。日志按服务区分，保留14日、单服务100MiB预算为拟定值，轮转未安装验证。禁止记录密码、Cookie、Token和录音正文。

启动/停止只按受控记录的PID与cwd/容器ID+标签+UUID识别，不按端口杀进程；停写后先Web/API再MySQL，停止不删除卷。启动异常不能自动重试非事务DDL。日常入口及异常重启包装脚本需在真实目标获准后绑定身份，再隔离验证；当前G3演练脚本不是个人服务管理工具。
