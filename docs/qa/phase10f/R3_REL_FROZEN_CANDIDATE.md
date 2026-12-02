# R3-REL 源码冻结状态

**NOT_FROZEN**。G1 未通过，尚无单一集成 worktree 或合法最终迁移清单。不能将来源 HEAD 加 dirty 文件冒充已冻结候选。

现存来源 JAR 与旧性能 identity 一致，只证明该文件存在且哈希匹配；未在接收方从冻结源码重新打包。未生成带有虚假冻结声明的 R3_REL_FROZEN_CANDIDATE_MANIFEST.json。

后续冻结必须包含 tracked/dirty/untracked 文件清单与 SHA、正式迁移 checksum、根 workspace lockfile、Java/Node/Maven 版本、JAR 原件 SHA、Web BUILD_ID 和隔离数据库 UUID。
