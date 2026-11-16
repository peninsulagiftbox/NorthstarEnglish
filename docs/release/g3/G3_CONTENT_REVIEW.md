# G3_CONTENT_REVIEW

日期：2026-11-16（Asia/Shanghai）。范围：首次安装发布候选准备，正式安装授权尚未授予。

CONTENT_LEGALITY: PENDING。真人审核人：未签署；审核时间：未签署。AI不代签，不修改现有pending_review标记。

唯一示范课Demo01 / The Neighborhood Garden，10句原创对话；四册新概念仅catalog_only，未导入教材文本/录音。v2活动版本，lesson SHA256 `2b628a96067bc974bd5e5df96be6f8fab9bfd623306c4a1f4424e8061374a1c0`。本轮validate-content.py技术校验通过：ID/来源句/题目答案键/音频MIME、字节、hash、解码时长；不等于教学正确、听感或权利已获准。

文本来源：原型声明原创，但owner/proofRef仍unknown/null，rightsScope=local_test_only。v1音频生成器/voice未知；v2 edge-tts7.3.1 / Sonia、Ryan生成信息明确，输出权利凭据仍未核实；二者releaseReady=false。此前选择声音的听感偏好不等于完整真人审校。用户持有教材不自动成为项目可分发许可；个人使用与分发分别记录权利范围。本轮不抓取、不上传、不自动生成替代音源。

学习目标（待真人确认）：问候/介绍、辨识花园物品、理解beside方位、使用please礼貌请求及I can表达帮忙。词汇community garden/beside/bench/soil/watering can；讲解为本地预置，写作2–3句，目标please/beside/I can；口语为录音回放/人工自评，无AI/ASR专业评分。

逐句审校：听每个MP3，核对拼写语法、词义和发音、文本/音频一致、无截音、句首/尾时间点。时间为单句本地轴，不能拼成未审整课连续轴。

| 句序 | 完整文本 | 单句时间轴 | 真人结论 |
| --- | --- | --- | --- |
| 1 | Good morning. Is this the community garden? | 0–3408 ms | pending_review |
| 2 | Yes, it is. Are you here to help? | 0–3936 ms | pending_review |
| 3 | I am. My name is Mia. | 0–2616 ms | pending_review |
| 4 | Nice to meet you, Mia. I am Leo. | 0–4200 ms | pending_review |
| 5 | Where should I put these small plants? | 0–2544 ms | pending_review |
| 6 | Please put them beside the blue bench. | 0–2904 ms | pending_review |
| 7 | Do they need water now? | 0–1896 ms | pending_review |
| 8 | Just a little. The soil is still wet. | 0–3936 ms | pending_review |
| 9 | I can bring a watering can. | 0–2232 ms | pending_review |
| 10 | That would be great. Thank you! | 0–3432 ms | pending_review |

标准答案待审：

- `demo-01-v2-quiz-01`：Mia is at a ...；标准答案：community garden
- `demo-01-v2-quiz-02`：Where should the plants go?；标准答案：Beside the blue bench
- `demo-01-v2-quiz-03`：Which is a polite request?；标准答案：Please put them here.
- `demo-01-v2-reading-01`：Where should Mia put the small plants?；标准答案：Next to the blue bench.

写作无唯一标准答案；人工检查任务与来源句05/06/09对应。听写以对应原句为参考。复习需保留错题attempt/lessonId/sentenceId/knowledgePointId/exerciseId来源；浏览、播放、跳过不得算practiced；延迟窗口未到只检查调度，不编造保持成绩。

真人记录表：审核人____；时间____；内容版本/hash____；文本语法____；10段音频逐段听审____；时间点____；题目答案____；内容/音频权利凭据与仅本地/可分发范围____；可否个人Beta使用____；缺陷与复核____。权利不明则继续阻断，不因点选审核通过而忽略凭据。

## 首次学习人工签署清单

当前所有条目均为 pending_review。审核人须实际阅读全文、逐段听10个MP3并核对题目。

| 项目 | 必须填写的证据 | 当前状态 |
| --- | --- | --- |
| 文本与讲解 | 原创作者、来源、允许个人Beta使用范围、语法与中文审校结果 | pending_review |
| v1归档音频 | 引擎/声音/许可凭据，是否仅保留技术归档 | pending_review |
| 活动v2音频 | edge-tts7.3.1 Sonia/Ryan的生成记录与使用权依据，10段逐一听审 | pending_review |
| Quiz及阅读答案 | 逐题核对题干、选项、答案、来源句 | pending_review |
| 写作和听写 | 目标表达、示范范围、参考原句及非唯一答案说明 | pending_review |
| 复习与报告 | 错题来源、人工自评与客观尝试区分，未到期项保持未到期 | pending_review |
| 安装内容范围 | 仅Demo01 v1/v2，活动v2，四册catalog_only | pending_review |

签署人____，日期____，课程SHA256____，文本来源/使用权凭据____，音频来源/使用权凭据____，逐句听审记录____，允许个人Beta使用范围____，问题与复核____。没有签署前，安装入口的已审核Demo确认参数不得使用。现有来源字段及releaseReady=false保留，人工签署另附此表，不由脚本代签。
