#!/usr/bin/env python3
"""Freeze the reviewed PERF delivery separately from its inherited prerequisites."""
import hashlib
import json
import os
from pathlib import Path
import shutil
import subprocess
import zipfile

ROOT = Path(__file__).resolve().parents[1]
SOURCE = Path('/Users/wangshiqi/.codex/worktrees/phase10f-r3/NorthstarEnglish')
ID = '20261115-g1-02'
OUT = ROOT / 'output/handoff/r3-perf-to-r3-rel' / ID


def sha(data):
    return hashlib.sha256(data).hexdigest()


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args])


def write(name, data):
    target = OUT / name
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_bytes(data if isinstance(data, bytes) else data.encode())


def main():
    OUT.mkdir(parents=True, exist_ok=False)
    head = git(SOURCE, 'rev-parse', 'HEAD').decode().strip()
    receiver = git(ROOT, 'rev-parse', 'HEAD').decode().strip()
    ancestor = git(ROOT, 'merge-base', head, receiver).decode().strip()
    with zipfile.ZipFile(SOURCE / 'output/review/northstar-r3-perf-sanitized-evidence.zip') as archive:
        names = json.loads(archive.read('SOURCE_SHA256.json'))
        for name in names:
            assert sha((SOURCE / name).read_bytes()) == names[name], name
        for name in archive.namelist():
            if name.startswith('docs/qa/phase10f/') or name == 'docs/progress/PHASE_10F_R3_PERF.md':
                write('evidence/' + name, archive.read(name))
    paths = set(names)
    paths.update(['package-lock.json', '.node-version', '.env.example'])
    paths.update(str(path.relative_to(SOURCE)) for path in (SOURCE / 'content/teaching-v1').rglob('*') if path.is_file())
    perf = {'apps/api/src/main/java/local/northstar/teaching/EvidenceReportController.java',
            'apps/api/src/main/java/local/northstar/teaching/IndependentEvidence.java',
            'apps/api/src/main/java/local/northstar/config/LocalAccessFilter.java',
            'apps/api/src/test/java/local/northstar/config/LocalAccessFilterTest.java'}
    source_dirty = set(git(SOURCE, 'diff', 'HEAD', '--name-only').decode().splitlines())
    receiver_dirty = set(git(ROOT, 'diff', 'HEAD', '--name-only').decode().splitlines())
    overlaps = sorted(source_dirty & receiver_dirty)
    write('audit/overlapping-tracked.json', json.dumps(overlaps, indent=2))
    for label, root in [('source', SOURCE), ('receiver', ROOT)]:
        for name, args in [('status', ['status', '--porcelain=v1', '-uall']), ('staged', ['diff', '--cached', '--name-status']), ('unstaged', ['diff', '--name-status']), ('deletions-renames', ['diff', 'HEAD', '--name-status', '-M'])]:
            write(f'audit/{label}-{name}.txt', git(root, *args))
    rows = []
    changed = {'performance': [], 'prerequisite': []}
    for path in sorted(paths):
        data = (SOURCE / path).read_bytes()
        result = subprocess.run(['git', '-C', str(SOURCE), 'show', f'{head}:{path}'], capture_output=True)
        base = result.stdout if result.returncode == 0 else None
        actual = (ROOT / path).read_bytes() if (ROOT / path).is_file() else None
        group = 'performance' if path in perf or 'phase10f-r3' in path else 'prerequisite'
        conflict = actual is not None and actual != data
        if base != data:
            changed[group].append(path)
            write(('new-files/' if base is None else 'versions/performance/') + path, data)
        if conflict:
            write('versions/receiver/' + path, actual)
            if base is not None:
                write('versions/base/' + path, base)
            write('versions/performance/' + path, data)
        write('source/' + path, data)
        mode = '100755' if os.access(SOURCE / path, os.X_OK) else '100644'
        rows.append(dict(path=path, status='A' if base is None else ('M' if base != data else '='),
                         origin=group, performance_fix=group == 'performance', original_sha256=sha(base) if base is not None else None,
                         delivery_sha256=sha(data), receiver_sha256=sha(actual) if actual is not None else None,
                         conflict_risk=conflict, manual_three_way_merge=conflict, r3_db_coordination='/db/migration/' in path,
                         mode=mode, staged=path in git(SOURCE, 'diff', '--cached', '--name-only').decode().splitlines()))
    for group, selected in changed.items():
        tracked = [path for path in selected if next(row for row in rows if row['path'] == path)['status'] == 'M']
        write(f'patches/{group}-tracked.patch', git(SOURCE, 'diff', '--binary', '--full-index', head, '--', *tracked) if tracked else b'')
    manifest = dict(handoff_id=ID, source_head=head, receiver_head=receiver, common_ancestor=ancestor,
                    source_worktree=str(SOURCE), receiver_worktree=str(ROOT), patch_target=head,
                    files=rows, deletions=[], renames=[], scope='PERF plus explicitly separate inherited build prerequisites; no prerequisite claimed as PERF')
    write('R3_PERF_CHANGE_MANIFEST.json', json.dumps(manifest, indent=2))
    write('CONFLICTS.md', '# 接收冲突清单\n\n历史11项未提供固定路径清单；当前重新计算 tracked 重叠为 '+str(len(overlaps))+' 项（audit/overlapping-tracked.json），源码同名差异 '+str(sum(row['conflict_risk'] for row in rows))+' 项。没有完成三方合并。\n\n'+ '\n'.join(f"- {row['path']}: {row['origin']}; 手工合并={row['manual_three_way_merge']}; DB协调={row['r3_db_coordination']}" for row in rows if row['conflict_risk'])+'\n\n保留接收方账号头、账户切换、录音旧路径、导出教学表及脚本权限；叠加PERF的报告参数顺序与503语义。Base不存在的双方新增文件按add/add处理，不能伪造Base。测试：LocalAccessFilterTest、Web测试；数据库、账号、录音、导出与报告完整回归由统一候选重跑。\n')
    write('R3_PERF_TO_R3_REL_HANDOFF_CONTRACT.md', f'''# R3-PERF → R3-REL G1 合同
交付方 R3-PERF；接收方 R3-REL；唯一版本 {ID}。
Source HEAD {head}；接收HEAD {receiver}；共同祖先 {ancestor}，HEAD相同，工作树不同。
目标补丁基线为干净的 {head}。source/ 是可重建参考快照，performance补丁与prerequisite补丁分离，后者包括继承教学、账号及迁移候选，不代表PERF修改；接收集成需逐项审核，禁止直接覆盖dirty接收方。
G1要求五文件、哈希、安全路径、完整新增文件、root lockfile、明确冲突及独立源码构建。G2依赖DB正式迁移和QA统一候选；G3为正式JAR、容量、恢复和发布门禁，缺旧JAR不单独阻断G1。
禁止个人DB操作、改已执行迁移、自动合并提交推送部署。迁移候选仅供隔离重建，不能直接合入正式DB。
拒收必须指出版本、路径、期望/实际SHA及失败日志；重提用新ID，旧包保留。仅接收方实际签署 R3_PERF_INTAKE_PASS 后可更新接收状态。
''')
    write('R3_PERF_INTEGRATION_DEPENDENCIES.md', '''# 后续集成依赖
实验DDL见 evidence/docs/qa/phase10f/R3_PERF_INDEX_CANDIDATES.sql：
idx_attempt_owner_exercise: exercise_attempt(owner_key,exercise_id)，听写去重覆盖及跳读。
idx_attempt_owner_report: exercise_attempt(owner_key,id,correct)，报告覆盖读取。
idx_context_purpose_baseline: attempt_context(purpose,baseline_attempt_id)，关联复测物化。
收益：报告同库p95 274.173→136.887ms；HTTP四档见TEST_BASELINE。等价索引必须由R3-DB对正式目标 information_schema.statistics 按列顺序、前缀、唯一性确认，当前未在目标DB核验。
正式新增迁移编号尚需R3-DB协调；继承V014/V015/V016仅是源码候选，历史矩阵未关闭，不得覆盖已执行Flyway SQL。禁止R3-REL在个人数据库执行实验DDL。
已测环境：512MiB InnoDB Buffer Pool；Hikari最大连接数4；socket timeout 3秒。批量装载后对exercise_attempt和attempt_context维护ANALYZE TABLE，必须在隔离或经正式授权环境执行。
R3-QA需统一候选重跑F02、跨版本学习、复习、录音、账号与浏览器；这些不能替代G1源码交付责任。
''')
    baseline = (SOURCE / 'docs/qa/phase10f/R3_PERF_BASELINE_REPRODUCTION.md').read_text()
    final = (SOURCE / 'docs/qa/phase10f/R3_PERF_FINAL_ACCEPTANCE.md').read_text()
    write('R3_PERF_TEST_BASELINE.md', '# 历史专项基线\n\n'+baseline+'\n'+final+'\n当前源码候选由R3_PERF_CHANGE_MANIFEST.json绑定。旧62项回归、96组边界和84组混合对账均为历史专项证据，不等于集成验收。R3-REL须在合并后同一候选重跑构建、回归、100k并发1/2/4/8、故障503恢复及浏览器；不得直接运行容量脚本连接个人DB。\n')
    write('R3_PERF_HANDOFF_STATUS.md', '# 状态\n\nPREPARING → READY_FOR_VERIFICATION → SUBMITTED → AWAITING_ACCEPTANCE → INTAKE_PASS / INTAKE_REJECTED。\n当前 PREPARING；验证完成后另写真实事件。INTAKE_PASS仅由接收方签署；当前无接收签署。\n')
    write('BUILD.md', '''# 隔离构建
干净Git worktree使用manifest.patch_target；python3 verify.py --apply /absolute/clean/worktree。此命令拒绝任何dirty工作树及同名新增文件，先验证全部前置条件，再应用tracked二进制补丁和新增文件。不写个人环境或DB。
Node 22 / npm10（package.json与.node-version）；Java21；Maven Wrapper 3.9.9（apps/api/.mvn）。使用项目级PATH/JAVA_HOME，不切全局版本。
npm ci --ignore-scripts
npm run typecheck
npm test
npm run build
cd apps/api && ./mvnw -B -DskipTests package
./mvnw -B -Dtest=LocalAccessFilterTest test
DB环境模板source/.env.example；构建及过滤器单测不启动数据库。集成脚本会创建隔离环境，需接收方先审查其环境与迁移依赖。
''')
    print(OUT)


if __name__ == '__main__':
    main()
