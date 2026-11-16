# Phase 10E-R1 真人审校清单

状态：**NOT VERIFIED / pending_review**。未获得真人文本校对、逐句听查或使用权确认；不得发布。

本包仅核验原创 A；未改原始样例。source.reviewedAt 中原有时间是候选记录元数据，reviewer 仍为空，不代表真人审核。

## 材料与哈希

- 包：`sample-a-v1-package`
- 全课 transcript-v1 SHA-256：`39bff4c6c59cbd976cd1206313538f63fd4498defe8eba79d41e277e99e46270`
- 原稿：`human-review/original.txt`；校对候选：`human-review/corrected.txt`；差异：`human-review/text.diff`（当前无差异，仍需校对）。
- 完整来源、音轨实测时长/哈希、逐句结果空模板：`human-review/review-record-template.json`。
- 本机逐句播放器：[打开审校播放器](/Users/wangshiqi/.codex/worktrees/phase10e-r1/NorthstarEnglish/docs/qa/phase10e/human-review/listen-local.html)。音频仍在 `.local/phase10e-r1/samples/a`；已实际解码核对时长，不等于真人听查。

## 使用权确认（由真人填写）

- [ ] 核对原创文本作者及 local_test_only 使用范围。
- [ ] 核对 macOS 系统语音条款与本机非商业个人使用；未获再分发许可，不将音频打包分享。
- [ ] 填写权利证明位置、确认人、真实确认时间及到期条件。
- [ ] 如需公开分发，先另取合法授权并生成新包，不将本清单当授权证明。

## 逐句文本及听查

每句依次核对文本、说话内容、截词/漏词/杂音和起止边界；在 JSON 模板的 textConfirmed/listened/boundaryConfirmed 中填写真实结果，并记录备注。

| 句 | startMs | endMs | 内容 | 人工结果 |
| --- | --- | --- | --- | --- |
| 1 | 0 | 2318 | A small lamp stands beside the window. | 未核验 |
| 2 | 2568 | 4780 | Nora opens the repair room at nine. | 未核验 |
| 3 | 5030 | 7187 | She places a notebook on the table. | 未核验 |
| 4 | 7437 | 9372 | A neighbor brings a broken clock. | 未核验 |
| 5 | 9622 | 11651 | Please put the clock beside the lamp. | 未核验 |
| 6 | 11901 | 13412 | We can look at it together. | 未核验 |
| 7 | 13662 | 15369 | The clock needs a new battery. | 未核验 |
| 8 | 15619 | 18121 | Nora checks the label before she starts. | 未核验 |
| 9 | 18371 | 20305 | Her neighbor holds the small cover. | 未核验 |
| 10 | 20555 | 22411 | They hear a quiet tick at last. | 未核验 |
| 11 | 22661 | 24751 | The neighbor writes the date in the notebook. | 未核验 |
| 12 | 25001 | 27459 | A simple repair can save a useful thing. | 未核验 |

## 审核记录与后续门禁

- reviewer：未填写；reviewedAt：未填写；审核结论：pending_review。
- [ ] 审核人填写真实文本结果、逐句音频结果、权利证明，不由自动化代签。
- [ ] 有修改时保留原稿，递增校对 revision，重新计算 transcript/audio/package/manifest SHA；重新 validate/dry-run。
- [ ] 真实记录齐备后才在隔离环境执行显式发布与 Web 学习验收。
- 本轮仅以 synthetic-NOT-human-review fixture 测试引擎；内容发布 PASS 仍 NOT VERIFIED。
