from pathlib import Path
import json,hashlib,subprocess
r=Path('/Users/wangshiqi/Project/NorthstarEnglish');p=r/'output/handoff/r3-perf-to-r3-rel/20261115-g1-02';e=r/'docs/qa/phase10f/r3-rel-g1-02-evidence';t=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');m=json.loads((p/'R3_PERF_CHANGE_MANIFEST.json').read_text());lookup={x['path']:x for x in m['files']};paths=set(json.loads((p/'audit/overlapping-tracked.json').read_text()))|{x['path'] for x in json.loads((e/'current-differences.json').read_text())};rows=[]
sha=lambda b:hashlib.sha256(b).hexdigest()
for f in sorted(paths):
 b=subprocess.run(['git','show','HEAD:'+f],cwd=r,capture_output=True);perf=(p/'source'/f).read_bytes();recv=(r/f).read_bytes();final=(t/f).read_bytes();conflict=perf!=recv and b.returncode==0 and recv!=b.stdout and perf!=b.stdout
 resolution='PERF=RECEIVER，原样保留' if perf==recv else ('RECEIVER=Base，接收前置变更' if recv==b.stdout else '来源为接收方改动的增量，保留两者')
 if f=='scripts/data-transfer.py':resolution='合并教学恢复/父链排序与接收方 user_account、auth_session 授权'
 verification='Java编译；隔离录音/导出/报告/测验/恢复点回归' if f.startswith('apps/api') else ('Web typecheck、43测试、生产构建；最终浏览器待QA' if f.startswith('apps/web') else 'Python单测；隔离迁移/授权实跑；完整恢复待G3')
 rows.append(dict(path=f,base=sha(b.stdout) if b.returncode==0 else None,perf=sha(perf),receiver=sha(recv),final=sha(final),ownership=lookup[f]['origin'],conflict=conflict,resolution=resolution,verification=verification))
(e/'conflict-matrix.json').write_text(json.dumps(rows,indent=2,ensure_ascii=False))
lines=['# G1-02 接收方冲突整合记录','', '接收方原文件快照：`/private/tmp/northstar-r3-rel-receiver-snapshot-20261115`。集成树：`'+str(t)+'`。共同Base：97e49775feba88eaba8d9bd40dd1a000ef8d92f4。','',f'21项交集、42项同名差异的并集共{len(rows)}项。10项双方修改，32项接收方=Base，11项交集双方相同。逐项四版本SHA见 `r3-rel-g1-02-evidence/conflict-matrix.json`。','', '| Path | Ownership | Conflict | Resolution | Verification |','|---|---|---|---|---|']
for x in rows:lines.append('| '+x['path']+' | '+x['ownership']+' | '+('双方修改' if x['conflict'] else '无文本冲突')+' | '+x['resolution']+' | '+x['verification']+' |')
lines+=['','逐项对比当前接收方与固定来源字节；不覆盖原dirty树。全新集成树按434项白名单重建，10项双方修改经diff审阅，未使用自动merge成功作为语义证据。','', 'AccountContext/auth目录与来源一致；过滤器保留认证并增加503与账户头409；录音保留owner目录并增加仅legacy旧路径回退；导出增加教学内容表及间接owner过滤；报告修正owner/rowVersion参数次序；StudyController包可见供新版恢复点复用；登录/退出硬导航清除旧账户内存；脚本叠加教学授权并补回来源遗漏的账号恢复授权。','', '原账号V014.01原树不变、快照保留，与来源immutable-account-history归档SHA一致。集成树只加载交付教学014/015与016候选；这不证明任何个人/账号014成功历史可升级。未改写已执行SQL，未运行个人库迁移；正式迁移与三条索引仍归R3-DB。','', '新增文件：109份来源文件均纳入，原文件权限按manifest恢复。原接收业务文件除账号迁移加载位置外均与来源相同或被来源增量保留；原untracked工具/报告仍在原树和完整快照，未误当作性能交付。','', '定向测试结果和未测项见 BUILD_AND_TEST。UI全业务浏览器、完整恢复历史和最终性能容量仍为G2/G3门禁，不包含在此源码接收签署中。']
(r/'docs/qa/phase10f/R3_REL_G1_02_CONFLICT_RESOLUTION.md').write_text('\n'.join(lines)+'\n');print('matrix',len(rows))
