# G3_RELEASE_CANDIDATE

日期：2026-11-16（Asia/Shanghai）。范围：G3 准备；未获个人目标读取及部署授权。

G3_RC: BLOCKED。不能签署无条件G3_RC_READY_FOR_APPROVAL。

manifest `ff0c58b8075471ff1f3d288f5224024a23e28925b3a18162490dea060e44a5d9`；JAR `cd2631fccf0e56da55b0ecdbcb23679638a31c0476e7831d419a24e80426ab88`；Web BUILD_ID `aBTmXloOWxhDVxC7oGAjD`。

构建来源是G2冻结工作树，667项完整输入、JAR、Web BUILD_ID及routes-manifest hash本轮重算匹配。没有新构建身份；当前主工作树dirty不能替代该候选。正式Web绑定API51782。G2构建/43测试/完整迁移矩阵/100k性能是先前报告，本轮没有重复编译和全量测试；本轮验证冻结产物实跑、全新DB、非空恢复/重启、内容技术结构及浏览器。

已完成：只读Mac/端口/容器资源审计；源/新卷恢复79表1171单元格；147外键；媒体逐文件hash；最终JAR HTTP写入/幂等及重启。浏览器以browser-result.json实际结果为准。

仍有阻断：个人目标历史/Schema未授权核验；唯一真实升级路线未确定；个人完整备份未授权生成/独立恢复；课程与声音权利/真人审校pending；真实Safari/麦克风待验；长期资源、日常启停入口及Mac重启待绑定真实目标验证。无证据证明当前存在产品P0/P1，但上述是发布阻断，不能称全部风险已关闭。

G3_APPROVAL_BLOCKED_TARGET_HISTORY，并行G3_APPROVAL_BLOCKED_CONTENT_REVIEW及REAL_DEVICE_PENDING。先请求最小只读核验；获得核验授权也不代表批准备份、迁移或部署。
