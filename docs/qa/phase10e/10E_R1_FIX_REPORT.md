# Phase 10E-R1 定向整改与发布一致性验收

日期：2026-11-06（Asia/Shanghai）。结果：**ENGINEERING PASS / HUMAN CONTENT REVIEW NOT VERIFIED**。Phase10E 整体仍为 **CONDITIONAL PASS**，提交独立复审；不自动签完整阶段通过，不建议现在进入 10F。

## 1. 候选与边界

- 基础 HEAD：`76f57d6e07c28830361d1b8c48597fd550a2b8d4`；原工作分支 `codex/d02-core-r5-fix`。原工作区存在 10E 已修改/未跟踪实现，本轮全部纳入冻结，不以 HEAD 代替实际候选。
- 独立 managed worktree：`/Users/wangshiqi/.codex/worktrees/phase10e-r1/NorthstarEnglish`，detached，无新 commit。原工作区 923 个冻结文件 SHA 未变，见 `r1-evidence/original-workspace-preservation.json`。没有覆盖 10D-R7 现场。
- 阅读 AGENTS、IMPLEMENTATION_PLAN、适用一期设计、10E 阶段报告、导入设计/用户指南/测试与实施计划、10D-R7 最新报告，以及 Import/CLI/Publication/V013/测试工具。仓库无独立 `docs/qa/phase10e` 最新验收报告；独立审核 CONDITIONAL PASS 及 001–004 以本轮用户附件为输入，不虚构缺失报告。
- 原 JAR/Web 与历史 10E 副本构建身份不同，均已单独登记在 `candidate-identity.json`，未将它们当作本轮测试构建。
- 当前 JAR SHA-256：`2d7309f0bbef124769f7c5f4d3a6d0aefe2de8c24b9b092b1bc5cb1a27c194e8`；Web BUILD_ID：`9CUJ0rJfNN21TXeMKxVyN`。`jar-classes-match.json` 实证测试 classes/resources 共 135 文件与 JAR 逐字节相同。
- 最终完整源码 SHA 清单：`r1-evidence/final-candidate-sha256.json`；只属于 R1 的修改和新增文件：`r1-evidence/r1-changes.json` / `r1-only.diff`。原始未提交 10E 实现也随证据源清单提供，不误报为本轮新增。
- 个人 3308/8085/3100 不作为本轮目标；没有读取或修改个人学习 DB，没有停止个人服务、迁移/部署、commit/merge/push。所有 DB 写入仅新建 R1 标签容器。API/Web 专属端口 18286/13286；JUnit 部分既有 Origin 固定 3196，仅配置测试值，不启动该 Web 服务。

## 2. 缺陷根因、修复与设计理由

| 缺陷 | 根因 | 本轮修复与依据 | 结果 |
| --- | --- | --- | --- |
| 001 CLI/指南 | 文档误用 approved_package_sha256，并写成不存在的 snake_case JSON 字段；入口缺完整 help | 使用真实 camelCase planHash/packageHash；Apply/resume 仍批准 planHash，包哈希独立验证；误传包哈希给出明确错误；增加离线帮助和入口参数个数检查。指南的九种主命令经真实 CLI 执行 | PASS |
| 002 Publish 双提交 | ContentImport.publish 先调用 Publication.execute 完成事务，再另起事务写 entry/batch | 先在原候选真实 MySQL 用审计 UPDATE 触发错误复现；确认共享 JdbcTemplate/DataSource/TransactionTemplate 后，以 Publication 原事务包住 importer 成功审计回调。CAS、publication_audit、entry、batch 同连接提交；数据库异常回滚后向 CLI 报错，原请求可重试；成功请求重放只恢复原事实，不改后来的 current | PASS |
| 003 范围表述 | 10E 报告把“导入后学习端浏览器”误写成“Web 导入页” | 更正报告和指南；核对实际 Web 路由，只有学习页面与既有数据预检能力，没有课程上传/审批/Apply/Publish 后台。本轮不新增 Web 导入页 | PASS |
| 004 真人审核证据 | 原样例 pending_review，合成 fixture 审核只能证明引擎契约 | 原 A/B 状态及 reviewer 保持原样；生成原创 A 原文、校对候选、diff、transcript SHA、来源 SHA、音轨解码时长、逐句边界、结果空模板和本机播放器。正式 CLI 对原 A 实际返回 2，含 LICENSE_UNCONFIRMED / PROOFREADING_UNCONFIRMED / ALIGNMENT_UNVERIFIED | NOT VERIFIED（真实内容审核） |

