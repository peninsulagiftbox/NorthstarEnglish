# Phase10F R3-DB G2 集成交付

日期：2026-11-15，Asia/Shanghai。职责：R3-DB。范围：数据库整改和隔离验收；不提交、推送、合并、部署，不访问个人学习库。最终签署状态及交付 SHA 见本报告末尾与封存包 DELIVERY_CONTRACT.json。

## 迁移整改与文件

- `database/r3-g2/teaching/`：完整原教学历史及原 016 候选，新增 019.01/02/03 性能迁移。
- `database/r3-g2/account/`：完整原账号历史，017/018 为此支线新引入的教学迁移，019 为与教学线相同的性能迁移。两套目录互斥，不混入同一 Flyway location。
- `database/r3-g2/archive/`：原账号014不可变归档；`MIGRATION_SIGNATURES.json` 记录全部 SQL SHA256 与 Flyway CRC32；README 记录依赖和拒绝路径。
- `database/r3-g2/patches/application-dependencies.patch`：隔离集成候选 ContentImport 的两处019.03依赖：允许该Schema版本；将教学表纳入导入内容快照。原工作树业务源码及其未提交修改不变。
- `scripts/r3-db-g2/`：真实 Flyway Java入口、完整隔离验证、续跑补验、已验收最小权限、离线历史签名门禁、封装和独立包校验脚本。

账号 V014.01 SHA256：`c7895f88b9dc4120dd9a1d56e48c06610eccb972af97cd7f7773fc68eb3d267b`，Flyway checksum `1429716001`。
教学 V014.01 SHA256：`0e49a5506d0f06a3929aec1c3d178e67c40547f1d25017735f47154d1cca50e6`，Flyway checksum `-1260699009`。

1553 修复保留 knowledge_point_id/exercise_id/task_id/version_id 的非唯一前导索引，及 writing_revision 原唯一键所支持的 task_id 索引。未删除外键、关闭FK检查、改已执行迁移、编辑历史、repair、clean 或 baseline。失败账号014保留success=0和已提交部分DDL；恢复走故障前备份与全新卷。

## 历史矩阵与真实数据

| 路线 | 本轮输入 | 结果证据 |
| --- | --- | --- |
| A 未执行014 | 非空013.04，真实HTTP听写、Revision、录音与收藏 | a-upgrade-comparison.json |
| B 教学014已执行 | 非空015.05，以上数据+真实教学plan_instance | b-upgrade-comparison.json |
| C 账号014已执行 | 原014在预先存在FK支持索引的隔离非空库中由Flyway真实执行成功；history原件保留 | c-account-original-success-history.tsv、c-upgrade-comparison.json；误用教学目录真实校验失败 |
| D 账号014部分DDL失败 | 原账号SQL真实1553，success=0；未原地重试 | d-failed-history.tsv；pre014-backup.sql恢复至新卷后升级对账 |
| 未核实目标 | 未连接任何个人目标 | TARGET_HISTORY_NOT_VERIFIED；不推断个人库可升级 |

Demo没有概念投影，所以历史概念卡是明确的管理员合成恢复夹具，不伪称由听写产生，也不计作掌握证据。真实概念/教学证据业务由TeachingIntegrationTest验证。

## 验证与原始证据

最终 campaign：`docs/qa/phase10f/r3-db-g2/1794746085803161000/`；此前引导失败在同级其他campaign保留。每条命令、退出码、日志SHA见commands.jsonl；HTTP结果、全表逐列HEX、完整FK拓扑、原始dump/触发器dump、开启FK逐条恢复SQL、媒体zip与各条历史均保留。

执行：`python3 scripts/r3-db-g2/verify.py --candidate /private/tmp/northstar-r3-rel-g1-integration-20261115 --predecessor <原R3隔离predecessor.jar> --fixtures <原R3合成a/b包> --recording <合成WebM>`。
首轮主流程在后账号库误用旧播种器处退出；保留该失败RESULT与日志。随后以同一campaign执行 `qualify.py 1794746085803161000 --tests-only` 续跑业务组，再执行 `qualify.py 1794746085803161000` 补验。不将首轮退出码记为0；最终脚本已合入发现的所有引导修正。

- 项目级 Java21 + Maven3.9.9 离线package通过；不改全局运行时。
- 教学主线核心业务6项、教学合同/集成5项、账号支线核心业务6项通过，均无跳过。覆盖真实HTTP、作答幂等、写作版本、录音持久化、测验及教学证据；使用R3-REL最小权限。测试中需要显式Mockito5.23.0 javaagent。
- A/B/C/D逐值对账通过；最终非空库79表、8075单元格在新卷恢复、MySQL重启后均精确一致，含真实history。每次全量反连接检查所有FK，无孤儿。
- 最终补验包含两线列定义一致、未知收藏外键拒绝、同列异名索引复用且再次迁移不重复建索引、媒体/录音逐文件SHA、恢复库真实录音读取、注册、听写重试及应用重启后同eventId不重复入库。
- `python3 -m py_compile scripts/r3-db-g2/*.py` 与 `git diff --check` 用于交付脚本/补丁检查。

早期失败及原因均保留：空库project_identity顺序、临时密码格式、历史HTTP字段、Demo无概念投影、旧播种器误用、重启就绪等待、旧Mockito agent、测试授权过宽及MySQL全局变量重启恢复、教学内容夹具路径及实际Schema白名单。没有把失败标为通过。

## 交付与边界

只读包位于 `output/handoff/r3-db-to-r3-rel/`，内含完整迁移、源码/应用依赖补丁、前置历史jar、被测后端jar、合成输入、原始证据、可重跑脚本、MANIFEST和正式交付合同。封存不覆盖旧包。ZIP SHA、manifest SHA及具体目录记录于同级SEAL文件。接收方可直接访问共享绝对路径，并用verify-package.py独立核验；重跑应先复制到新可写临时目录。

该签署仅针对隔离可集成DB交付，不替代R3-REL独立签收、R3-QA统一候选回归或G3/RC容量发布。未做本轮浏览器UI/实体麦克风验收；没有UI修改，无新增截图。新建容器在验收结束停止，全部Volume和失败现场保留；无清卷。未知历史及无故障前备份的失败库仍明确拒绝自动升级。下一步由R3-REL独立接收此包，审核后再进入其负责的门禁。

最终签署：MYSQL_1553_FIXED=PASS；MIGRATION_HISTORY_MATRIX_STATUS=PASS；PERF_INDEX_MIGRATIONS_STATUS=PASS；NONEMPTY_UPGRADE_STATUS=PASS；RESTORE_STATUS=PASS；DB_INTEGRATION_READY。TARGET_HISTORY_NOT_VERIFIED保留。R3-REL接收状态仍为PENDING_INDEPENDENT_VERIFICATION。

封存后的外部定位记录（包内报告为封存时快照）：

- 只读目录：`/Users/wangshiqi/Project/NorthstarEnglish/output/handoff/r3-db-to-r3-rel/20261115-g2-1794746085803161000`
- ZIP：`/Users/wangshiqi/Project/NorthstarEnglish/output/handoff/r3-db-to-r3-rel/20261115-g2-1794746085803161000.zip`
- ZIP SHA256：`122fb1031ce46375cb18b4c8947378bcdab04487fefa058b008b2ba2f1acdcc9`
- Manifest SHA256：`1ef10a75b8b9eba16b0ead6a8b80c3eaed29b490ed2fbd097b77ac2066feb45b`
- 3207项文件及ZIP独立解包复核PASS；接收凭据为R3-DB自校验，不冒充R3-REL签收。
