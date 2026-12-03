# Northstar English 开发前代码审查基线

日期 2026-12-01。基准提交 `565f83503594c6808f98812c8bc9d001d338d835`，分支 `harness/dev-eed66fd60d001b4f`。以当前操作员指定的 Git worktree 为边界，初始工作区及索引干净。下文行号对应基准提交。

## 覆盖及限制

- **入口与构建**：通过 Git 索引盘点根目录、`apps/`、`infra/`、`content/`、`scripts/`、`qa/`、设计参考和交付清单。未发现跟踪的子模块、符号链接或 `.github` 工作流。检查 npm workspace、Node 22/npm 10 约束、Web 锁文件直接依赖、TypeScript 增量配置、Java 21、Maven Wrapper 和数据库测试开关。仓库外 CI 和依赖公告未验证。
- **Web 与本地存储**：盘点 App Router 目录、工作台、复习、报告、设置和登录入口。重点跟踪 REST 代理、续学、IndexedDB 草稿和待发事件、录音缓冲与快照。当前登录页入口直达本地工作台，安全边界仍由回环绑定与 API 来源校验提供。
- **API 与持久化**：从 Spring 配置、数据库身份守卫和访问过滤器跟踪目录与音频、课程导入与发布、作答幂等回执、录音、复习和快照。盘点 V001–V013 迁移和本地/恢复 Compose，抽查事件与课程外键、录音状态、导入审计及测试隔离。
- **内容与 QA**：盘点 Demo 两版及导入、提取、发布、备份恢复和冒烟入口。参考实施计划、两份一期参考文档、Phase 10E、最近 UI 合并记录及本地全量测试记录。UI 合并记录指出部分历史浏览器证据来自带额外账号功能的候选，本轮结论以当前 Git 源码为准。

全仓覆盖按目录和关键数据流抽查。历史 QA 日志与快照、媒体二进制、传递依赖、各迁移升级组合及全部 UI 状态未逐项展开。未读取凭证或真实用户数据，也未验证外部许可。以下缺陷来自源码推导，历史复现另行标明。

## 按严重程度排序的发现

### P1 · 接口离线时无法取回已缓冲的录音

录音已写入 IndexedDB、上传失败后，如果仍可打开当前工作台，切换标签或重挂载录音面板时一旦远端列表也失败，初始化的 `Promise.all` 就不会将本地缓冲或待发命令放入状态。下载、丢弃及重试的入口随之隐藏，数据仍留在 IndexedDB。应分别加载远端列表、本地缓冲和待发命令，验证列表持续失败时重开面板仍可下载原始 Blob。

