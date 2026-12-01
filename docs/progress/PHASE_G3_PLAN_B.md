# G3 个人 Beta · 方案 B

2026-12-01，Asia/Shanghai。候选源码为 `4c345604c82e2978472996fca5ea9289faa317a5`，基线集成提交为 `83c8ed7`。实施分支为 `codex/northstar-beta-plan-b`。本阶段使用合成测试账户和独立 Docker 资源。

## 交付内容

- 将冻结 G3 对应的账号、教学、内容和 S1 运维实现纳入 Git。保留 `main` 已有的布局改动，首次安装迁移沿用冻结字节。使用仓库内唯一的教学 SQL 路线，安装参数从当前检出读取。
- 浏览器按账号保存草稿、录音缓冲、答案暴露状态和待提交操作。发送待提交记录前检查账号归属。旧无归属数据保留，首个本机账号可从设置页下载并人工核对。会话检查区分网络故障和未登录，退出失败在原页反馈。
- 个人学习 JSON 使用明确的表与归属规则。测验和知识点快照按父记录账号过滤。完整备份和独立恢复使用同一套 G3 运维入口。沿用逐版本续学记录修正报告的已浏览状态。

涉及 `apps/web/src/lib/persistence/`、`AppShell.tsx`、`DataTransferPanel.tsx`、`ExportController.java`、`ReportController.java`、`apps/api/src/main/resources/db/migration/`、`scripts/g3/`、`scripts/r3-db-g2/`。构建与操作步骤见 `docs/user/PERSONAL_BETA.md`。

## 实际验证

| 检查 | 结果 |
|---|---|
| 干净检出执行 `python3 scripts/g3/candidate.py --offline ...` | Java 21/API JAR、Node 22/Next 生产构建通过。286 项源码的清单、代理路由以及 71 条迁移清单与已安装候选一致。重新构建会生成自己的 JAR 摘要和 Web BUILD_ID。 |
| `npm run typecheck`、`npm test`、直接运行 ESLint | 类型检查、43 项测试通过。ESLint 0 错误，仍有 `KnowledgeConcepts.tsx` 的一条未使用变量警告。 |
| Java 21 `mvn -o ... test`，显式加载 Mockito agent | 31 项通过、41 项跳过。数据库与浏览器场景通过下方独立流程覆盖。 |
| `scripts/g3/operations-rehearsal.py --install ...` · MySQL 8.4.9 | 空库安装及 `019.03`、真实注册、写作、听写、测验、录音、双账户隔离导出及预检通过。会话切换后旧页的写请求返回 409。 |
| G3 启停、备份和独立恢复 | 79 张业务表、1,648 个单元格逐值一致，迁移历史和媒体摘要一致。用恢复实例重新登录读回写作版本、听写进度与录音字节。 |
| Playwright CLI · Chrome 同浏览器双账号 | 登录切换、无归属旧稿不加载、草稿与待提交隔离、返回原账号重试、录音缓冲隔离和退出失败提示全部通过。录音缓冲使用合成测试数据。 |
| Demo 01 校验、Python 编译、`.command` 语法 | 通过。两份冻结 SQL 原有的末尾空行按原字节保留，排除此项后差异空白检查通过。 |

首轮 Compose 因本机 Docker 自动地址池耗尽失败。后续通过独立未占用网段重跑。第二轮知识点快照检查缺少练习关联，补入隔离合成夹具后在新库完整重跑。原始日志、备份和运行身份均保留在隔离演练目录。浏览器回归脚本是 `qa/g3-plan-b/browser-account-isolation.js`，截图位于主工作区 `output/playwright/northstar-beta-plan-b/account-buffer.png`。已停止本次演练的服务，保留独立测试卷。

## 发布前待确认

正式部署和真实个人数据迁移未执行。Demo 01 内容和音频使用权待真人审校，Safari 实体播放与麦克风待人工验证。完整历史数据库集成套件、旧版升级、旧录音迁移和长时运行仍需各自的验收。
