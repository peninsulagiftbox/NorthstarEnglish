from pathlib import Path,PurePosixPath
import hashlib,json,subprocess,shutil,datetime,zipfile
r=Path('/Users/wangshiqi/Project/NorthstarEnglish');p=r/'output/handoff/r3-perf-to-r3-rel/20261115-g1-02';e=r/'docs/qa/phase10f/r3-rel-g1-02-evidence';s=Path('/private/tmp/northstar-r3-rel-g1-check-20261115');t=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');m=json.loads((p/'R3_PERF_CHANGE_MANIFEST.json').read_text());sha=lambda p:hashlib.sha256(p.read_bytes()).hexdigest();now=datetime.datetime.now(datetime.timezone(datetime.timedelta(hours=8))).isoformat()
with zipfile.ZipFile(p.parent/'northstar-r3-perf-to-rel-handoff-20261115-g1-02.zip') as z:
 canonical=set()
 for member in z.infolist():
  name=member.filename;f=PurePosixPath(name);assert not f.is_absolute() and '..' not in f.parts and '\\' not in name and ':' not in name and '\0' not in name
  assert str(f)==name and name not in canonical;canonical.add(name);assert (member.external_attr>>16)&0o170000!=0o120000
 assert len(canonical)==3068
assert all(sha(s/x['path'])==x['delivery_sha256'] for x in m['files'])
for patch in ['prerequisite','performance']:
 a=subprocess.run(['git','-C',str(s),'apply','--reverse','--check',str(p/'patches'/f'{patch}-tracked.patch')],capture_output=True,text=True);assert a.returncode==0;(e/f'reverse-check-{patch}.log').write_text('exit_code=0\n'+a.stdout+a.stderr)
assert not subprocess.check_output(['git','-C',str(s),'ls-files','--deleted'])
assert subprocess.check_output(['git','-C',str(r),'diff','--binary'])==(e/'unstaged.txt').read_bytes()
assert subprocess.check_output(['git','-C',str(r),'diff','--cached','--binary'])==(e/'staged.txt').read_bytes()
for x in json.loads((e/'receiver-files.json').read_text()):assert sha(r/x['path'])==x['sha256'],x['path']
(e/'original-preservation.json').write_text(json.dumps({'at':now,'tracked_diff_unchanged':True,'staged_diff_unchanged':True,'preexisting_files_hash_unchanged':True},indent=2))
# Persist executable evidence without DB credentials.
for name in ['build','integrate','conflict-record','db-check','teaching-check','browser-runtime','browser-command','grant-probe']:
 f=Path('/private/tmp/r3-rel-'+name+'.py');shutil.copyfile(f,e/f.name)
for f in Path('/private/tmp').glob('r3-rel-account-*.js'):shutil.copyfile(f,e/f.name)
shutil.copytree(t/'docs/qa/phase10f/r3-evidence',e/'isolated-runtime',dirs_exist_ok=True)
shutil.copytree(t/'output/playwright',r/'output/playwright/r3-rel-g1-02',dirs_exist_ok=True)
shutil.copytree(t/'.playwright-cli',e/'browser-cli',dirs_exist_ok=True)
for f in ['scripts/data-transfer.py','apps/api/src/test/java/local/northstar/config/LocalAccessFilterTest.java','apps/api/src/test/java/local/northstar/practice/RecordingLegacyPathTest.java']:
 dst=e/'integration-overrides'/f;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(t/f,dst)
(e/'integration-tracked.patch').write_bytes(subprocess.check_output(['git','-C',str(t),'diff','--binary']))
(e/'integration-status.txt').write_bytes(subprocess.check_output(['git','-C',str(t),'status','--porcelain=v1','-uall']))
inputs={}
files=subprocess.check_output(['git','-C',str(t),'ls-files','--cached','--others','--exclude-standard','-z']).decode().split('\0')
for f in filter(None,files):
 if f.startswith(('apps/','scripts/','infra/','content/')) or f in ['package.json','package-lock.json','.node-version','.env.example']:
  q=t/f
  if q.is_file():inputs[f]={'sha256':sha(q),'mode':oct(q.stat().st_mode&0o777)}
