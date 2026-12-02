# R3_REL_G2_QA_INTAKE

R3-REL，2026-11-16T12:08:20.771998+08:00（Asia/Shanghai）。统一候选 manifest SHA256 `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

G2_QA_INTAKE_PASS。QA ZIP固定SHA `760bb60e26d55341aa8aeaa6897ad68e341fd47a6438fb242518ce3b1eac8d60` 匹配；1379条目，1378文件、498候选文件、103条日志SHA逐项核实。审计只读验证器后执行；旧失败尝试完整保留，4项条件跳过不计通过。

498源码输入与现存G1对应文件一致。接收harness、Java测试/合成夹具、Chrome自动化、18断言及分页/账号隔离检查；已在本轮新库重放QA01–13。旧manifest未冒充本轮统一身份。旧Chrome固定时钟范围明确；本轮另执行正式JAR真实系统时钟的Chrome/WebKit、断网/CAS/账号/录音及hint链。
