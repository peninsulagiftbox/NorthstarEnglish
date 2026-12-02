# G1-02 干净源码重建

接收身份：R3-REL。时间：2026-11-15T19:57:39.622425+08:00（Asia/Shanghai）。Handoff：20261115-g1-02。

ZIP SHA-256：`374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19`。
Manifest SHA-256：`8b739c1cb4f8507beaae8a7a5ebbfea8be68b9e3a61c119686badcce83f8f6ed`。
Base/HEAD：`97e49775feba88eaba8d9bd40dd1a000ef8d92f4`。
原接收树：`/Users/wangshiqi/Project/NorthstarEnglish`（main，dirty，原业务及staged/unstaged不变）。
源码重建树：`/private/tmp/northstar-r3-rel-g1-check-20261115`（detached）。安全集成树：`/private/tmp/northstar-r3-rel-g1-integration-20261115`（detached，未提交）。
证据目录：`r3-rel-g1-02-evidence/`。`source-commands.json`、`integrated-commands.json`记录构建命令/退出码；`isolated-runtime/execution-commands.jsonl`记录数据库/浏览器命令、时间、日志SHA和候选绑定。

状态：SOURCE_BASELINE_REBUILD_PASS。

实际执行：
```sh
git worktree add --detach /private/tmp/northstar-r3-rel-g1-check-20261115 97e49775feba88eaba8d9bd40dd1a000ef8d92f4
python3 scripts/verify-r3-perf-g1.py output/handoff/r3-perf-to-r3-rel/20261115-g1-02 --apply /private/tmp/northstar-r3-rel-g1-check-20261115
```
退出0；apply.log记录 SOURCE_BASELINE_APPLY_PASS 434 / SHA_PASS 3067。前置tracked→性能tracked→新增文件顺序按合同执行。重建后434份文件重新hash全部一致；两个补丁reverse --check均退出0，未执行反向修改；无意外删除。

Node22/npm10离线npm ci、typecheck、43项测试、Web生产构建通过；Java21/Maven3.9.9 package和单测通过。首次扩大Java单测因缺少Git忽略的音频失败，未改变固定候选源码；仅从本机既有content补充20份缺失冻结音频（路径与SHA见supplemental-content.json），真实ContentPackage校验和测试复跑通过。来源声明的历史结果不计入本次PASS。

构建产物路径及真实JAR SHA见artifacts.json；这些为本轮独立重建产物，不要求等于交付方旧JAR。源树PASS与接收方合并PASS分别签署。
