# Phase 10E 课程导入使用指南

R1 校正：2026-11-06。**课程通过本地 CLI 导入，Web 端负责展示并学习已经发布的课程。** 没有 Web 上传、审批、Apply 或 Publish 后台。仅支持 `basic_content`，不导入四册版权教材。

## 1. 准备运行时与隔离目标

使用项目已有 Java 21 / Python 3；不改变全局版本。在仓库根目录编译独立入口（不启动 Spring）：

```bash
apps/api/mvnw -f apps/api/pom.xml -DskipTests package dependency:build-classpath -Dmdep.outputFile=target/import-classpath.txt
python3 scripts/northstar-content.py --help
```

必须通过受限本地配置提供下列变量；不要把密码写到命令行、报告或浏览器：

| 变量 | 实际约束 |
| --- | --- |
| `MYSQL_PORT` | 已核对的独立 MySQL 回环端口，禁止个人 3308；本轮也不使用个人 API 8085 / Web 3100。 |
| `DB_NAME` | `northstar_english` 或 `northstar_phase01_test`；恢复副本仅在 `NORTHSTAR_ALLOW_RESTORE_DB=true` 时允许 `northstar_restore_YYYYMMDDHHMMSS`。 |
| `NORTHSTAR_IMPORT_DB_UUID` | 必须匹配目标 `@@server_uuid`，个人 UUID 会被拒绝；库内 project_identity 也须匹配。 |
| `NORTHSTAR_IMPORT_MEDIA_ROOT` | 独立、已创建的导入媒体根目录。 |
| `DB_IMPORT_PASSWORD` | 目标 `northstar_importer` 的密码。 |
| `JAVA_HOME` | Java 21 项目运行时。 |
| `NORTHSTAR_IMPORT_RUNTIME` | 可选，已编译 `classes` 和 `import-classpath.txt` 所在目录，默认 `apps/api/target`。 |

目标须已由维护流程迁移到 V013.04，且 importer 权限已配置。CLI 从不自动迁移。不要把 R1 部署或迁移到个人环境。

以下用 `PACKAGE` 表示人工准备的 core-v1 包目录，用 `SOURCE_ROOT` / `SOURCE_FILE` 表示合法来源目录及其相对路径。输出文件须为新路径，避免覆盖原始校对记录。

## 2. inspect 与 extract：只生成候选

```bash
python3 scripts/northstar-content.py inspect --root "$SOURCE_ROOT" --input "$SOURCE_FILE" --output inventory.json
python3 scripts/northstar-content.py extract --root "$SOURCE_ROOT" --input "$SOURCE_FILE" --output candidate.json
```

UTF-8 文本可直接提取；PDF 需提供已编译本地 PDF helper（`NORTHSTAR_PDF_HELPER`）；音频和图片仅清点，仍需转录。提取结果为 `unreviewed`，不是已审校课程包。

core-v1 包需另行准备 `package.json`、外部 `manifest.json`、原始来源文件和真实音频；inspect/extract 不会自动编写课程结构。原稿、校对稿、来源 SHA、规范化 SHA、音轨 SHA 和逐句边界均须可追溯。

真正的审核人必须核对来源使用权、文本及逐句音频后留下真实记录，才可填写 `confirmed`、reviewer、reviewedAt、verified alignment。不得把测试 fixture 的合成 reviewer 当作人工核验。本轮 A/B 样例保持 `pending_review`，不能照下面流程强制发布。

## 3. validate → dry-run → 获取 planHash

```bash
python3 scripts/northstar-content.py validate "$PACKAGE"
python3 scripts/northstar-content.py dry-run "$PACKAGE" > plan.json
python3 -c 'import json; p=json.load(open("plan.json")); print(p["planHash"])'
```

每条命令先确认退出码为 0，再继续。validate 验证 Schema、身份与跨课引用、来源审校/许可/到期、原文与校对哈希、音频解码/哈希/对齐、练习语义和 basic_content profile。失败输出结构化 issues，退出 2。

dry-run 在只读一致性事务中生成计划，不改数据库和目标媒体；上面的重定向仅创建本地计划文件。真实输出字段均为 **camelCase**：

| 字段 | 作用 |
| --- | --- |
| `packageHash` | 规范化 package 内容 SHA-256，标识课程内容；不是 Apply 的批准凭证。 |
| `rawHash` | package.json 原始字节 SHA-256。 |
| `manifestHash` | 外部 manifest.json 字节 SHA-256。 |
| `planHash` | 整个冻结计划（移除自身 planHash 后）的规范化 SHA-256；绑定包、数据库 UUID/schema、媒体根、current 指针、目标内容快照和媒体状态。 |
| `conflicts` | 必须为空的导入冲突列表。 |
| `expectedCurrentVersionId` | 干运行时的 current 指针。 |