Publication 公共 `execute(Request)` 保留；Importer 使用包内重载，在事务内执行审计回调，不靠 @Transactional 注解或嵌套独立提交伪装原子性。锁顺序、真实连接与 P01–P15 结果详见 `10E_R1_PUBLICATION_FAULT_MATRIX.md`。当前每包唯一 import_entry（uq_import_package），因此批次状态是该条目状态，回滚/提交均同步；不是新建跨课批处理器。

本轮无新迁移。V001–V013 所有文件 SHA 与冻结基线一致，V013.01–V013.04 Flyway 真实迁移与 checksum 日志保留。未改 core-v1 Schema、教学计划或学习业务。

## 3. 当前候选实际验证

以下均为本轮当前业务源码，非引用历史成功日志。命令在 R1 worktree 执行，统一由 `phase10e_r1.py` / 专属适配器记录 argv、cwd、源候选哈希、退出码和独立时间戳日志。

| 验证 | 实际命令入口/结果 | 证据 |
| --- | --- | --- |
| 原窗口复现 | baseline 原始源码 + ContentImportBaselineWindowTest：1/1；真实 UPDATE 失败后发布已提交、import 未同步 | baseline-risk-*.log、baseline-window.json、source-before/ |
| R1 故障/真实 CLI | `phase10e_r1_regression.py sealed-publication r1`：5/5，0 skip；含七处 JVM halt、三种 SQL 失败、双进程同请求/异版本 CAS、旧请求重放、媒体/许可/包漂移 | java-r1-sealed-publication-*.log、P-crash-*.json、cli-*.log、publication-sql-timeline.tsv |
| Java 全量基础组 | `phase10e_r1_regression.py regression2 full`：51/51，0 skip；含既有 Publication、10C 动态测验/报告、概念卡、旧 Demo 与持久化 | java-full-regression2-*.log |
| 10D 来源隔离组 | `phase10e_r1_regression.py knowledge2 knowledge`：1/1，0 skip；因现有 fixture ID 复用独立分库 | java-knowledge-knowledge2-*.log |
| E01–E04 导入组 | `phase10e_r1_regression.py lifecycle lifecycle`：7/7，0 skip；CoreContent 5 项及生命周期/恢复 2 项，含零写入dry-run、并发Apply、同ID异hash、stale、文件/DB故障、媒体drift、无练习basic_content、旧版访问 | java-lifecycle-lifecycle-*.log |
| Node | `npm test`：43/43 | web-node-tests-*.log |
| Python | `python3 -m unittest discover -s scripts/tests -v`：26/26 | python-final-*.log |
| Web 静态与构建 | `npm run typecheck`、`npm run lint`、`npm run build`：全部 0 | web-typecheck/lint/build-*.log |
| 后端构建 | Java21 `mvnw -f apps/api/pom.xml -DskipTests package`：0；验证 JAR 内135类/资源与测试加载内容一致 | final-java-package-*.log、jar-classes-match.json |
| 已导入 fixture 学习端 Playwright | `phase10e_r1_browser.py lifecycle imports`：A/B 实播、恢复、5/12题真实作答、去答案、无练习空态、历史版访问通过 | imports-browser-result.json、截图 output/playwright/phase10e/ |
| 旧 Demo Playwright | `phase10e_r1_browser.py lifecycle demo`：完整七项闭环通过，包括听写重放、来源、写作两版、测验复习、草稿、无AI；明确跳过录音 | demo-browser-result.json、截图 output/playwright/phase10e-r1-demo/ |
| 非空备份/恢复及再导入 | `phase10e_r1_transfer.py lifecycle restore-r1`：全部表/生成列逐值一致、内容文件hash一致、恢复A/B可读、第三课可导入发布并读取；重复恢复拒绝 exit1 为预期 | transfer-20261106020523.json、content-backup/restore-*.log、restored-new-import-*.log（1/1） |
| 历史与数据库重启 | `phase10e_r1_reconcile.py`：27张学习表在恢复及新课导入后逐值不变（有真实合成Attempt/两版写作）；实际重启MySQL后五张发布/导入表与保存值完全相同，entry/batch mismatch=0 | history-protection.json、database-restart-reconcile.json |
| 原样例门禁 | `northstar-content.py validate .local/phase10e-r1/samples/a`：2，为预期待审拒绝，不改confirmed | pending-sample-validation-*.log |
| 冻结核查 | 全历史迁移SHA不变、原工作区923文件不变；diff检查；证据ZIP独立校验 | candidate-identity.json、original-workspace-preservation.json、artifact校验日志 |

