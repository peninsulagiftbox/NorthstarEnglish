# G3_SCOPE_AND_GOALS

日期：2026-11-16（Asia/Shanghai）。范围：G3 准备；未获个人目标读取及部署授权。

最高目标：PERSONAL_BETA_IN_USE。本轮只授权准备，不把 G2 或合成测试等同真实个人使用。

基线：manifest `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

只在 scripts/g3、docs/release/g3、docs/user、docs/progress 新增材料；保留当前 dirty 业务源码。候选使用 G2 独立冻结树，未从当前工作区重新构建或合并业务。

| Gate | 本轮结果 |
| --- | --- |
| G3-01 | 实测系统/端口/资源，长期运行尚待验证 |
| G3-02 | 合成非空备份恢复/重启 PASS；个人目标 NOT_VERIFIED |
| G3-03 | 课程结构技术校验 PASS；真人及权利审核 PENDING；真实 Safari/麦克风 PENDING |
| G3-04 | G3_APPROVAL_BLOCKED_TARGET_HISTORY；同时受内容和真实设备门槛阻断 |
| G3-05 | NOT_EXECUTED，无部署授权 |
| G3-06 | NOT_EXECUTED，无真实学习签署 |

没有读取个人数据库、修改个人媒体、启停个人 API/Web、清理旧容器/卷或安装登录启动项。演练仅启停本轮新建资源，全部卷保留。后续待授权动作见审批单；不扩展业务功能。
