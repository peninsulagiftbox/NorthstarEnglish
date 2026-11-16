# Phase 10E-R1 定向整改结果

2026-11-06（Asia/Shanghai）。**ENGINEERING PASS / HUMAN CONTENT REVIEW NOT VERIFIED**；整体 CONDITIONAL PASS，等待独立复审，不自动宣布完整10E通过。

## 修改与文件

- `apps/api/src/main/java/local/northstar/catalog/ContentImport.java`、`ContentPublication.java`：同一真实JDBC事务原子完成CAS、Publication审计与两张import审计；异常回滚、同请求重放、后续版本保护。
- `ContentImportCli.java`、`scripts/northstar-content.py`：真实参数/帮助契约，Apply/resume批准planHash，误传packageHash明确拒绝。
- `docs/phase10/10E_IMPORT_USER_GUIDE.md`：inspect→extract→validate→dry-run→planHash→apply→verify→显式publish，以及status/resume；更正camelCase字段。
- `docs/progress/PHASE_10E.md`：更正Web交付范围，历史日志与R1结果区分；没有Web导入后台。
- 新Java原版复现/R1进程故障/真实CLI测试、Python帮助文档测试；R1专属环境、浏览器、恢复、审校、对账和证据校验工具。
- 完整R1修改SHA与diff：`docs/qa/phase10e/r1-evidence/r1-changes.json`、`r1-only.diff`；原有未提交10E代码完整保留。

## 决策与实际验证

没有新依赖、Schema重设计或Flyway迁移；所有V001–V013文件与初始冻结哈希一致。独立工作区 `/Users/wangshiqi/.codex/worktrees/phase10e-r1/NorthstarEnglish`；原分支/HEAD和923文件均保持，未覆盖10D-R7。

Java全量基础51/51、10D来源1/1、导入组7/7、R1组5/5、恢复再导入1/1，最终全部0 skip。Node43/43、Python26/26、typecheck/lint/build、Java21 package、两组Playwright、非空SQL/媒体恢复及27张学习表逐值保护通过。Publish七处JVM halt、三个SQL失败、双进程CAS与重启对账通过。原版双提交窗口已真实复现并保留。

原JAR/Web构建身份单独冻结；本轮JAR SHA `2d7309f0bbef124769f7c5f4d3a6d0aefe2de8c24b9b092b1bc5cb1a27c194e8`，Web BUILD_ID `9CUJ0rJfNN21TXeMKxVyN`；135个JAR类/资源与实际测试加载字节一致。

命令、原始退出码和失败日志见 `docs/qa/phase10e/r1-evidence/`；详细根因/命令/范围见 `docs/qa/phase10e/10E_R1_FIX_REPORT.md`；P01–P15见 `10E_R1_PUBLICATION_FAULT_MATRIX.md`。截图在 `output/playwright/phase10e/` 与 `output/playwright/phase10e-r1-demo/`。

## 未验证与边界

- 原创A/B仍pending_review，真人文本、逐句音频、使用权确认NOT VERIFIED。审校清单和本机播放器已生成；未伪造reviewer、reviewedAt或真实发布。数据库发布演练仅合成审核fixture。
- 系统语音无再分发授权，保留本地可播放文件，不纳入ZIP。实体麦克风、人工听感、其他浏览器未测。
- 首轮测试配置403、编译/生成器错误及本轮容器OOM均保留，处理和重跑结果详见报告。只停止/重启本轮自有资源，全部卷和故障现场保留。
- 未迁移/写入个人数据库、未停止个人Web/API、未部署、未Git提交/合并/推送、未进入10F。

## 交付与下一步

`output/review/northstar-phase10e-r1-sanitized-evidence.zip`，附独立校验脚本与SHA清单。可交工程复审；真实内容发布须人工审校后另行显式演练。当前不建议直接进入10F；停止等待审核。
