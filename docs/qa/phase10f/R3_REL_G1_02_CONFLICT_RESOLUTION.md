# G1-02 接收方冲突整合记录

接收方原文件快照：`/private/tmp/northstar-r3-rel-receiver-snapshot-20261115`。集成树：`/private/tmp/northstar-r3-rel-g1-integration-20261115`。共同Base：97e49775feba88eaba8d9bd40dd1a000ef8d92f4。

21项交集、42项同名差异的并集共53项。10项双方修改，32项接收方=Base，11项交集双方相同。逐项四版本SHA见 `r3-rel-g1-02-evidence/conflict-matrix.json`。

| Path | Ownership | Conflict | Resolution | Verification |
|---|---|---|---|---|
| apps/api/src/main/java/local/northstar/catalog/CatalogController.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/catalog/CatalogReader.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/catalog/ContentImport.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/catalog/ContentImportCli.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/catalog/ContentPublication.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/catalog/ContentSeeder.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/catalog/CoreContent.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/common/ApiProblems.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/config/LocalAccessFilter.java | performance | 双方修改 | 来源为接收方改动的增量，保留两者 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/exercise/ConceptReviewController.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/exercise/ExerciseController.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/exercise/QuizReviewController.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/exportimport/ExportController.java | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/health/HealthController.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/knowledge/ConceptReviewSources.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/knowledge/KnowledgeController.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/practice/PracticeCommands.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/practice/RecordingController.java | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/practice/WritingController.java | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/report/ReportController.java | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/main/java/local/northstar/study/StudyController.java | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/DatabaseIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/catalog/AudioIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/catalog/CatalogIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/catalog/ContentImportIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/catalog/ContentImportRecoveryIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/catalog/ContentPublicationIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/catalog/MultiCourseIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/exercise/ExerciseIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/exercise/QuizAtomicIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/exercise/QuizReviewIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/exercise/QuizScaleIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/exercise/ReadingIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/knowledge/ConceptReviewIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/knowledge/KnowledgeSourcesIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/practice/PracticeIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/report/QuizReportR1IntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/report/ReportExportIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/api/src/test/java/local/northstar/study/StudyIntegrationTest.java | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Java编译；隔离录音/导出/报告/测验/恢复点回归 |
| apps/web/src/app/globals.css | prerequisite | 无文本冲突 | PERF=RECEIVER，原样保留 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/app/login/page.tsx | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/components/CatalogPages.tsx | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/components/LearningReport.tsx | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/components/exercises/DictationEditor.tsx | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/components/lesson/LessonWorkspace.tsx | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/components/shell/AppShell.tsx | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/lib/api/catalog.ts | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/lib/persistence/db.ts | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| apps/web/src/lib/state/LessonProvider.tsx | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Web typecheck、43测试、生产构建；最终浏览器待QA |
| scripts/data-transfer.py | prerequisite | 双方修改 | 合并教学恢复/父链排序与接收方 user_account、auth_session 授权 | Python单测；隔离迁移/授权实跑；完整恢复待G3 |
| scripts/grant-study.py | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Python单测；隔离迁移/授权实跑；完整恢复待G3 |
| scripts/northstar-content.py | prerequisite | 无文本冲突 | RECEIVER=Base，接收前置变更 | Python单测；隔离迁移/授权实跑；完整恢复待G3 |
| scripts/phase10e_environment.py | prerequisite | 双方修改 | 来源为接收方改动的增量，保留两者 | Python单测；隔离迁移/授权实跑；完整恢复待G3 |

逐项对比当前接收方与固定来源字节；不覆盖原dirty树。全新集成树按434项白名单重建，10项双方修改经diff审阅，未使用自动merge成功作为语义证据。

AccountContext/auth目录与来源一致；过滤器保留认证并增加503与账户头409；录音保留owner目录并增加仅legacy旧路径回退；导出增加教学内容表及间接owner过滤；报告修正owner/rowVersion参数次序；StudyController包可见供新版恢复点复用；登录/退出硬导航清除旧账户内存；脚本叠加教学授权并补回来源遗漏的账号恢复授权。

原账号V014.01原树不变、快照保留，与来源immutable-account-history归档SHA一致。集成树只加载交付教学014/015与016候选；这不证明任何个人/账号014成功历史可升级。未改写已执行SQL，未运行个人库迁移；正式迁移与三条索引仍归R3-DB。

新增文件：109份来源文件均纳入，原文件权限按manifest恢复。原接收业务文件除账号迁移加载位置外均与来源相同或被来源增量保留；原untracked工具/报告仍在原树和完整快照，未误当作性能交付。

定向测试结果和未测项见 BUILD_AND_TEST。UI全业务浏览器、完整恢复历史和最终性能容量仍为G2/G3门禁，不包含在此源码接收签署中。
