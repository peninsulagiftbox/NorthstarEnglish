# G3-S1 — 首次安装安全整改

2026-11-16，Asia/Shanghai。仅隔离合成资源；没有正式安装、个人数据操作或真人代签。

四角色各自通过Python secrets模块生成32随机字节，每组256位随机值。仅root写入mysql.env；四组值保存于私有credentials.json，目录0700/文件0600。MySQL认证及建号SQL走stdin，Java凭据使用环境变量，密码不进入命令行参数。命令日志逐一脱敏四种秘密；公开配置和摘要不含密码。

root仅实例管理、受控备份和新实例恢复。app沿用G2逐表DML白名单和本库SELECT，无DDL/建用户/GRANT/外库权限。importer沿用内容表INSERT与必要列UPDATE白名单。冻结ContentSeeder的SELECT FOR UPDATE经真实错误证明需要project_identity.project_key的UPDATE，只在初始化期间临时授予，finally撤回；失败日志保留。

migrator仅本schema权限；CREATE/ALTER/DROP/INDEX/REFERENCES/CREATE VIEW仅在受控migrate中临时授予，finally撤回。保留SELECT/DML/SHOW VIEW/TRIGGER供冻结迁移创建的DEFINER触发器执行；不持有全局管理、建用户或授权权限。TRIGGER确可管理本库触发器，因此其凭据必须保持受控，不能交给日常应用。日常Java的Flyway与datasource均使用app，未传root/migrator/importer凭据。

实际四账户各自登录、SHOW GRANTS、app→migrator/root、importer→migrator拒绝、app与importer越权SQL、运行时migrator建表拒绝均通过。逐表快照证明探针前后业务值不变。详情见full-http-results.json与restored-role-results.json。

恢复仅导出应用schema，不恢复mysql系统账号；新实例生成全新四组凭据，原备份私有配置不回灌。原/新UUID和秘密集合均不同，恢复后重复实际认证与拒绝测试。

