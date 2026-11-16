# 最终 JAR HTTP 验证

**BLOCKED / NOT RUN**。尚无冻结集成产物。

来源 pom 使用 spring-boot-maven-plugin，正式启动方式为 Java21 `java -jar apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar`，配合隔离数据库和内容/录音目录配置。

来源容量脚本 phase10f-r3-capacity.py 实际 API command 为测试类路径 IsolatedTeachingServer；即使同时记录 JAR SHA，也不能证明 HTTP 请求来自该 JAR。最终必须用真实 JAR 启动后验证报告、Quiz、延迟/迁移、录音、复习、内容发布和数据库恢复。
