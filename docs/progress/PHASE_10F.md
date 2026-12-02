# Phase 10F 账号注册与学习数据隔离

日期：2026-11-11（Asia/Shanghai）。状态：实现与静态/单元验证完成；独立数据库迁移和真实 HTTP 注册/登录/多账户隔离尚未验证，暂不作为完整验收通过。

## 改动内容

- 新增邮箱+密码注册、登录、会话查询和退出 API。密码使用带随机盐的高强度 PBKDF2 摘要；会话 Cookie 禁止脚本读取并设置 SameSite=Strict；数据库只保存令牌摘要。
- 新增 V014.01：账号与会话表，将原 `local` 学习数据归到固定 legacy 账户；用户学习数据增加 `owner_key`。首次注册认领原本地学习数据，后续账号使用独立 UUID。
- API 请求增加会话认证上下文；学习进度、草稿、作答、收藏、测验、复习、报告、设置、录音与导出路径按当前账号读写。录音按账户目录保存。
- 登录页增加注册表单和本机数据说明；应用页检查会话并提供退出入口。更新运行账号授权、内容播种空库判断和数据传输表清单。

## 涉及文件

`apps/api/src/main/java/local/northstar/auth/`、`AccountContext.java`、`LocalAccessFilter.java`、V014.01 迁移、学习控制器与报告/导出/录音相关代码、`apps/web/src/app/login/page.tsx`、`AppShell.tsx`、登录样式、`scripts/grant-study.py`、`scripts/data-transfer.py`、`scripts/phase10e_environment.py`，以及 `PasswordHasherTest`。

## 验证

| 检查 | 结果 |
| --- | --- |
| Java 21 `mvn -DskipTests compile` | PASS |
| `PasswordHasherTest` | PASS：1 项 |
| Web `npm run typecheck` | PASS |
| Web `npm test` | PASS：43 项 |
| Web `npm run lint` | PASS：0 errors；存在 `KnowledgeConcepts.tsx` 未使用变量 warning |
| Web `npm run build` | PASS |
| `git diff --check` | PASS |
| V014.01 独立 MySQL 迁移、注册/登录 Cookie、退出、跨账户数据隔离 HTTP 回归 | NOT VERIFIED：本轮未能启动/连接独立隔离数据库测试流程；没有对正在运行的个人 API 或其数据库执行迁移 |

## 未解决与下一步

1. 在新建并核验身份的独立 MySQL 实例上运行 V014.01，再用两个注册账户验证旧数据认领、账户 A/B 互不可见、会话过期/退出失效及录音目录隔离。
2. 现有 API 集成测试大多直接访问受保护接口；需为这些测试客户端增加真实注册/登录 Cookie 初始化，再运行相关回归。不能在生产过滤器加入测试绕过。
3. 当前实现不含邮箱验证、找回密码或云同步；本机账户不代表云端部署。

本阶段未达到数据库与 HTTP 验收条件，等待继续验证，不将其报告为完整完成。
