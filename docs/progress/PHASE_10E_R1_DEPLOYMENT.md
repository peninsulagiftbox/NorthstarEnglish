# Phase 10E-R1 与听写留白修复：个人站部署记录

日期：2026-11-06（Asia/Shanghai）。本轮用户授权：“将当前版本全部部署一下”，并明确目标“个人使用站（3100）”。结果：**部署 PASS / 听写留白修复 PASS**。此前10E-R1开发验收报告是部署前历史，本文件记录新增部署事实。

## 修改与范围

1. 用户试听选择 `The Neighborhood Garden / demo-01-v2` 语音最自然；保留个人站原有current指针、源音频与哈希，记录为个人语音偏好，不修改授权或样例审校字段。
2. `apps/web/src/app/globals.css`：听写卡片取消统一整屏最小高度，内容自然撑开。1440×900下底部空白245.84px→25px；其他任务保持原布局。
3. `scripts/deploy-phase10e-r1.py`：沿用项目已有部署助手、SQL/媒体备份、恢复副本、逐值对账与受控服务启动流程，支持当前未提交R1候选的逐文件SHA绑定。没有Git提交、推送或合并。
4. UI验收详见 `docs/qa/ui/2026-11-06-dictation-layout.md`。

源码仍在当前独立R1工作区，个人原工作区安装的是构建产物；后续重建应使用R1工作区或本轮release/source中的对应源码，不能把个人原工作区尚未合并的旧源码当成此次发布候选。源码清单位于release.json，构建输入与当前R1源码逐文件一致。

## 实际执行与证据

发布构建：`.local/phase10e-r1-release/20261106T165534/source/`。Java21 package、Node测试43/43、Web生产build、typecheck、lint全部exit0。Maven本次报告61项、39项跳过、0失败/错误，即22项实际执行；数据库集成与事务故障全面回归引用此前同业务源码R1记录，不把本次跳过用例说成通过。

个人站预检：原容器、3308映射、原数据卷、项目身份与server UUID均核对；原API/Web已停止。只恢复原个人容器，未创建/重建个人卷。源Flyway `012.07`，Demo current=`demo-01-v2`。

成功部署批次：`20261106T165534R2`，复用同一已验证构建。完整私有备份：

`.local/phase10e-r1-release/20261106T165534R2/backup/`

包含原库SQL、逐值快照、24个原触发器定义、完整内容/私人录音副本及文件SHA清单。原56张表的全部旧列/旧行和原Flyway历史逐值保留。

独立恢复容器：`northstar-e1-release-20261106t165534r2-fresh`，MySQL回环3380，UUID `513ed69f-d9c1-11f1-9b92-fe9bc9e4bda6`。原快照恢复后逐值一致，24个原触发器恢复；使用候选JAR迁移至013.04并启动读取/停止再对账通过。演练容器已停止，全部卷与失败现场保留。

随后才执行个人库012.07→013.04增量迁移，56→62张表，全部旧数据不变；Demo仍v2，import_entry=0，未导入任何R1合成课程/记录。V001–V013迁移源码未修改。运行账号新增权限仅包含所需概念复习表写入及schema只读，未授予学习账号DDL权限。

旧JAR和Web构建分别保留为本批次私有目录中的 `previous-api.jar`、`previous-web-build/`。安装候选后启动个人API/Web；health、课程、动态测验、报告、概念接口均成功读取，数据库快照与媒体清单保持一致。

## 当前运行身份

| 项目 | 实际值 |
| --- | --- |
| Web | http://127.0.0.1:3100 |
| API | http://127.0.0.1:8085 |
| 数据库 | 原127.0.0.1:3308 / northstar_english |
| Flyway | 013.04 |
| JAR SHA-256 | 50af20803b7b306f3ba0ac46db0af1bf72d3863a2375ab7728a8c6577f00027e |
| Web BUILD_ID | stwMrfvUZKop8XFHnKHfd |
| 默认Demo音频版本 | demo-01-v2 |
| API/Web supervisor PID | 37623 / 37652 |

只读Playwright在1440×900、1280×800、980×900、760×900验证实际部署CSS，空白缩减、无横向溢出；课文Tab高度保留，音频Range206，pageerror=0。拦截API写请求后最终62张个人表与发布后快照完全相同，未制造任何个人学习证据。截图位于 `output/playwright/dictation-layout/`。

命令、退出码、Flyway实际日志、候选清单、恢复及逐值核验：`.local/phase10e-r1-release/evidence/20261106T165534{,R2}/`；最终结果为 `result.json`、`browser-result.json`、`final-readonly-reconcile.json`。所有个人快照、SQL和录音仅在私有.local目录，未加入Git或公开证据包。

## 已发现并处理的问题

首轮隔离恢复门禁拒绝：EXTRA包含DEFAULT_GENERATED的默认时间字段被误当作计算列排除，恢复副本中时间值变为默认值。个人迁移尚未开始，源数据不受影响。部署脚本改为仅排除STORED GENERATED/VIRTUAL GENERATED计算列，新建R2备份和恢复目标后全部旧值一致才继续。首轮失败数据和容器保留，未通过修改审计或时间字段掩盖问题。

## 边界与后续

个人服务保持运行，可直接测试。A/B原样例仍pending_review，工程部署不改变真人内容审校与音频再分发结论；个人站没有导入合成审核fixture。本轮不进入10F。

若需回退，不直接将旧JAR连接已升级数据库；先把本轮备份恢复到全新隔离目标验证。个人库覆盖恢复需另行授权。本轮未覆盖或回写个人备份，未删除已有目录/数据库/卷。

## 同日补充：测试站同步部署

用户随后授权“测试站也部署一下”。已同步至 `http://127.0.0.1:13286`（API18286），批次 `20261106T173622`。沿用独立MySQL49723 / northstar_phase01_test，原有测试数据保留，Flyway仍为013.04。仅停止并重启核对归属的R1测试服务，个人3100/8085持续正常。

后端直接复用个人站已验证JAR，SHA-256同为 `50af20803b7b306f3ba0ac46db0af1bf72d3863a2375ab7728a8c6577f00027e`；前端核对与个人发布源清单完全一致后，按测试API18286重新构建，BUILD_ID为 `r5V2V1yVEYXOnN_qjyWmX`。旧测试JAR与Web构建保留在 `.local/test-release/20261106T173622/`。

实际测试：Web构建exit0、四个端口health正常；测试站四种窗口尺寸的听写底部内边距为25/25/21/21px，无横向溢出；课文Tab仍780px，Demo仍v2，音频Range206，pageerror=0。首次检查在React完成Tab切换前断言，保留失败日志；等待旧面板隐藏后重跑通过。浏览器使用只读API拦截，未提交练习。

结果、日志和截图：`.local/test-release/20261106T173622/{result.json,browser-result.json,browser-check-retry.log}`、`output/playwright/dictation-layout/test-*.png`。状态：**测试站部署 PASS**。两站均保持运行，未提交Git。
