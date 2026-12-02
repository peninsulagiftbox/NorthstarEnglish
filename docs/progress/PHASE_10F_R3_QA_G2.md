# Phase10F R3-QA G2

2026-11-15（Asia/Shanghai）。状态 QA_HANDOFF_READY，仅接收候选；最终统一候选 NOT_FROZEN / NOT_SIGNED。

新增 scripts/r3-qa-g2/、docs/qa/phase10f/R3_QA_G2_HANDOFF.md 和 r3-qa-g2-20261115/ 本轮证据。未修改业务源码、正式迁移或个人数据库。接收独立树HEAD 97e49775feba88eaba8d9bd40dd1a000ef8d92f4；498项源码manifest SHA 358db7f764b738f38c83a1c036bc7259866f7040501a73e2679678cfa5927ca0。原树HEAD/status/hash/模式以及测试副本源码均未漂移。

业务13通过、0最终失败；Java53次执行通过（含重复专项，另4条件跳过）、Node43、Python3；新报告探针18案例，83来源/22卡/旧句卡非空调度、Chrome V1/V2/非零offset/断网/双标签/权限、音频单变量与提示传播实跑。命令/退出码/原始日志/DB UUID见交付报告与commands.jsonl；保留失败及更正复跑，不能把旧R3-PERF/R2 PASS代入。

截图：docs/qa/phase10f/r3-qa-g2-20261115/screenshots/ 与 extended-browser.png。私有测试凭据不打包，仅停止本轮标签容器，卷保留。曾出现测试容器OOM，最终容量仍需独立门禁；真实hint UI、实体麦克风、最终升级恢复未冒充通过。

交付ZIP路径与外层SHA见 output/handoff/r3-qa-to-r3-rel/20261115-g2-01.receipt.json。等待R3-DB正式交付纳入最终统一候选、重新冻结后按R3_QA_G2_HANDOFF.md影响矩阵重跑，再出最终签署。本报告不代表最终RC PASS；不commit/push/部署。
