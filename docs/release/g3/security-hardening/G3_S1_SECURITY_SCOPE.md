# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

独立工作树：`/Users/wangshiqi/.codex/worktrees/g3-s1-security/NorthstarEnglish`。基线HEAD `97e49775feba88eaba8d9bd40dd1a000ef8d92f4`，暂存区为空。原工作树dirty/untracked输入复制后保留，未commit/merge/push。G2候选身份、JAR、Web、教学业务和既有迁移SQL均未修改。底层运维辅助依赖沿用G2，G3对实际调用的比较/FK/恢复/HTTP实现保留本地副本并消除assert；旧共享凭据演练入口已拒绝执行。

最终合成资源 `northstar-g3-install-s1-20261116-v5-source`，MySQL端口53308，Web3100/API51782，数据根 `.local/g3-s1/full-20261116-v5/target`；独立恢复使用新时间戳项目/卷/随机端口。v1–v4现场保留，无清理、清卷、repair、clean或改写迁移。

版本 `G3-S1-20261116.1`；安装器清单规范化SHA256 `d9918827d7d9691ff59f423eb347d83962331a3329b75a393a4b873eab3a4702`。667项冻结源码输入、原JAR SHA和Web BUILD_ID以VERSION及安装接受记录绑定。SHA算法对清单使用排序键、无空白JSON；迁移原始JSON文件SHA单列，二者不能混用。

