# Phase G3 — 首次全新安装发布候选准备

2026-11-16，Asia/Shanghai。最终状态为 `G3_FRESH_INSTALL_READY_FOR_APPROVAL`。

## 修改与决策

记录 `FRESH_PERSONAL_INSTALL_CONFIRMED`。旧个人数据库身份、只读核验和历史协调不再是本次前置条件。原始G3报告及旧升级兼容方案保存在 `docs/release/g3/history/20261116-before-fresh/`，下方也保留本报告初版原文。

新增 `database/fresh-install/V000__project_identity.sql` 与 `scripts/g3/fresh-route.py`，以V000加冻结teaching路线构成71条完整首次迁移。V014.01只加载教学版本，V016补齐账号，不改已执行迁移，不repair/clean/baseline。初始0表和无history由实际SQL验证。

新增 `FreshMigrate.java`、`fresh-install-rehearsal.py`、`personal-beta.py`、`service-runner.py`、`operations-rehearsal.py`、`check-fresh-constraints.py`、`fresh-browser-smoke.py`、`package-fresh-evidence.py` 和7个普通用户.command入口。正式运行方案为专属Compose MySQL加原生Java21/Next，按需启停。

数据库采用冻结G2支持的northstar_english，正式Compose为northstar-personal-beta-v1-source，Volume为同名加-data。拟用端口3100/51782/3308，全部loopback。配置、媒体、日志、备份和独立恢复目录详见审批单。正式资源尚未创建。

## 实际验证

- `python3 scripts/g3/fresh-install-rehearsal.py --candidate <冻结G2树>` 最终退出0。71条迁移、80表、593列、423约束元数据、65触发器、三条V019索引通过。完整合成HTTP验证账号、Quiz、作文、录音上传/字节读取/回放观察/自评、复习、教学测验与五层报告。账户B无法读取A媒体，event幂等。未到期保持窗口没有虚构成绩。
- 空库演练独立恢复79张业务表、8674个单元格逐值一致，147FK零孤儿。全部约束和触发器定义、history及媒体SHA一致。DB/API重启后重新读取，重复migrate无历史或数据变化。
- 最终 `personal-beta.py install --rehearsal --root <v3专属目录> --candidate <冻结树>` 退出0，使用同一安装入口初始化空库和Demo。
- `operations-rehearsal.py --root <v3专属目录>` 最终退出0。生产Web/API启动、状态、安全停止、重启进度、停写备份、新卷恢复、逐表数据/媒体摘要和history一致。恢复副本通过自己的operationsRoot启动最终Web/API，重新登录并读回原作文。
- `check-fresh-constraints.py <v2隔离目录>` 退出0。93UNIQUE、80主键、103CHECK、147FK和65触发器元数据。邮箱重复、未知账号FK、冻结题集更新分别核对准确MySQL错误，失败后全表数据不变。
- Chrome实际浏览器通过注册、目录、课程、音频进入playing、暂停、刷新、报告及断网恢复。截图 `output/playwright/g3/fresh-install-lesson.png`，摘要 `fresh-browser-result.json`。Safari及真实麦克风待人工。
- `validate-content.py <冻结树>/content/demo-01/v2` 退出0，ID/来源/四册catalog_only/10音频hash、MIME、解码时长通过。真人审校和权利仍PENDING。
- Mac/Docker/端口/磁盘只读采样，Java21 jcmd实测堆占用，Docker/MySQL/Java/Next资源、卷/媒体/日志/备份空间见资源报告。短时安装和独立恢复空间足够，系统swap偏高。
- Python py_compile、全部.command的zsh -n、git diff --check通过。Java新增runner由真实Java21源文件执行编译并调用Flyway。冻结G2业务编译及全量单元测试属于既有G2证据，本轮未重跑。

## 失败记录及修正

首轮测试密码格式不符合G2的64位十六进制约束，改为随机生成符合约束的值。早期运维入口关闭Flyway导致ContentSeeder缺Bean，恢复正常校验。测试库名northstar_personal_beta被冻结DatabaseGuard拒绝，最终选用专属实例内受支持的northstar_english。以上失败现场保留。

测试结果对象曾因共享字典把合成DB密码字段带入本地摘要，已修正复制方式并清理公开摘要，脱敏包另行检查敏感字段。所有凭据均属于本轮合成资源。约束负向探针曾使用不存在列，最终改为冻结题集并验证具体错误诊断。早期触发器158为TSV原始行数，实际COUNT为65，最终结果已修正。

