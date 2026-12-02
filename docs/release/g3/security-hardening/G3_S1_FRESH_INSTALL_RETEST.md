# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

最终v5安装从0业务表、无history开始，V000+70条冻结teaching路线，71条success。80表、全部147外键零孤儿、V019三索引、触发器和schema由实际安装/完整性检查及恢复逐表比对核验。重复migrate的history和业务值不变。迁移逐文件SHA与history见migration-sha256.json/migration-history.tsv。未加载互斥Account历史路线。

冻结JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`；G2 manifest `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`。Java21实际编译运行迁移runner；冻结生产JAR的HTTP完成注册/A-B隔离、听写幂等、Quiz、作文、合成录音/字节访问/权限、回放人工自评事件、复习、教学测验与五层报告。未到期窗口保持未到期。生产Web/API启动/停止/重启、重新登录和作文读回通过。

Playwright Chrome实际注册、目录、课程、音频playing、暂停、刷新、报告、断网恢复通过，截图output/playwright/g3-s1/lesson.png。没有把合成录音当实体麦克风；Safari/真人听感/物理麦克风仍PENDING。未重建已冻结业务产物，也未机械重复G2 100k容量测试。

