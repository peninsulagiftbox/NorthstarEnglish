#!/usr/bin/env python3
"""Seal a qualified DB delivery, refusing replacement of an existing handoff."""
import hashlib,json,os,shutil,sys,zipfile
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def save(p,obj):p.write_text(json.dumps(obj,ensure_ascii=False,indent=2)+'\n')
run_id=sys.argv[1];evidence=ROOT/'docs/qa/phase10f/r3-db-g2'/run_id
result=json.loads((evidence/'RESULT.json').read_text());assert result['DB_INTEGRATION_READY'] is True
qualification=json.loads((evidence/'QUALIFICATION.json').read_text());assert all(v=='PASS' for v in qualification.values())
state=ROOT/'.local/r3-db-g2'/run_id;args=json.loads((evidence/'arguments.json').read_text())
base=ROOT/'output/handoff/r3-db-to-r3-rel';base.mkdir(parents=True,exist_ok=True)
id='20261115-g2-'+run_id;dest=base/id;dest.mkdir()
shutil.copytree(ROOT/'database',dest/'database')
shutil.copytree(ROOT/'scripts/r3-db-g2',dest/'scripts/r3-db-g2',ignore=shutil.ignore_patterns('__pycache__'))
shutil.copytree(evidence,dest/'evidence/final')
for old in sorted(evidence.parent.iterdir()):
 if old.is_dir() and old.name!=run_id:shutil.copytree(old,dest/'evidence/earlier-failures'/old.name)
shutil.copytree(state/'candidate/apps/api',dest/'candidate-source/apps/api',ignore=shutil.ignore_patterns('target'))
shutil.copytree(state/'candidate/content',dest/'candidate-source/content')
shutil.copytree(state/'candidate/content',dest/'content')
(dest/'fixtures').mkdir();shutil.copytree(Path(args['fixtures']),dest/'fixtures/teaching')
shutil.copy2(args['recording'],dest/'fixtures/synthetic.webm')
shutil.copy2(ROOT/'.local/phase10b2/audio/original-test-tone.mp3',dest/'fixtures/test-tone.mp3')
(dest/'historical-inputs').mkdir();shutil.copy2(args['predecessor'],dest/'historical-inputs/predecessor.jar')
(dest/'build').mkdir();shutil.copy2(state/'candidate/apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar',dest/'build/northstar-api.jar')
for name in ('PHASE_10F_R3_DB_G2.md',):shutil.copy2(ROOT/'docs/progress'/name,dest/name)
source={str(p.relative_to(dest/'candidate-source')):sha(p) for p in sorted((dest/'candidate-source').rglob('*')) if p.is_file()}
save(dest/'SOURCE_MANIFEST.json',source)
contract=dict(status='DB_INTEGRATION_READY',role='R3-DB',handoffId=id,MYSQL_1553_FIXED='PASS',MIGRATION_HISTORY_MATRIX_STATUS='PASS',PERF_INDEX_MIGRATIONS_STATUS='PASS',NONEMPTY_UPGRADE_STATUS='PASS',RESTORE_STATUS='PASS',TARGET_HISTORY_NOT_VERIFIED=True,receiverAcceptance='PENDING_R3_REL_INDEPENDENT_VERIFICATION',g1PerfZipSha256='374817376211ab04ed7d811f05d1f08c5b01af7acba5af910d5b8c9a14db9e19',g1BaseHead='97e49775feba88eaba8d9bd40dd1a000ef8d92f4',candidateJarSha256=sha(dest/'build/northstar-api.jar'),predecessorJarSha256=sha(dest/'historical-inputs/predecessor.jar'),canonicalLocation='database/r3-g2/teaching',accountLocation='database/r3-g2/account',applicationPatch='database/r3-g2/patches/application-dependencies.patch',unsupported=['Unknown or mixed histories','Failed history without verified pre-failure backup','Personal database upgrade not verified'],runtime=dict(java='21.0.12.1',maven='3.9.9',mysql='8.4.9',flyway='12.4.0',mockitoAgent='5.23.0'),qualification=qualification,noCommitPushMergeDeployment=True)
save(dest/'DELIVERY_CONTRACT.json',contract)
(dest/'RECEIVER_COMMANDS.md').write_text('''# R3-REL 独立接收

此目录是 SHA 封存的只读输入，不在此目录重跑会写文件的测试。

1. 校验旁边的 ZIP SHA256SUMS；解包后运行 `python3 scripts/r3-db-g2/verify-package.py .`。核对 DELIVERY_CONTRACT.json、SOURCE_MANIFEST.json 和原始 evidence/final 日志。
2. 两个 Flyway location 只能择一。先从已授权的隔离候选导出 history TSV，运行 `select-history.py history.tsv`；该脚本只校验离线历史签名，不表示个人目标可升级。
3. 要完整重跑，复制此目录到新的可写临时目录（保留本包）；在副本中执行 `chmod -R u+w .` 和 `chmod u+x candidate-source/apps/api/mvnw`，设置项目级 JAVA_HOME 后运行：

```sh
python3 scripts/r3-db-g2/verify.py --java-home "$JAVA_HOME" --candidate "$PWD/candidate-source" --predecessor "$PWD/historical-inputs/predecessor.jar" --fixtures "$PWD/fixtures/teaching" --recording "$PWD/fixtures/synthetic.webm"
```

需要 Docker、Python、Java21、既有离线 Maven 缓存（Wrapper3.9.9、pom中受管依赖及 Mockito5.23.0）；不改变全局版本。脚本新建独立容器/卷、仅绑定环回地址，绝不连接现有个人库。失败日志和 Volume 保留。

R3-REL 应将选定迁移目录整体复制到自己的隔离集成候选，避免重复014；同时应用 application-dependencies.patch 的两处 Schema 依赖（本包 candidate-source 已包含）。root原账号SQL未改。对候选源码重新编译并验证，不将本次 DB 签署当作 RC/G3、容量、浏览器或个人环境部署签署。

接收方需核实所有日志和失败复跑关系，自行重跑后独立签署。R3-DB 未代替 R3-REL 签收，也未发送外部消息、提交、推送、合并或部署。
''')
# Scan exact generated SQL passwords out of every distributable file.
passwords=[p.read_text().strip().split('=',1)[1].encode() for p in (ROOT/'.local/r3-db-g2').glob('*/**/mysql.env')]
for p in dest.rglob('*'):
 if p.is_file():
  raw=p.read_bytes();assert not any(secret in raw for secret in passwords),str(p)
manifest={str(p.relative_to(dest)):sha(p) for p in sorted(dest.rglob('*')) if p.is_file()}
save(dest/'MANIFEST.json',manifest)
archive=base/(id+'.zip')
with zipfile.ZipFile(archive,'x',zipfile.ZIP_DEFLATED,compresslevel=6) as z:
 for p in sorted(dest.rglob('*')):
  if p.is_file():z.write(p,str(p.relative_to(dest)))
seal=dict(directory=str(dest),zip=str(archive),zipSha256=sha(archive),manifestSha256=sha(dest/'MANIFEST.json'),files=len(manifest))
save(base/(id+'-SEAL.json'),seal)
(base/(id+'-SHA256SUMS')).write_text(sha(archive)+'  '+archive.name+'\n'+sha(dest/'MANIFEST.json')+'  '+id+'/MANIFEST.json\n')
for p in sorted(dest.rglob('*'),reverse=True):p.chmod(0o555 if p.is_dir() or os.access(p,os.X_OK) else 0o444)
dest.chmod(0o555);archive.chmod(0o444)
print(json.dumps(seal,indent=2))
