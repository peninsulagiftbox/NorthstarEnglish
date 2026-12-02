# G1-02 构建与测试

接收身份：R3-REL。时间：2026-11-15T19:57:39.622425+08:00（Asia/Shanghai）。Handoff：20261115-g1-02。

ZIP SHA-256：`374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19`。
Manifest SHA-256：`8b739c1cb4f8507beaae8a7a5ebbfea8be68b9e3a61c119686badcce83f8f6ed`。
Base/HEAD：`97e49775feba88eaba8d9bd40dd1a000ef8d92f4`。
原接收树：`/Users/wangshiqi/Project/NorthstarEnglish`（main，dirty，原业务及staged/unstaged不变）。
源码重建树：`/private/tmp/northstar-r3-rel-g1-check-20261115`（detached）。安全集成树：`/private/tmp/northstar-r3-rel-g1-integration-20261115`（detached，未提交）。
证据目录：`r3-rel-g1-02-evidence/`。`source-commands.json`、`integrated-commands.json`记录构建命令/退出码；`isolated-runtime/execution-commands.jsonl`记录数据库/浏览器命令、时间、日志SHA和候选绑定。

运行时：项目私有JDK21.0.12.1、Node22（实测版本见versions.log）、npm10，Wrapper Maven3.9.9；未修改全局版本。离线锁依赖安装 `npm ci --ignore-scripts --offline`，未更改lockfile。

| 验证 | 实际结果 | 证据 |
|---|---|---|
| 两树npm ci、TypeScript、Node测试、生产Web | 退出0；各43项Node通过 | source/integrated-commands.json与日志 |
| 源树Maven package | 退出0；扩大单测首次音频缺失失败，补充资源复跑32项，0错误、4条件跳过 | source-java-test-retry.log |
| 集成树最终Maven package（包含测试） | 退出0；35项，0失败/错误、4条件跳过 | integrated-final-package.log |
| LocalAccessFilter+旧录音专项 | 5项全部执行通过；503、SQL错误分类、账户切换409、context清理、legacy音频回退与scoped优先 | integrated-conflict-tests.log |
| 隔离MySQL8.4.9/API业务 | 14项、0跳过；录音/作文/导出/设置CAS/测验/听写/阅读/恢复点/密码 | isolated-runtime/receiver-targeted-tests-*.log |
| 隔离教学 | 5项、0跳过；真实来源、版本/快照、报告、证据边界与合同 | isolated-runtime/receiver-teaching-tests-*.log |
| 优化报告等价 | 本轮新库30组完整JSON全部相同 | report-equivalence.log、isolated-runtime/*cases.json |
| Python数据传输 | 3项通过 | integrated-python-test.log |
| 恢复脚本账号授权 | 提取执行真实main中grant AST，隔离新探针库运行账号INSERT/UPDATE user_account及INSERT/UPDATE/DELETE auth_session通过 | restore-grant-probe-retry.log |
| Playwright Chrome账号定向 | 注册→应用壳→退出401；B注册→旧头409/当前报告200→A重新登录→退出通过 | browser-account-a/b.log、output/playwright/r3-rel-g1-02/ |
| 原工作树保护 | 原tracked binary diff及所有先存文件SHA保持不变 | original-preservation.json |

两轮数据库分别创建本轮唯一标签 `northstar-r3-rel-g1-02-20261115` 容器与新卷，动态回环端口、server_uuid/标签/端口绑定验证。只在新库执行固定来源迁移，未修改SQL、未访问个人库、未停止已有服务。数据库及探针现场保留；自有临时API/Web与浏览器已正常退出。测试库正常迁移到016.02不代表完整旧历史矩阵或正式迁移交付就绪。

显式Mockito javaagent使用本地5.23.0缓存；未跳过全部测试。最终package仅排除需要DB的IntegrationTest，它们在独立DB分组实际执行。条件跳过的资源/合同项已在相应隔离教学组运行，其他条件资源测试不冒充全覆盖。

保留失败：首次缺音频；沙箱回环/Docker拒绝后授权复跑；浏览器脚本首次把退出按钮写为“退出账户”导致locator超时，实际页面为“退出登录”，修正测试后通过；授权探针首次误定位函数restore（实际main），保留初始空库，改用新空库复跑通过。页面退出后session 401控制台记录是预期鉴权行为，没有据此声称无控制台错误。

未执行：最终统一候选100k并发矩阵、完整恢复升级与所有业务浏览器回归、实体麦克风/设备测试。本轮30组等价是小样本隔离教学库，不是历史96/84组或100k性能复验。当前测试不证明正式RC已满足G3。