原始日志、命令返回码、迁移输出、SQL与配置归档留在私有 `.local/g3/`。脱敏包为 `output/review/northstar-g3-fresh-install-sanitized-evidence.zip`，包内CRC和逐文件SHA256均核验通过。最终摘要、逐迁移SHA和脱敏证据可公开审阅。所有本轮容器停止，保留测试卷及日志，未执行清理。

## 验收与下一步

技术准备及精确安装方案可供审批。内容/音频权利及真人审校PENDING，Safari/实体麦克风PENDING，整机重启、睡眠唤醒、全天资源待真人。安装需用户单独明确批准具体清单，并在执行前重查资源与内容签署。

`DEPLOYMENT_AUTHORIZATION=NOT_GRANTED`，`PERSONAL_BETA_IN_USE=NOT_YET`。当前未提交、推送或部署个人服务。正式安装和真实学习阶段等待本阶段审核。

## 初版报告原文

# Phase G3 — 个人 Beta 安全部署准备

日期：2026-11-16（Asia/Shanghai）。本轮未获个人目标只读核验或部署授权，最终产品验收未签署。

## 修改与决定

新增 `scripts/g3/{rehearse,browser-smoke,package-evidence}.py`，只复用 G2 冻结产物和已有 R3-DB 工具，不改业务/SQL/现有运行配置。新增 `docs/release/g3/` 14份G3文档、状态与结果JSON，用户指南 `docs/user/NORTHSTAR_PERSONAL_BETA_GUIDE.md`。原dirty改动全部保留，未提交Git，未进入后续阶段。

候选manifest `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。本轮核对667项源码、生产JAR及Web routes hash，未从主工作区构建。

选择待批按需架构：Compose MySQL8.4.9 + 原生Java21 + 生产Next。冻结Web代理API51782；计划Web3100/MySQL3308，最终需按目标审批重查。未安装登录项或个人启停入口。

## 实际验证

- Mac/Docker只读审计：M3/16GiB，Docker约7.75GiB，磁盘约34GiB可用，旧6个MySQL及其他项目服务原样保留。项目Node22.23.2/Java21.0.12.1可用，无全局版本修改。
- `python3 scripts/g3/rehearse.py --candidate <G2冻结树>`：退出0。全新合成源/恢复容器与卷；生产JAR提交听写、写作、合成录音及event幂等；79表1171单元格逐值恢复一致，147外键检查通过；25内容文件/1录音hash一致；DB与API重启后可读。
- `python3 scripts/r3-db-g2/select-history.py <本轮合成history>`：退出0，teaching签名匹配。个人历史仍未核验。
- `python3 scripts/validate-content.py <冻结树>/content/demo-01/v2`：退出0；技术内容结构/音频hash/解码时长通过，不代表真人/合法性通过。
- `python3 scripts/g3/browser-smoke.py --candidate <G2冻结树>`：最终退出0：注册、目录、刷新、断网恢复、退出401通过，详见browser-result.json。失败及复跑均保留，本轮首次精确密码标签定位超时、退出端口TIME_WAIT检查、Playwright相对URL及退出请求缺Content-Type及紧凑JSON结果解析均为测试脚本问题，未修改产品掩盖问题。
- `python3 -m py_compile scripts/g3/*.py`，`git diff --check`；证据包CRC及SHA256SUMS逐项核验。

未重复G2的Java/Maven编译、43项前端测试、100k容量和完整历史矩阵，本轮无产品源码修改。G2结果仅作为已有证据引用。截图：`output/playwright/g3/chrome-courses.png`（仅合成账户）。所有失败原始日志、合成dump和进程资源采样在`.local/g3/`；脱敏包不收集SQL、私人媒体或秘密。

## 验收边界

授权内技术准备与合成恢复已执行；发布仍阻断。目标DB/Schema未核验，不能确定唯一个人路线；个人备份可信性未验证；课程权利/真人审校pending；真实Safari/麦克风未测；Mac重启、长时资源/续航、个人服务单一启停入口未验证。没有新增已确认的产品P0/P1；这些门槛仍阻止发布。

部署执行、真实学习、最终验收文档仅有NOT_EXECUTED及待填字段，无预签PASS。状态以`docs/release/g3/G3_STATUS.json`为准。正式证据包：`output/review/northstar-g3-personal-beta-sanitized-evidence.zip`，附SHA256。

## 下一步

先由用户指定个人目标并单独授予只读身份/history/Schema核验；完成真人内容权利审校和Safari/麦克风验收。目标克隆演练后补齐具体部署审批单，再请求备份/迁移/启停/切换的独立授权；当前不部署。真实用户学习与独立恢复未完成前不得签署PERSONAL_BETA_IN_USE。
