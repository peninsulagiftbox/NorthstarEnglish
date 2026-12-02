# R3-REL 接收方独立核验

日期：2026-11-15（Asia/Shanghai）。接收 runId：`r3-rel-intake-20261115-01`。
状态：**R3_PERF_INTAKE_REJECTED**。本文件取代前轮写在来源 worktree 的同名临时报告。

来源：`/Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish`。
接收审核目录：`/Users/wangshiqi/Project/NorthstarEnglish`；尚未创建集成候选，也未应用补丁。
输入 HEAD：`97e49775feba88eaba8d9bd40dd1a000ef8d92f4`，来源接收前有 162 项 dirty/untracked 状态；前轮增加临时报告后不能继续将 162 当当前冻结清单。

## 独立哈希结果

- 包：`output/review/northstar-r3-perf-sanitized-evidence.zip`（位于来源 worktree）。
- SHA-256：`dfef40933276a728c85a2265c77088b818db362c702ed2d38abb7c98c5205e24`，与外部 sidecar 一致。
- 包内 2,780 个清单条目通过；425 个源码条目与来源当前文件一致；无重复、遗漏清单条目或哈希不符。
- 来源现存 JAR 的 SHA 与包内 identity 一致：`6be8cf847ee5436f2d77defa731eb3f060f8e0b0a0b4ecd93e81ae44f8b0d261`。ZIP 内没有 JAR 原件。
- 根目录 workspace lockfile 存在，SHA `4dfa10dba9a8e7c505c33d3b9126d7cf7fa57208cb5e266721220df5d4de235a`；ZIP 未包含它。**apps/web 无独立 lockfile 本身不是缺陷，前轮相关判断已纠正。**
- 包内有 SOURCE_SHA256.json，不应再称完全没有源码清单；但它不等于用户要求的变更 manifest、目标基线及补丁交接合同。

机器结果：`r3-rel-evidence/intake-verification.json`。复跑：

```sh
python3 scripts/verify-r3-rel-intake.py /Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish/output/review/northstar-r3-perf-sanitized-evidence.zip --source /Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish --output docs/qa/phase10f/r3-rel-evidence/intake-verification.json
```

## 拒收原因与责任

R3-PERF：五份指定文件全部缺失：R3_PERF_TO_R3_REL_HANDOFF_CONTRACT.md、R3_PERF_CHANGE_MANIFEST.json、R3_PERF_INTEGRATION_DEPENDENCIES.md、R3_PERF_TEST_BASELINE.md、R3_PERF_HANDOFF_STATUS.md。缺少正式接收补丁和基线/变更范围声明；包中缺 root lockfile。不能由接收方代签交付方声明。

R3-DB：三条索引仍仅为实验 DDL，未交付正式新增迁移及历史矩阵闭环。

实际应用补丁：无。实际修改：接收方核验脚本、证据 JSON 和 R3-REL 状态文档。未覆盖来源或主仓库业务源码。

重叠文件：主仓库与来源有 11 项差异（含阶段文档）。ReportController 参数顺序、LocalAccessFilter 的 503/账号头处理、录音旧路径、导出教学表、账户切换与脚本权限均须在正式集成逐项保留。仅观察差异不等于已解决冲突。

前轮实跑：来源 API Java21 compile 成功；Web typecheck 成功；Web 测试 43/43。它们绑定来源 worktree，不能作为未创建的最终候选验证。旧容量数字和旧业务 PASS 仅为交付方历史证据。
