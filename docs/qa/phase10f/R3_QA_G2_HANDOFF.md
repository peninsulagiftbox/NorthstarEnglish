# R3-QA G2 业务回归交付

状态：**QA_HANDOFF_READY**，仅针对 G1-02 接收集成候选。最终统一候选 **NOT_FROZEN / NOT_SIGNED**。日期：2026-11-15，Asia/Shanghai。

接收工作树 `/private/tmp/northstar-r3-rel-g1-integration-20261115`，detached HEAD `97e49775feba88eaba8d9bd40dd1a000ef8d92f4`，dirty。完整 status 在 `r3-qa-g2-20261115/candidate.json`。实际源码/测试/内容/构建输入 498 项，manifest SHA-256 `358db7f764b738f38c83a1c036bc7259866f7040501a73e2679678cfa5927ca0`。范围含 apps/api、apps/web、scripts、infra、content、根 package/lock/Node 配置；不以历史报告、旧 qa 证据、依赖或生成目录充当源码。独立测试副本 `/private/tmp/northstar-r3-qa-g2-20261115`，498 项哈希/模式与接收树一致；测试后接收树 HEAD、status、源码及副本源码全部未漂移。

本轮交付目录 `output/handoff/r3-qa-to-r3-rel/20261115-g2-01`；ZIP 与 SHA 见同目录外的 `20261115-g2-01.receipt.json`。提供共享文件系统交付，不声称另一聊天已签收；本轮聊天列表返回空，未发送虚构的接收消息。

## 本轮实跑验收

| 编号 | 回归 | 结果 | 本轮原始证据（位于 r3-qa-g2-20261115） |
|---|---|---|---|
| QA01 | F02 跨课程/跨情境正例、概念匹配、真实报告分母 | PASS | r3-transfer-browser.json、policy-results.json |
| QA02 | 实际读取课文曝光后正式作答被排除；可信 hint 记录经真实 AssessmentController 传播到 hint_used 并排除 | PASS | extended-results.json、hint-results.json、hint-observation-fixture.sql |
| QA03 | 保留文本/题目/情境，仅降低 MP3 音量的新版本不算迁移 | PASS | audio-only-results.json、audio-only-decode 日志、实际 dry-run/apply/publish 日志 |
| QA04 | easy 非支持自评返回422，五层报告不变；自评不变成客观通过 | PASS | audio-only-results.json、policy/unit日志 |
| QA05 | 曝光 unknown、不独立重复、缺少客观基线等排除 | PASS | EvidencePolicyTest、本轮272行合成夹具、policy-results.json |
| QA06 | 23h、24h、72h、72h+1s、5d、9d、9d+1s；唯一来源分母、非百分比平均 | PASS | policy-results.json、EvidencePolicyTest日志 |
| QA07 | V1实例/作文/报告保留，V2独立分母；真实非零音频offset跨发布与API重启恢复 | PASS | r3-transfer-browser.json、r3-coexist-browser.json |
| QA08 | Chrome断网提交保留outbox，恢复后沿用相同eventId确认 | PASS | extended-results.json（同ID两次请求） |
| QA09 | 真实双标签竞争同版本CAS，一方200、一方412；复习409与幂等 | PASS | extended-results.json、TeachingIntegrationTest、ConceptReviewIntegrationTest日志 |
| QA10 | 恰好83来源、每页20、5页，无重复/遗漏 | PASS | queue-results.json，真实来源控制器读取合成持久化夹具 |
| QA11 | 22概念卡队列跨页；旧句卡非空基线due/reps逐值不漂移 | PASS | queue-results.json（legacyBefore/After） |
| QA12 | LocalAccessFilter、过期账号头409、登录/退出/A重登 | PASS | extended-results.json、LocalAccessFilterTest日志 |
| QA13 | B不能读A教学实例/来源、录音音频404，教学报告和原始证据为空 | PASS | extended-results.json、policy-results.json |

