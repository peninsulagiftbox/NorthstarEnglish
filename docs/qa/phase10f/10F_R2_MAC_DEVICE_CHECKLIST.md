# 10F-R2 目标 Mac 手工验收

`REAL_DEVICE_NOT_VERIFIED`。Chrome 合成 MediaStream 已经过真实 MediaRecorder、保存、刷新和回放，媒体 SHA-256 与隔离 MySQL 一致，并关联 OutputSubmission。

1. 记录 macOS、设备型号、浏览器和版本、候选 JAR 与 Web BUILD_ID。
2. 打开回环隔离环境中的跟读任务。拒绝麦克风权限，确认录音清单无新增且仍可写作。
3. 重新授权，选择实体输入设备，说一段经本人同意的测试语句。开始、停止、保存，刷新并回放，记录课版、来源、录音 ID、媒体 SHA 和 OutputSubmission。
4. 在目标 Chrome 和 Safari 核对旧版音轨、离线重连、版本冲突、评量和报告。记录环境、预期、实际、截图及复核人。
5. A/B 人工审校需核对原文、修订、题目、答案、时间轴和使用范围。审校模板及哈希在 `evidence/r2-content-review/`。音频按索引在本机原素材目录查听，待审状态保留。记录 reviewer、reviewedAt 和 revision。

`HUMAN_CONTENT_REVIEW_NOT_VERIFIED`。

Chrome 注入权限拒绝已验证无新增录音且可进入写作。Playwright WebKit 26.4 通过计划、课文、续学、写作、报告和证据来源冒烟。实体 Safari 完整流程待核验。
Firefox Nightly 启动时出现沙箱权限错误并超时，兼容性待验证。
