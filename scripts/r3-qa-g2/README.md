# R3-QA G2 reproduction

本包签署的是当前接收候选预检，最终候选未签署。详见 reports/R3_QA_G2_HANDOFF.md。

1. `python3 harness/verify-handoff.py <archive.zip>`；核对外层receipt SHA和内层SHA256SUMS。
2. 把candidate-source解到新的独立目录，勿覆盖任何已有dirty树；设置NORTHSTAR_QA_ROOT指向副本、NORTHSTAR_QA_OUT指向新证据目录、NORTHSTAR_QA_LABEL为本轮唯一新标签。把本包candidate.json/source-manifest.json复制到新证据目录，并按新的源码路径重新生成身份。最终DB集成版必须重新计算manifest，不能复制旧SHA冒充新候选。
3. 本机运行时为项目私有Java21、/opt/homebrew/opt/node@22、Maven Wrapper缓存；版本见versions日志。本机只读素材依赖见fixtures/external-readonly。`phase10f.py`仍通过原项目定位私有JDK及只读合成素材；另机先配置对应路径，不准源入.env或使用个人DB。
4. `python3 harness/run.py build`。检查每条commands.jsonl的退出码；驱动继续收集失败，驱动退出0不表示所有子检查通过。
5. 顺序执行 `run.py group teaching TeachingIntegrationTest,TeachingContractTest,EvidencePolicyTest`；`run.py group core LocalAccessFilterTest,PracticeIntegrationTest,ReportExportIntegrationTest,QuizReportR1IntegrationTest,StudyIntegrationTest,ExerciseIntegrationTest,QuizAtomicIntegrationTest,QuizReviewIntegrationTest,ReadingIntegrationTest,PasswordHasherTest`；`run.py group concept ConceptReviewIntegrationTest`。每组新容器，UUID门禁先于修改；同一副本Maven顺序执行，避免报告目录混写。首次运行所需教学samples和synthetic.webm从fixtures目录放回副本相应.local路径。
6. `run.py browser`，再 `extended.py`、`audio-only.py`、`hint.py`；`policy.py`、`queue.py`使用本轮教学库。queue夹具是一次性追加，不在已执行的库反复插入。browser会动态选择回环端口，用新Chrome CLI session，并只启停自有API/Web。
7. `close-runtime.py`只按本轮标签/UUID停止自有容器，不删卷。失败现场保留；不运行任何clean/drop/repair。

run.py的runtime.py适配器仅修正旧运行器日志必须位于源码树内的路径假设，正式候选源码不改。audio-only变体只调MP3帧global_gain，保留时间/语音/题目/情境；afconvert实际解码与导入器共同验证。版本标识和purpose元数据变化只是为了在新版本运行迁移评量，不能把这些元数据当跨情境证据。

提示UI不存在：hint.py显式写入合成的服务端可信hint观察，再经真实API提交和持久化验证。人工设备和真实提示UI没有自动化证据。