最终R1个案证据在 `r1-evidence/publication-final/`，采用CREATE_NEW禁止覆盖；包含子进程精确命令、PID、退出码，以及两个JVM都到达屏障后才同时放行的记录。根目录较早的R1结果仅为先前迭代诊断，不与最终个案混用。

全量组 + 知识组 + 导入组 + R1组 + 恢复组共65次JUnit用例执行，其中CoreContent 5项重复；不将重复次数充作更多独立场景。所有最终分组0失败、0错误、0跳过。基线风险复现是另一次原版测试，不计为修复候选回归。

10C/10D 本轮按依赖相关功能回归；未重复整个历史声学校准/所有旧迁移DDL中断矩阵。理由：R1只改CLI与Publication事务，未改播放器、测验评分、概念模型或DDL。当前候选重新执行真实空库迁移和非空同schema恢复，不借用旧迁移失败日志伪装本轮执行。

## 4. 全部失败记录与处理

1. 新测试初次编译：局部变量 `java` 遮蔽 java.nio 包名，已改 directJava，最终构建与测试通过。日志 fixed-build-* 保留。
2. 审校生成器初次使用 transcript() 返回 bytes 时重复 encode，已修正，human-review-packet-2 通过，原失败保留。
3. 全量组/来源组首轮因既有测试硬编码 Origin=3196，而R1初始环境用13286，收到真实403；只调整QA环境，与业务无关，分别新建 regression2/knowledge2 重跑通过。未放宽来源防护。
4. 备份首轮：新R1容器增加使Docker内存不足，lifecycle OOM exit137；oom-inventory.json 保留。只停止本轮已完成测试的容器，全部卷保留，未碰旧10E/10D或其他项目容器；重启lifecycle核对同UUID。
5. 备份次轮：data-transfer 在选择隔离role前先调用 local.environment，独立worktree无.env，明确失败。本轮仅在R1测试适配器提供运行时环境，再由真实工具核对R1目标；不复制/读取个人.env，不替换备份业务。backup-restore-final 通过。
6. 原样例 validate exit2，以及向已存在目标再次 restore exit1，均是预期负例；原始退出码未改成0。

本轮未留下未解决P0/P1工程缺陷。原版复现容器的中间状态保留作证据，不通过手工改审计/改current“修复”它。R1没有个人历史不一致修补任务。

## 5. 审校、证据包与停止

人工包：`10E_R1_HUMAN_REVIEW_CHECKLIST.md`、`human-review/`；本机 `listen-local.html` 引用 `.local/phase10e-r1/samples/a` 的真实合成音频。音频已解码/哈希核验，但真人逐句听查、文本确认、使用权确认都未完成；字段保持空值和 pending_review。音频未获再分发授权，因此不收入portable ZIP，不将测试使用权扩展成公开许可。

证据包：`output/review/northstar-phase10e-r1-sanitized-evidence.zip`。白名单包含源码、完整SHA、原/新事务实现、真实CLI结果、SQL时间线/逐值快照、迁移日志、失败记录、浏览器截图及独立 `verify-evidence.py`。不含私人DB、录音、Cookie、Token、密钥、.env或未授权教材/音频。原始日志在R1本地保留；包内保留机器路径作追踪，不包含密码。

冻结后用 `python3 scripts/verify_phase10e_r1_evidence.py output/review/northstar-phase10e-r1-sanitized-evidence.zip` 校验。包清单不自引用；最终压缩包SHA另存output/review。

**最终决策：工程 PASS，内容 NOT VERIFIED，整体 CONDITIONAL PASS。** 单事务Publish在所列中断、重放、并发与真实数据库故障下具有可靠恢复证据；CLI指南主要命令已实跑；未新增Web导入页。可提交10E工程独立复审，不能代替人类最终签收。先完成真人内容审校和本候选评审，再决定10F；本轮立即停止，不自动进入下一阶段。
