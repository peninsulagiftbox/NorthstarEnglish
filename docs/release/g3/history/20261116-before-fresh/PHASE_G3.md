# Phase G3 — 个人 Beta 安全部署准备

日期：2026-11-16（Asia/Shanghai）。本轮未获个人目标只读核验或部署授权，最终产品验收未签署。

## 修改与决定

新增 `scripts/g3/{rehearse,browser-smoke,package-evidence}.py`，只复用 G2 冻结产物和已有 R3-DB 工具，不改业务/SQL/现有运行配置。新增 `docs/release/g3/` 14份G3文档、状态与结果JSON，用户指南 `docs/user/NORTHSTAR_PERSONAL_BETA_GUIDE.md`。原dirty改动全部保留，未提交Git，未进入后续阶段。

候选manifest `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。本轮核对667项源码、生产JAR及Web routes hash，未从主工作区构建。

选择待批按需架构：Compose MySQL8.4.9 + 原生Java21 + 生产Next。冻结Web代理API51782；计划Web3100/MySQL3308，最终需按目标审批重查。未安装登录项或个人启停入口。

## 实际验证

- Mac/Docker只读审计：M3/16GiB，Docker约7.75GiB，磁盘约34GiB可用，旧6个MySQL及其他项目服务原样保留。项目Node22.23.2/Java21.0.12.1可用，无全局版本修改。
- `python3 scripts/g3/rehearse.py --candidate <G2冻结树>`：退出0。全新合成源/恢复容器与卷；生产JAR提交听写、写作、合成录音及event幂等；79表1171单元格逐值恢复一致，147外键检查通过；25内容文件/1录音hash一致；DB与API重启后可读。
- `python3 scripts/r3-db-g2/select-history.py <本轮合成history>`：退出0，teaching签名匹配。个人历史仍未核验。
- `python3 scripts/validate-content.py <冻结树>/content/demo-01/v2`：退出0；技术内容结构/音频hash/解码时长通过，不代表真人/合法性通过。
- `python3 scripts/g3/browser-smoke.py --candidate <G2冻结树>`：最终退出0：注册、目录、刷新、断网恢复、退出401通过，详见browser-result.json。失败及复跑均保留，本轮首次精确密码标签定位超时、退出端口TIME_WAIT检查、Playwright相对URL及退出请求缺Content-Type及紧凑JSON结果解析均为测试脚本问题，未修改产品掩盖问题。
- `python3 -m py_compile scripts/g3/*.py`，`git diff --check`；证据包CRC及SHA256SUMS逐项核验。

未重复G2的Java/Maven编译、43项前端测试、100k容量和完整历史矩阵，本轮无产品源码修改。G2结果仅作为已有证据引用。截图：`output/playwright/g3/chrome-courses.png`（仅合成账户）。所有失败原始日志、合成dump和进程资源采样在`.local/g3/`；脱敏包不收集SQL、私人媒体或秘密。

## 验收边界

授权内技术准备与合成恢复已执行；发布仍阻断。目标DB/Schema未核验，不能确定唯一个人路线；个人备份可信性未验证；课程权利/真人审校pending；真实Safari/麦克风未测；Mac重启、长时资源/续航、个人服务单一启停入口未验证。没有新增已确认的产品P0/P1；这些门槛仍阻止发布。

部署执行、真实学习、最终验收文档仅有NOT_EXECUTED及待填字段，无预签PASS。状态以`docs/release/g3/G3_STATUS.json`为准。正式证据包：`output/review/northstar-g3-personal-beta-sanitized-evidence.zip`，附SHA256。

## 下一步

先由用户指定个人目标并单独授予只读身份/history/Schema核验；完成真人内容权利审校和Safari/麦克风验收。目标克隆演练后补齐具体部署审批单，再请求备份/迁移/启停/切换的独立授权；当前不部署。真实用户学习与独立恢复未完成前不得签署PERSONAL_BETA_IN_USE。
