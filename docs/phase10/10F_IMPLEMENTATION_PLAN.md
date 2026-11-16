# Phase 10F 实施计划

2026-11-11。授权：用户提供的10F正式开发指令，连续实施10F-1至10F-6，不修改个人环境。

## 基线

- 独立工作区：`/Users/wangshiqi/.codex/worktrees/phase10f-learning-loop/NorthstarEnglish`，基底HEAD `97e49775feba88eaba8d9bd40dd1a000ef8d92f4`。原主目录账号分支未提交修改完整保留，不纳入10F；其V014.01与本候选不可直接合并。
- R1候选来自独立phase10e-r1工作区，22个整改源文件逐项校验r1-changes.json的afterSha256后复制；保留R1共享事务与CLI planHash契约。后续运行自己的回归，不借用历史PASS。
- 10D-R7最新补记为READY/GO TO 10E；实体麦克风未验证。10E-R1工程PASS，原创A/B真人审校NOT VERIFIED。
- 最高源迁移V013.04；新增V014/V015只用于本隔离候选。个人Flyway history与数据不读取，不冒充已核实个人环境checksum。
- Node22.23.2可用；Java21采用项目现有独立JDK，不使用java_home误选的Java24；Docker沙箱访问需提升执行权限。

## 设计与执行顺序

1. teaching-v1在core-v1之上扩展，新版本发布；校验目标、来源、依赖DAG、反馈与延迟规则，导入同一事务生成内容投影。
2. 最小关系模型：计划/步骤/任务/依赖、实例快照、任务进度、真实来源证据；服务端幂等与CAS。不扩建工作流引擎。
3. 复用WritingRevision/RecordingObservation，追加输出提交和人工评阅，不合成成绩。
4. 可注入Clock的local_evidence_v1，历史曝光unknown，独立样本必须有服务端上下文；时间窗口与情境变化分别校验。
5. 五层可复算报告、原始证据钻取，按版本恢复点与旧最近恢复兼容；六Tab保持。
6. F01–F06与B–E定向回归，独立MySQL的空库/非空升级/负例/恢复，浏览器、性能30次暖请求、白名单脱敏包。

## 不变边界

不更改V001–V013，不改写旧payload/hash，不自动迁移/部署个人环境，不自动提交合并推送。未审核内容保持待审；虚拟麦克风不代替真人设备；缺少验收证据逐项标NOT VERIFIED，核心恢复未过即NO-GO。
