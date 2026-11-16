# 10F-R1 学习证据端到端

## 跨课程迁移

真实隔离 MySQL、Spring HTTP 与本机 Chrome。课程 A（修理室）和课程 B（河边路线指引）使用原创工程素材。共同 Concept `sample-beside-location` 来自两份已声明的概念注册及同一 `next-to` 义项。应用在测试进程内注入 Clock，先完成 A 的五条即时基线，再将时钟推进 24 小时，由浏览器在 B 独立交卷。

| 项 | 实测值 |
| --- | --- |
| 策略及计算时间 | `local_evidence_v1`，`2026-11-14T00:00:00Z`（服务端测试时间） |
| numerator / denominator | 1 / 1 |
| eligibleCount / excludedCount | 1 / 1（响应字段 `evidenceCount`、`exclusionCount`） |
| 合格作答 | `b7cd0b61-b190-4c2f-9bbc-c369fc311bd6`，`teaching-b-v1-transfer-1` |
| 合格即时基线 | `038c6b26-a4e9-447e-9b00-7f6b3b5b5d6e`，`teaching-a-v1-q5` |
| contextGroupId | `repair-room` → `riverside-navigation` |
| 情境键 | `repair-dialogue` → `following-river-footpath-directions` |
| 排除 | `a516147e-0469-46a2-993c-8892c9e39f31`，题目答对但所属 Concept 缺少合格基线 |

浏览器报告显示 1/1，展开后核对证据 ID，原始来源分页跳转 B V1 的测验页。测试回查了 A/B 的 AttemptContext，API 重启后 B V1 统计仍一致。证据位于 `evidence/e2e-chrome/`，截图位于 `output/playwright/phase10f/r1-transfer.png`。

另以真实 HTTP 证明新课版换题 ID 后相同题干及选项仍排除，首次重放同一提交事件不重复计数，已有答案曝光排除。提示使用隔离 SQL 合成可信提示观察，再真实 HTTP 交卷验证排除。正式评量界面当前没有提示交互，真实点击提示全链路未覆盖。容量夹具核对 unknown 排除；保持 24 小时正例由 MySQL 定向集成执行。23h、24h、72h、第 5/7/9 天及窗外由政策单测覆盖，24–72 小时及第 5–9 天端点包含。

剩余覆盖包括完整真实 HTTP 时间边界、所有同组／同情境／只换音频组合、正式自评与客观分母联动、同题多 Concept 的端到端去重。规则测试或合成 SQL 证据按相应层级记录。

## 课版与计划共存

B V1 完成迁移交卷并绑定写作 Revision，保存 V1 续学位置。SQL 回查确认 V1 测验原始得分为 2/2，仍属于 V1；报告资格口径为 1/1。真实发布 CAS 从 V1 切到 V2，重启 API 后 V1 仍为 1/4，旧任务、选择快照和证据关联逐字段相同。V2 使用新实例，必需分母为 3，V2 报告没有混入 V1 的迁移样本或作文。旧课版 URL 仍可访问，续学 checkpoint 逐字段相同。该 checkpoint 是页面/句子位置，未覆盖非零音频播放秒数跨版本发布的完整回归。

独立 Chrome 教学工作台脚本实测双标签页的旧版本 CAS 返回 412，断网保存命令从 IndexedDB 在重连后补发。独立旧 Demo 浏览器脚本实测原有听写、复习和写作路径。跨版本发布夹具尚未覆盖复习记录与非零音频偏移组合。
