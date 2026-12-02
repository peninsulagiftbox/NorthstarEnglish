# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

AST审计scripts/g3全部Python文件：0个Assert。使用require与SecurityGuardError显式异常，不依赖__debug__。候选源码manifest/JAR/Web/routes、迁移SHA、目标路径/目录、Docker容器/卷/标签/镜像、UUID、空间、备份SHA、数据摘要、媒体、history、FK、健康状态与PID检查均在普通和优化模式保留。

对G3实际继承的G2方法逐一核查：snapshot/history/env_for/docker/publish没有assert；cmd由FreshRun覆盖；compare/integrity/restore/service已在G3中保留同实现并换为显式检查。G2 helper原文件不改写；旧rehearse/browser-smoke直接入口已封停，避免回到历史共享密码初始化。

测试运行normal、-O、-OO、PYTHONOPTIMIZE=1和2。每个拒绝子进程退出23，记录实际异常、前后资源状态、命令与exitCode。磁盘不足通过free=0确定性故障注入，不填满真实磁盘；其余资源身份探针读取实际隔离Docker对象。恢复摘要负向直接调用恢复流程同一验收函数，正向恢复为真实新卷，不声称额外损坏数据库演练。