**业务验收13通过 / 0最终失败。** Java实际执行53次通过（35单测中4跳过，另16核心、5教学、1概念；含重复专项），Node43通过，Python3通过。报告探针18命名案例、分页4检查、Chrome3主阶段与6补充专项、音频2检查及hint链路1检查全部通过。编译、typecheck、Web生产构建和Java package退出0。条件跳过4项不计通过：ContentImportBaselineWindowTest、CoreContentTest的2资源条件项、TeachingContractTest；后者在教学组已实际执行。上述次数不可当成去重后的独立业务需求数。

每次命令的实际argv/cwd/退出码、源码manifest、DB UUID/schema/端口、原始日志SHA在 `commands.jsonl`。驱动进程真实退出码在 `driver-outcomes.json`；API/Chrome结果中的HTTP原文与身份、owned-processes.jsonl补充运行时绑定。Java编译/Node/Python离线检查DB身份为不适用。真实MySQL8.4.9均为本轮专属标签 `northstar-r3-qa-g2-20261115` 新容器/新卷、动态127.0.0.1端口；identity和卷名见 `database-identities-and-closeout.json`。无个人数据库操作、业务源码修改、自动提交、推送或部署。

## 缺陷、失败尝试与范围限制

未解决产品P0：0；P1：0，仅限本轮已测范围。

保留8次有退出码的失败尝试：Python首次误用脚本发现入口（被沙箱阻止）；分页探针误选已清理的概念夹具；补充Chrome脚本4次错误（Response.status属性、未选择可选任务、报告字段名、错误记录块括号）；音频夹具2次被真实导入器拒绝（source与sourceInventory哈希）。此外保留沙箱拒绝、日志路径适配错误及容器未就绪的驱动日志。均更正测试/夹具后重跑，不用业务改动掩盖失败。

教学测试容器曾被Docker OOM杀死（137）；原卷保留，重启UUID相同，后续补测通过。此事不证明产品容量合格，最终100k/并发门禁仍待R3-REL。隔离容器仅按本轮标签核验后停止，卷未删除；凭据留在私有.local目录，不打包。

没有评量hint按钮UI，因此只签署“服务端可信hint记录→真实评量→报告排除”及实际课文曝光路径；不存在的提示UI不冒充已测试。没有实体麦克风、人工听感、最终容量、完整历史升级/恢复或最终统一签署；本地合成素材仅用于隔离功能测试。浏览器使用 IsolatedTeachingServer 测试时钟，不冒充正式JAR启动验收；JAR/Web哈希另存于r3-browser-result.json。

## 最终统一候选冻结后必须重跑

1. 接收R3-DB正式交付，核验新迁移文件/checksum、历史矩阵和恢复报告；冻结单一worktree、HEAD/dirty完整manifest、JAR SHA、Web BUILD_ID及全新DB身份。当前manifest不得沿用为最终身份。
2. 新迁移涉及attempt_context、attempt_knowledge或索引：重跑QA01–06、QA12–13，全JSON分母/排除项与SQL核对，100k及并发1/2/4/8、503恢复门禁。
3. 新迁移涉及owner/账号/权限/录音：重跑QA08–09、QA12–13、旧录音兼容与完整恢复后的来源权限验证。
4. 新迁移涉及概念来源、卡片/游标/调度：重跑QA09–11，83来源/22卡队列与非空旧句卡逐值比较。
5. 新迁移涉及版本/学习实例/恢复点：重跑QA07–09，V1/V2、非零音频点、断网重放与双标签CAS；执行非空升级、重启与独立恢复后再跑同矩阵。
6. 以上测试均绑定最终源码/正式产物/新DB，补齐本轮条件跳过的资源/历史检查；之后才形成独立 `R3_QA_FINAL_SIGNOFF`。没有最终冻结输入时签署状态保持NOT_SIGNED。

复现入口：交付包 `harness/README.md`、`harness/run.py`、`harness/verify-handoff.py`。先验包，再在新的隔离副本运行；禁止对原dirty树直接执行构建/夹具脚本，禁止复用个人DB。