raw=json.dumps(inputs,sort_keys=True,indent=2).encode();(e/'integrated-source-manifest.json').write_bytes(raw)
artifacts={k:{'path':str(v/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'sha256':sha(v/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar'),'web_build_id':(v/'apps/web/.next/BUILD_ID').read_text().strip()} for k,v in [('source',s),('integrated',t)]}
artifacts['integrated_source_manifest_sha256']=hashlib.sha256(raw).hexdigest();artifacts['at']=now;(e/'artifacts.json').write_text(json.dumps(artifacts,indent=2))
for label,root in [('source',s),('integrated',t)]:
 dst=e/(label+'-surefire');shutil.copytree(root/'apps/api/target/surefire-reports',dst,dirs_exist_ok=True)
# Dependency documents remain read-only inputs, not current release approvals.
for name in ['R3_MIGRATION_RECONCILIATION.md','R3_MIGRATION_ROOT_CAUSE.md','R3_FLYWAY_FAILURE_RECOVERY.md']:
 src=Path('/Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish/docs/qa/phase10f')/name;shutil.copyfile(src,e/('dependency-'+name))
base=f'''接收身份：R3-REL。时间：{now}（Asia/Shanghai）。Handoff：20261115-g1-02。

ZIP SHA-256：`374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19`。
Manifest SHA-256：`8b739c1cb4f8507beaae8a7a5ebbfea8be68b9e3a61c119686badcce83f8f6ed`。
Base/HEAD：`97e49775feba88eaba8d9bd40dd1a000ef8d92f4`。
原接收树：`{r}`（main，dirty，原业务及staged/unstaged不变）。
源码重建树：`{s}`（detached）。安全集成树：`{t}`（detached，未提交）。
证据目录：`r3-rel-g1-02-evidence/`。`source-commands.json`、`integrated-commands.json`记录构建命令/退出码；`isolated-runtime/execution-commands.jsonl`记录数据库/浏览器命令、时间、日志SHA和候选绑定。
'''
def report(name,text):
 dest=r/'docs/qa/phase10f'/name
 assert not dest.exists(),str(dest)
 dest.write_text(text)
report('R3_REL_G1_02_INTAKE.md','# G1-02 独立接收核验\n\n'+base+'''
状态：HANDOFF_INTEGRITY_PASS。

实际 shasum 输出见 fixed-sha256.txt。先审阅仓库与包内verify.py，再独立执行ZIP与目录核验（各退出0）；包内3068成员，3067/3067内层文件SHA，434/434源码SHA，109/109新增文件，五份正式合同及根package-lock存在。核查ZIP绝对/穿越/反斜杠/冒号/符号链接/规范化重复路径；Manifest路径和权限白名单通过。无删除/重命名，新增文件模式按manifest保留。脚本仅向显式指定、HEAD匹配且干净的工作树写补丁/新增文件；不执行包内其他脚本或连接数据库。

先保存原树staged/unstaged/untracked与逐文件SHA。原树没有apply、reset、clean或覆盖；首次worktree命令被文件系统沙箱拒绝，按已授权范围取得工具自动审核后成功创建，未绕过Git对象身份。固定Base存在。后续验证代码见保存的r3-rel-*.py，所有失败日志保留。
''')
report('R3_REL_G1_02_REBUILD.md','# G1-02 干净源码重建\n\n'+base+'''
状态：SOURCE_BASELINE_REBUILD_PASS。

实际执行：
```sh
git worktree add --detach /private/tmp/northstar-r3-rel-g1-check-20261115 97e49775feba88eaba8d9bd40dd1a000ef8d92f4
python3 scripts/verify-r3-perf-g1.py output/handoff/r3-perf-to-r3-rel/20261115-g1-02 --apply /private/tmp/northstar-r3-rel-g1-check-20261115
```
退出0；apply.log记录 SOURCE_BASELINE_APPLY_PASS 434 / SHA_PASS 3067。前置tracked→性能tracked→新增文件顺序按合同执行。重建后434份文件重新hash全部一致；两个补丁reverse --check均退出0，未执行反向修改；无意外删除。

Node22/npm10离线npm ci、typecheck、43项测试、Web生产构建通过；Java21/Maven3.9.9 package和单测通过。首次扩大Java单测因缺少Git忽略的音频失败，未改变固定候选源码；仅从本机既有content补充20份缺失冻结音频（路径与SHA见supplemental-content.json），真实ContentPackage校验和测试复跑通过。来源声明的历史结果不计入本次PASS。

构建产物路径及真实JAR SHA见artifacts.json；这些为本轮独立重建产物，不要求等于交付方旧JAR。源树PASS与接收方合并PASS分别签署。
''')
report('R3_REL_G1_02_BUILD_AND_TEST.md','# G1-02 构建与测试\n\n'+base+'''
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
''')
report('R3_REL_G1_02_FINAL_ACCEPTANCE.md','# G1-02 正式接收签署\n\n'+base+f'''
R3-REL基于本轮独立执行证据签署：**R3_PERF_INTAKE_PASS**。

- HANDOFF_INTEGRITY_PASS：固定ZIP/Manifest匹配、3067内层文件与434源码匹配。
- SOURCE_BASELINE_REBUILD_PASS：精确Base正向应用、434一致、反向检查、Java/Web构建与测试通过。
- R3_RECEIVER_INTEGRATION_PASS / RECEIVER_BASELINE_INTAKE_PASS：21交集、42差异逐项核对（53项并集，10双方修改）；账号、录音、导出有效逻辑保留，来源恢复脚本账号授权遗漏已补回并验证；无未解决G1代码冲突。

安全集成候选位于 `{t}`。未commit/merge/push/部署，原dirty树不变；这是正式源码接收签署，不是正式个人DB升级或最终发布签署。候选构建输入manifest SHA：`{artifacts['integrated_source_manifest_sha256']}`；集成JAR SHA：`{artifacts['integrated']['sha256']}`。固定来源434份重建一致；集成版本显式修改2份来源文件（恢复授权、过滤器新增测试）并新增1份旧录音测试，已独立冻结，不能谎称合成候选仍434份全等于来源。

G1_PASS / G2_MIGRATION_BLOCKED；RC_BLOCKED。R3-DB报告仍执行中：完整非空历史矩阵、账号014成功路线、正式三索引迁移与索引等价检查未闭环。R3-QA未交付绑定本次冻结源码/构建的正式回归签署。旧R2报告与R3-PERF历史容量均不能替代。

下一步可直接用此集成树接收DB/QA固定交付；先核验不可变SQL、支持/拒绝路线及SHA，再只在新隔离目标验迁移、非空升级与恢复。G2未满足，不执行冒充G3的最终容量/发布验收。全部原始命令、退出码、SHA、失败及复跑日志保留；旧拒收报告未覆盖。
''')
report('R3_REL_G1_G2_G3_STATUS.md','# R3-REL G1/G2/G3状态\n\n'+base+'''
| 门禁 | 状态 | 依据/缺口 |
|---|---|---|
| HANDOFF_INTEGRITY | PASS | 固定G1-02 SHA与完整性本轮验证 |
| SOURCE_REBUILD | PASS | 精确基线434重建、Node22/Java21构建 |
| RECEIVER_INTEGRATION | PASS | 21/42逐项整合、53项并集、新树实际业务/报告/浏览器回归 |
| G1_INTAKE | PASS | R3-REL签署R3_PERF_INTAKE_PASS |
| G2_INTEGRATION | BLOCKED | R3-DB正式迁移/历史矩阵与R3-QA统一候选签署缺失 |
| G3_RELEASE_CANDIDATE | BLOCKED | 不能签署RC_READY_FOR_APPROVAL |

已读取R3-DB实际位置 `/Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish/docs/qa/phase10f/` 的三份迁移报告，均为执行中；1553局部恢复证据存在，但尚不覆盖非空Attempt、录音、Revision、概念卡/教学计划组合及完整A/B/C/D路线。账号014成功路线明确拒绝自动升级。三索引仍为实验DDL，没有正式编号/目标等价去重签署。不自行改历史SQL或补造DB交付。

QA已知工作区：`/Users/wangshiqi/.codex/worktrees/phase10f-r2/NorthstarEnglish`（只有旧R2报告，明确多BUILD_ID不能作为统一RC）；R1与learning-loop工作区也存在。未找到正式绑定本次候选的R3-QA交付。App聊天列表当前为空，无法据会话声明补造QA位置/签名；未向其他会话发消息。

G2最小可推进项：接收R3-DB正式SQL/hash/历史矩阵/恢复报告；确认三索引无重复；R3-QA对本轮候选F02、跨版本学习/复习、多课程/非零偏移、账号与录音正式回归。G1不会因此撤回。

G3待G2完成：冻结单一源码，重建正式JAR/Web；以该JAR启动真实API；100k并发1/2/4/8、五层报告统计等价、503故障恢复、安全门禁、非空数据库升级、独立恢复、旧历史逐值不变及完整必要业务回归；再签RC_READY_FOR_APPROVAL。当前JAR与浏览器冒烟仅作为G1接收证据，不能替代这些门禁。未部署或操作个人库。
''')
report('..'+'/..'+'/progress/PHASE_10F_R3_REL_G1_02.md','# Phase10F R3-REL G1-02\n\n'+base+'''
结果：R3_PERF_INTAKE_PASS；G2_MIGRATION_BLOCKED；RC_BLOCKED。新增G1-02六份报告、接收前基线、G1/G2/G3状态表与r3-rel-g1-02-evidence原始日志。业务修改仅在独立集成树：恢复账号权限、过滤器两项新测试、旧录音测试；原dirty业务文件/迁移不变。21交集、42差异、53项并集逐项核对，源码434完整重建。

验证：两树Node22 ci/typecheck/43测试/Web build；Java21 package；源树单测32（4条件跳过）、集成最终35（4条件跳过）；隔离API14、教学5；报告JSON等价30；账号/旧录音专项5；Python3项；真实Chrome注册/切换/登录/退出。所有命令/退出码和失败复跑日志见qa报告。截图位于output/playwright/r3-rel-g1-02。未运行最终100k/完整恢复/实体设备验收。

下一步依赖：R3-DB完整正式迁移/历史矩阵、R3-QA绑定统一候选签署；G2未齐，不伪造G3。未commit/merge/push/部署，不停止个人服务，不改个人数据库。
''')
print(json.dumps(artifacts,indent=2))
