# R3-PERF G1交付整改

2026-11-15。交付ID：20261115-g1-02；状态 SUBMITTED / AWAITING_ACCEPTANCE。

交付目录：output/handoff/r3-perf-to-r3-rel/20261115-g1-02。
ZIP：output/handoff/r3-perf-to-r3-rel/northstar-r3-perf-to-rel-handoff-20261115-g1-02.zip。
SHA-256：374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19。

补齐五份正式交付文件、434项源码/构建输入manifest、分离的性能与继承前置tracked二进制补丁、新增文件、root lockfile、权限记录、三方版本、候选索引、历史原始证据与失败记录。业务源码未修改；新增scripts/package-r3-perf-g1.py及scripts/verify-r3-perf-g1.py。旧拒收包保留。

来源及接收HEAD、共同祖先均为97e49775feba88eaba8d9bd40dd1a000ef8d92f4；两工作树内容不相同。当前重算10项重叠tracked源码差异，阶段报告另列；历史11项没有冻结完整路径清单，不能伪称已经精确恢复。扩大核查至42项同名源码差异；提供Base（如存在）、Performance、Receiver，未完成三方合并。账号/教学/迁移前置不宣称为性能修复，正式迁移依赖R3-DB。

独立工作树/private/tmp/northstar-r3-perf-g1-20261115-02：补丁应用及434项文件哈希通过；npm ci离线通过；typecheck通过；43项Web测试通过；Web生产构建通过；Java21 Maven离线package通过；LocalAccessFilterTest 2项通过。初次JAVA_HOME缺Contents/Home已纠正；Mockito自附加受阻后使用显式javaagent通过，日志保留。ZIP路径安全及3067项SHA通过。详情见包内validation/RESULT.json、日志、BUILD.md。

结果为SOURCE_BASELINE_REBUILD_PASS，尚非RECEIVER_BASELINE_INTAKE_PASS。未访问个人数据库、未执行迁移、未做SQL优化、未提交/合并/推送/部署。无本轮浏览器截图：本轮交付工具与源码构建不涉及UI改动；统一候选E2E由R3-QA/R3-REL补验。

接收审核目录与交付路径共享文件系统，本进程可读取；没有另一会话读取成功或签署证据。接收命令见包内RECEIVER_COMMANDS.md。R3-REL须独立核验并签署；G2正式迁移及历史矩阵、QA统一回归，G3正式产物/容量/恢复仍待完成。不得单方宣布R3_PERF_INTAKE_PASS。