证据：[RecorderPanel.tsx:38](../apps/web/src/components/exercises/RecorderPanel.tsx#L38)、[RecorderPanel.tsx:56](../apps/web/src/components/exercises/RecorderPanel.tsx#L56)、[RecorderPanel.tsx:87](../apps/web/src/components/exercises/RecorderPanel.tsx#L87)。

### P1 · 删除录音时中断会留下私人音频

删除标记和幂等回执先提交。进程在 unlink 前退出，或 unlink 失败且后续未重试时，列表已隐藏该录音。重启对账跳过已删除行，并将这些 ID 算作已知文件，因此孤立文件日志也发现不了残留。应在启动对账中补做已确认删除的 unlink，并记录清理失败，测试数据库提交与 unlink 之间的中断。

证据：[RecordingController.java:103](../apps/api/src/main/java/local/northstar/practice/RecordingController.java#L103)、[PracticeCommands.java:40](../apps/api/src/main/java/local/northstar/practice/PracticeCommands.java#L40)、[RecordingController.java:22](../apps/api/src/main/java/local/northstar/practice/RecordingController.java#L22)。

### P1 · 大快照可导出却无法通过恢复预检

导出读取整表，无行数或文件大小限制。当下载文件超过 32 MiB 时，设置页会在读取前拒绝自己的导出。服务端还限制解包后字符串长度及单表 100,000 行。数据积累后可能无法通过界面完成恢复预检。应统一文件、编码和行数限制，给大快照提供明确的预检途径，增加导出到预检的边界往返验证。

证据：[ExportController.java:25](../apps/api/src/main/java/local/northstar/exportimport/ExportController.java#L25)、[ExportController.java:49](../apps/api/src/main/java/local/northstar/exportimport/ExportController.java#L49)、[ExportController.java:60](../apps/api/src/main/java/local/northstar/exportimport/ExportController.java#L60)、[DataTransferPanel.tsx:12](../apps/web/src/components/DataTransferPanel.tsx#L12)。

### P1 · 数据库回归受共享夹具影响

排序规则用例插入大小写两条夹具后，按整个词汇域统计小写 `bank`。其他夹具存在相同键时，断言会报告排序规则故障。另一用例只删除固定版本的句子，随后按整课清理身份，其他版本保留的引用可触发外键错误。历史隔离全量记录过上述一项失败和一项错误，本次未重跑。应限定归一化断言范围，按完整版本关系清理夹具或分配独立 schema，并验证改变执行顺序后的结果。

证据：[KnowledgeNormalizationIntegrationTest.java:35](../apps/api/src/test/java/local/northstar/knowledge/KnowledgeNormalizationIntegrationTest.java#L35)、[KnowledgeSourcesIntegrationTest.java:403](../apps/api/src/test/java/local/northstar/knowledge/KnowledgeSourcesIntegrationTest.java#L403)、[历史结果](progress/PHASE_LOCAL_FULL_TEST.md)。

### P2 · 重跑冻结内容写入会截断既有文件

文件内容相同时仍调用 `write_bytes`。进程在截断后中断可留下空文件或部分内容，后续重跑又会因内容不匹配而拒绝继续。应直接返回已匹配的文件，对新文件使用同目录暂存并原子排他落盘，覆盖中断和并发条件。当前测试覆盖顺序重跑和拒绝替换。

证据：[extract-demo.py:50](../scripts/extract-demo.py#L50)、[test_content.py:17](../scripts/tests/test_content.py#L17)。

### P2 · 音频验证依赖 macOS 解码工具

在缺少 `/usr/bin/afconvert` 的宿主机上，含音频的新包无法完成验证，音频服务也依赖该解码路径。README 已记录该平台限制。如果扩大部署平台范围，应将解码能力纳入环境检查，并验证各平台遵循同样的真实解码和时长契约。

证据：[AudioProbe.java:9](../apps/api/src/main/java/local/northstar/catalog/AudioProbe.java#L9)、[CoreContent.java:160](../apps/api/src/main/java/local/northstar/catalog/CoreContent.java#L160)、[CatalogController.java:103](../apps/api/src/main/java/local/northstar/catalog/CatalogController.java#L103)、[README.md:148](../README.md#L148)。

## 本轮验证

| 实际命令 | 退出码 | stderr 要点 | 用例数 |
| --- | ---: | --- | --- |
| `/opt/homebrew/bin/python3 -B -m unittest discover -s scripts/tests -p 'test_content.py'` | 0 | `..`，`Ran 2 tests in 0.001s`，`OK` | 运行 2，通过 2 |
| `/opt/homebrew/bin/python3 -B -m unittest discover -s scripts/tests -p 'test_content*.py'` | 0 | `.....`，`Ran 5 tests in 0.003s`，`OK` | 运行 5，通过 5，含上一组两项 |

两条命令各执行一次。测试导入的模块不会在加载时执行 CLI，写入限于 `TemporaryDirectory` 夹具，`-B` 禁用字节码缓存。通配符组创建临时外链测试路径拒绝，文件内容读取位于边界校验之后。两组均未启动服务或调用音频、PDF 辅助工具。测试范围为冻结写入、字面量解析、源文件边界和审校，未覆盖应用运行。

只读检查包括 Git `status --short --branch`、`rev-parse HEAD --show-toplevel`、`ls-files`、`ls-files -s`、最近阶段报告的 `log` 和定向源码定位。初次 `git` 不在 PATH，`/usr/bin/git` 遇 Xcode 缓存及全局配置权限限制。后续使用 Xcode 内置 Git，设 `GIT_CONFIG_GLOBAL=/dev/null`、`GIT_CONFIG_SYSTEM=/dev/null`、`GIT_OPTIONAL_LOCKS=0` 后核查成功。最终复核 HEAD、暂存区、跟踪文件差异及未跟踪路径。

| 未运行 | 原因及影响 |
| --- | --- |
| Web 安装、类型检查、lint、单元测试、生产构建 | 未登记。安装涉及依赖下载，构建及增量类型检查会生成文件。本次没有前端运行结果。 |
| Maven test/verify、`scripts/local.py db-test` | 未登记。Wrapper 缺缓存时会下载 Maven，编译写 `target/`。数据库工具读取 `.env`，集成测试会连接并写测试库。当前 Java 编译、迁移和历史集成故障未复验。 |
| Playwright、服务启动、导入发布、备份恢复 | 未登记，涉及启动进程、服务访问、写数据或输出文件。真实浏览器权限、麦克风、解码与恢复闭环未实测。 |
| 其他 Python、历史 QA 脚本及在线依赖扫描 | 登记范围为内容测试。历史阶段结果仅供定位，未作本轮运行证据。 |

## 建议处理顺序

1. 先隔离数据库夹具，恢复可重复的全量回归基线。
2. 优先验证录音离线取回、删除中断恢复和大快照预检的闭环。
3. 补齐冻结写入原子性。若下一阶段扩大运行平台，明确解码依赖并在对应平台验收。