数据库字段 `package_sha256`、`plan_sha256` 是审计表列名，不是 CLI JSON 字段名。不得将 packageHash 当作 planHash。

## 4. apply → verify

人工检查完整计划与冲突后，明确批准该 planHash：

```bash
APPROVED_PLAN_HASH=$(python3 -c 'import json; print(json.load(open("plan.json"))["planHash"])')
python3 scripts/northstar-content.py apply "$PACKAGE" plan.json "$APPROVED_PLAN_HASH"
python3 scripts/northstar-content.py verify "$PACKAGE"
```

设置变量只读取哈希，不代表自动审批；批准人应先完成上一步审查。apply 必须验证批准的 **planHash** 和计划内容哈希，再独立验证 packageHash/rawHash/manifestHash。误传 packageHash 返回 `PLAN_HASH_REQUIRED_NOT_PACKAGE_HASH`，其他错误批准值返回 `PLAN_HASH`。

媒体先落地，单课 DML 与导入审计在数据库事务内提交。`applied` 仍未发布；同包重放返回 `no_op`，同时核验已有投影与媒体。verify 返回 `verified` 与导入 state。

目标 current 指针、数据库内容、目标媒体或包发生变化，原计划可能失效（`STALE_CURRENT` / `STALE_PLAN` / `STALE_MEDIA` / `PACKAGE_CHANGED`）。命令会拒绝，**不会静默重新生成计划继续执行**。应保留旧计划，重新 dry-run 到新文件并重新审查批准。

## 5. status 与 resume

```bash
python3 scripts/northstar-content.py status "$PACKAGE_ID"
python3 scripts/northstar-content.py resume "$PACKAGE" plan.json "$APPROVED_PLAN_HASH"
python3 scripts/northstar-content.py verify "$PACKAGE"
```

status 引用 `packageId`；resume 与 apply 使用同一个入口，必须引用原包、原冻结计划和原批准 **planHash**，不是 operationId 或 packageHash。合法媒体落地中断可恢复；已有 applied/published 导入返回 `no_op`，不会重复生成版本或学习证据。若目标已漂移则安全拒绝。

`orphaned_media` 表示媒体 journal 已存在但数据库提交未找到；`partial_failed` 保留失败恢复锚点。不要删除现场、手工 UPDATE 审计或重置指针。

resume **不会发布**。发布前中断，仍需显式 publish；发布响应丢失，使用原 operationId、expected current、actor 重放原 publish 请求。

## 6. 显式 publish

仅在真实人工审校、权利确认、逐句听查、verified alignment 均满足后执行。以下变量由操作者明确提供：

```bash
python3 scripts/northstar-content.py publish "$PACKAGE" "$OPERATION_ID" "$EXPECTED_CURRENT" "$ACTOR"
python3 scripts/northstar-content.py status "$PACKAGE_ID"
```

`OPERATION_ID` 是一次请求的 UUID；`EXPECTED_CURRENT` 为真实 current version ID，或字面 `null`（当前无版本）；`ACTOR` 为真实操作者标识。同一请求重放必须保持这三项一致。改变请求却复用 operationId 会返回 `OPERATION_CONFLICT`；CAS 不一致返回 `CURRENT_VERSION_CONFLICT`。业务拒绝和其他失败退出 2。

R1 将 Publication CAS、Publication 审计、import_entry 和 import_batch 更新合并到同一真实 JDBC 事务。提交前进程退出全部回滚；提交后响应丢失，status 已显示 published，原请求重放返回原 PUBLISHED 事实且不改变后来合法更新的 current 指针、不增加发布审计。`published` 表示历史发布事实；随后 current 可指向另一合法版本，不能靠改历史状态来重设 current。

成功仅表示 `basic_content` 基础内容可学；没有 learningPlan 时不宣称教学闭环。通过 Web 课程中心查看已发布课程；本工具不提供 Web 导入后台。

## 7. 失败处理与边界

保留原始包、计划、隔离身份、日志和媒体，先 status/verify；unexpected DB failure 会回滚并返回失败，恢复后重放原请求。已发布课程的媒体损坏仍须修复文件原因，不能绕过验证或篡改历史哈希。

源码内的故障注入构造器只供 Java 测试；正式 CLI 没有 kill/fault 开关。系统语音样例仅限本地测试，未获得再分发授权。完成本轮后停止，未经另行批准不进入 10F、不提交或部署。
