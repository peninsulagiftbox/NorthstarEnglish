# 10F-R2 评量端到端

| 案例 | R2 证据 |
| --- | --- |
| 同概念跨课、不同概念 | Chrome 和真实 HTTP。合格 1/1，另 1 条缺合格概念基线，浏览器证据回链通过 |
| 同概念、相同 contextGroupId | 真实 HTTP，分母 0，`same_context_or_scenario` |
| 改题号并保留题干和选项、重复交卷、答案曝光 | V2 HTTP 验证排除与事件幂等 |
| 只换音频 | 待验证 |
| 提示 | 合成 SQL 观察加真实 HTTP 提交，正式提示交互待验证 |
| 多 Concept 同题 | 真实 HTTP，两个关联概念只计一次 |
| 23、24、72 小时和第 7 天 | 独立数据库副本及注入 Clock，23 小时排除，24 和 72 小时计短窗，第 7 天计长窗，每个副本重启后报告一致 |
| 缺测、旧记录 unknown | 时间窗副本及容量夹具验证，缺测独立计数，unknown 保留 |
| 自评 | 概念卡 good 与过期 CAS 请求经过 HTTP，客观分母不变。easy 组合待验证 |

HTTP 请求体、Attempt、基线与报告明细见 `evidence/r2-window-*.json`、`r2-contexts/result.json`、`r1-negative-result.json`。Chrome 交卷与来源证据见 `r2-chrome/`。HTTP 边界案例的独立浏览器交互尚未跑齐。
