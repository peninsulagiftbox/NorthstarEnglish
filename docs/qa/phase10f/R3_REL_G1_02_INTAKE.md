# G1-02 独立接收核验

接收身份：R3-REL。时间：2026-11-15T19:57:39.622425+08:00（Asia/Shanghai）。Handoff：20261115-g1-02。

ZIP SHA-256：`374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19`。
Manifest SHA-256：`8b739c1cb4f8507beaae8a7a5ebbfea8be68b9e3a61c119686badcce83f8f6ed`。
Base/HEAD：`97e49775feba88eaba8d9bd40dd1a000ef8d92f4`。
原接收树：`/Users/wangshiqi/Project/NorthstarEnglish`（main，dirty，原业务及staged/unstaged不变）。
源码重建树：`/private/tmp/northstar-r3-rel-g1-check-20261115`（detached）。安全集成树：`/private/tmp/northstar-r3-rel-g1-integration-20261115`（detached，未提交）。
证据目录：`r3-rel-g1-02-evidence/`。`source-commands.json`、`integrated-commands.json`记录构建命令/退出码；`isolated-runtime/execution-commands.jsonl`记录数据库/浏览器命令、时间、日志SHA和候选绑定。

状态：HANDOFF_INTEGRITY_PASS。

实际 shasum 输出见 fixed-sha256.txt。先审阅仓库与包内verify.py，再独立执行ZIP与目录核验（各退出0）；包内3068成员，3067/3067内层文件SHA，434/434源码SHA，109/109新增文件，五份正式合同及根package-lock存在。核查ZIP绝对/穿越/反斜杠/冒号/符号链接/规范化重复路径；Manifest路径和权限白名单通过。无删除/重命名，新增文件模式按manifest保留。脚本仅向显式指定、HEAD匹配且干净的工作树写补丁/新增文件；不执行包内其他脚本或连接数据库。

先保存原树staged/unstaged/untracked与逐文件SHA。原树没有apply、reset、clean或覆盖；首次worktree命令被文件系统沙箱拒绝，按已授权范围取得工具自动审核后成功创建，未绕过Git对象身份。固定Base存在。后续验证代码见保存的r3-rel-*.py，所有失败日志保留。
