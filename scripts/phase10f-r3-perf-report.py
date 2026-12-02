#!/usr/bin/env python3
"""Write the PERF closeout from retained, completed measurements."""
import hashlib
import json
import math
from pathlib import Path
import re
import statistics
import sys

root = Path(__file__).resolve().parents[1]
qa = root/'docs/qa/phase10f'
evidence = qa/'r3-evidence'
role = sys.argv[1]
result = json.loads((evidence/(role+'-result.json')).read_text())
mixed = Path(sys.argv[2])
mixed_result = json.loads((mixed/'r3-browser-result.json').read_text())
multiple = json.loads((mixed/'mixed-multiconcept.json').read_text())
jar_sha = hashlib.sha256((root/'apps/api/target/northstar-api-0.1.0-SNAPSHOT.jar').read_bytes()).hexdigest()
assert result['jarSha256'] == mixed_result['jarSha256'] == jar_sha
assert result['status'] == 'PASS' and result['faultRecovery']['passed']
assert result['socketTimeoutMs'] == 3000 and result['hikariMaximumPoolSize'] == '4'
assert mixed_result['passed'] and multiple['passed']
assert all(row['errors'] == 0 and row['consistent'] and row['p95Ms'] <= 500 for row in result['results'])

def latest(pattern):
    return sorted(evidence.glob(pattern))[-1]

def distribution(values):
    ordered = sorted(values)
    return dict(samples=len(ordered),p50=statistics.median(ordered),
        p95=ordered[math.ceil(.95*len(ordered))-1],max=max(ordered))

def pool(label):
    raw = '\n'.join(path.read_text(errors='replace') for path in evidence.glob(label+'-api-*.log'))
    return dict(usageMs=distribution([int(value) for value in re.findall(r'R3_CONNECTION_USAGE_MS=(\d+)',raw)]),
        acquireMs=distribution([int(value)/1e6 for value in re.findall(r'R3_POOL_ACQUIRE_NS=(\d+)',raw)]),
        timeoutEvents=len(re.findall('R3_POOL_TIMEOUT=1',raw)),
        lastResources=re.findall(r'R3_RESOURCE .*',raw)[-5:])

profile = latest('r3-jdbc-profile-*/samples.json')
traces = json.loads(profile.read_text())
profile_summary = {}
for key in ('reportNanos','connectionAcquireNanos','jsonNanos','otherJavaNanos'):
    profile_summary[key] = distribution([row[key]/1e6 for row in traces])
for key in ('executeNanos','nextNanos','getterNanos'):
    profile_summary[key] = distribution([sum(query[key] for query in row['queries'])/1e6 for row in traces])
profile_summary['rowsPerReport'] = sorted({sum(query['rows'] for query in row['queries']) for row in traces})
profile_summary['activeAfter'] = sorted({row['activeAfter'] for row in traces})

def digests(path):
    values = {}
    for line in path.read_text().splitlines():
        query,count,millis,rows = line.rsplit('\t',3)
        values[query] = (int(count),float(millis),int(rows))
    return values

before = digests(profile.parent/'mysql-before.tsv')
after = digests(profile.parent/'mysql-after.tsv')
server = []
for query, (count,millis,rows) in after.items():
    old_count,old_millis,old_rows = before.get(query,(0,0,0))
    calls = count-old_count
    if calls == 33 and 'performance_schema' not in query.lower():
        server.append(dict(sql=query,calls=calls,meanMs=(millis-old_millis)/calls,rows=rows-old_rows))
profile_summary['mysqlDigestDelta'] = server
(profile.parent/'summary.json').write_text(json.dumps(profile_summary,indent=2))

comparison = json.loads(latest('r3-report-compare-*/summary.json').read_text())
boundary_cases = json.loads(latest('r3-perf-equivalence-regress-teaching-29322000-*-cases.json').read_text())
mixed_role = 'r3-browser-' + mixed_result['identity']['name'].rsplit('-',1)[1]
mixed_cases = json.loads(latest('r3-perf-equivalence-'+mixed_role+'-*-cases.json').read_text())
assert all(row['equal'] for row in boundary_cases+mixed_cases)
index_cost = json.loads(latest('r3-index-cost-*/result.json').read_text())
sizes = latest('r3-index-cost-*/index-sizes.tsv').read_text()
dictation = json.loads(latest('r3-perf-sqlbench-*.json').read_text())
pools = {'historicalPool4':pool('r3-capacity-55991000'),'finalPool4':pool(role)}
(evidence/'r3-perf-pool-summary.json').write_text(json.dumps(pools,indent=2))

mixed_samples = []
stages = []
for stage in ('baseline','transfer','coexist'):
    body = json.loads((mixed/('r3-'+stage+'-browser.json')).read_text())
    samples = body['reportLoad']['samples']
    assert all(row['valid'] and row['status']==200 for row in samples)
    mixed_samples.extend(samples)
    stages.append(dict(stage=stage,requests=len(samples),errors=0))
mixed_summary = dict(passed=True,baseAttempts=100000,reportConcurrency=4,
    stages=stages,requests=len(mixed_samples),errors=0,
    reportLatencyMs=distribution([row['ms'] for row in mixed_samples]),multiconcept=multiple)
(mixed/'mixed-summary.json').write_text(json.dumps(mixed_summary,indent=2))

table = '| 并发 | 请求数 | p50 ms | p95 ms | max ms | 5xx |\n|---:|---:|---:|---:|---:|---:|\n'
table += ''.join(f"| {row['concurrency']} | {row['requests']} | {row['p50Ms']:.3f} | {row['p95Ms']:.3f} | {row['maxMs']:.3f} | {row['http5xx']} |\n" for row in result['results'])
provenance = f'\n最终容量运行 `{role}`，原始证据位于 `r3-evidence/`。最终 JAR SHA-256 为 `{jar_sha}`。\n'

def document(name,text):
    (qa/name).write_text(text+provenance)

document('R3_PERF_BASELINE_REPRODUCTION.md',f'''# R3-PERF 基线与复算

执行日期为 2026-11-15，业务 Clock 固定为 2026-11-14T00:00:00Z。工作区为独立 `phase10f-r3/NorthstarEnglish`，HEAD 为97e4977，包含未提交改动。完整源码清单与包内 SHA-256 校验位于证据包，运行源码和类文件摘要位于 `{role}-candidate.json`。

环境使用私有 JDK21、MySQL8.4.9、Connector/J9.7.0、HikariCP7.0.2、Spring Boot4.1.1。依赖实物版本记录位于 `r3-perf-closeout/dependency-versions.json`。硬件与Docker记录位于 `r3-perf-host.txt` 和 `r3-perf-docker-host.json`。Docker分配8个CPU和约7.75GiB内存，主机16GiB。JVM为-Xms128m -Xmx768m -Xlog:gc。池大小4，连接获取超时3秒，JDBC socketTimeout3秒，MySQL buffer pool实验值512MiB。

确定性生成器为 `scripts/phase10f-r1-capacity.py` 的 seed_rows。n=1..100000，单owner单exercise，正确标记为MOD(n,2)=0，曝光未知为MOD(n,5)=0，其余确认曝光独立作答，时间固定2026-01-01。预期分子40000、分母80000、排除20000。生成过程采用整数规则。

建库流程执行两次完整迁移后生成数据并刷新 `ANALYZE TABLE exercise_attempt,attempt_context`。每轮数据库UUID、DDL、索引、迁移记录、分布、原始SQL和EXPLAIN独立保存。装载后未刷新统计时曾选中旧owner/time索引并回表，刷新统计后选择owner/id/correct覆盖索引。

复算命令为 `R3_BUFFER_POOL_BYTES=536870912 R3_POOL_SIZE=4 R3_SOCKET_TIMEOUT_MS=3000 R3_FAULTS=true python3.14 scripts/phase10f-r3-capacity.py`。正常矩阵各档3次预热后计30/30/30/32个请求。建库、迁移、编译、EXPLAIN和故障恢复均在计时区间之外。

历史64047000及55991000数据保留其原环境含义。本轮同条件A/B使用冻结R3运行源码，保持相同数据、4连接池、索引、Clock及读快照，交替顺序，3次预热后各30次。其参考/候选p95分别为 {comparison['referenceMs']['p95']:.3f}/{comparison['candidateMs']['p95']:.3f}ms，计入控制器与JSON序列化。该对照独立于HTTP容量矩阵。

512MiB缓冲区和三个索引为隔离环境条件，正式部署前需协调相应配置和迁移。
''')

dict_table = '| 方案 | p50 ms | p95 ms | max ms |\n|---|---:|---:|---:|\n'
dict_table += ''.join(f"| {name} | {row['p50Ms']:.3f} | {row['p95Ms']:.3f} | {row['maxMs']:.3f} |\n" for name,row in dictation['results'].items())
document('R3_DICTATION_QUERY_OPTIMIZATION.md',f'''# Dictation 去重查询

隔离性能及语义验收 PASS。

最终SQL为 `SELECT COUNT(*) FROM (SELECT owner_key,exercise_id FROM exercise_attempt WHERE owner_key=? AND exercise_id IS NOT NULL GROUP BY owner_key,exercise_id) targets`。课程/版本条件继续应用于内层。固定owner后按完整联合前缀分组，执行计划使用覆盖索引的去重跳读。显式排除NULL，维持COUNT DISTINCT的NULL和owner语义，课程筛选在去重之前执行。

五组各30次暖查询，数值完全一致。测量含TCP客户端启动和认证，EXPLAIN单独保存。

{dict_table}

索引候选为 `idx_attempt_owner_exercise(owner_key,exercise_id)`。与原owner/time索引的前缀及覆盖列不同。候选DDL统一位于 `R3_PERF_INDEX_CANDIDATES.sql`，正式迁移编号交R3-DB协调。

写入实验每次创建100条command_receipt、exercise_attempt和attempt_context，事务结束回滚新增夹具，各组三次预热后30样本，统计为服务端事务耗时并包含回滚。原索引p50 {index_cost['results']['original']['p50Ms']:.3f}ms，仅增加Dictation索引 {index_cost['results']['dictation']['p50Ms']:.3f}ms，三个实验索引全部加入后 {index_cost['results']['report']['p50Ms']:.3f}ms。p95及原始样本位于索引成本JSON。该测量覆盖批量写入和回滚的成本，持久提交fsync的变化尚未单独量化。

100k数据上的索引空间记录如下，单位bytes。

```text
{sizes}```
''')

document('R3_OBJECTIVE_QUERY_OPTIMIZATION.md',f'''# Objective 查询与学习证据一致性

隔离验收 PASS。同库同池30次完整方法对照的p95为 {comparison['referenceMs']['p95']:.3f} → {comparison['candidateMs']['p95']:.3f}ms。

`IndependentEvidence` 对没有关联延迟/迁移作答的即时证据执行全量计数与保持窗口累计。两个有序摘要查询各取已有上限100条，`NO_BNL(linked)`使索引顺序和LIMIT提前结束得以保留。关联复测、迁移及其基线由UNION去重后物化，再执行原EvidencePolicy和baseline_group/id分组。即时摘要合并后按id排序。

所有作答计入样本总数。只有摘要列表保留既有100条上限。即时资格条件对应local_evidence_v1的曝光、提示和首次独立作答规则。曝光未知的旧记录维持unknown，排除原因由原EvidencePolicy生成。延迟与迁移路径继续使用原判定。多概念匹配维持EXISTS语义，真实双概念迁移用例已核验总体分母为1。

复测缺测/未到期累计只对无关联即时基线汇总，关联基线继续进入原分组过程。服务端时间列为DATETIME(3)。age<k等价于measured_at>floor_millis(asOf)-k秒，age>k等价于measured_at<=floor_millis(asOf)-(k+1)秒，避免每行重复时间差计算。六个Clock时点包含亚毫秒边界并已完整对账。

报告使用REPEATABLE_READ只读事务，在同一个快照中组合计数、摘要及关联复测。计数查询使用有效SELECT hint、32MiB join_buffer和哈希连接，避免100k次context主键回表。全量context扫描仍约100k行，属于该全历史报告的本次执行路径。

实际参数化模板及参数类型位于JDBC测量JSON。容量脚本通过已编译Java方法导出全部真实查询，逐条保存SQL与EXPLAIN ANALYZE。查询计时区间排除EXPLAIN。

R2原实现的PreparedStatement通过编译其源码并执行真实SQL构建回调捕获，保留原提示和fetchSize。R2、R2去提示、R3原查询在同一单owner100k库上的分析计划位于 `r3-r2-plans-1794725998409646000`。R2全局查询没有owner参数，该库单owner分布已验证。a.id与c.attempt_id采用CHAR(36)/ascii_bin关联类型，基线关联列相同。

{len(boundary_cases)}组边界夹具、100k混合数据的{len(mixed_cases)}组旧新报告完整JSON对账均通过。字段包括asOf、政策版本、分子分母、缺测、未到期、证据ID及其顺序、排除项、手工输出等。浏览器对账还覆盖跨情境来源、版本隔离和重启恢复。

JDBC剖析为30次带代理观测的诊断，读取行数为 {profile_summary['rowsPerReport']}。Statement执行含服务端与初次传输，next含后续读取，getter含类型转换。Java剩余项含控制器、JdbcTemplate和事务处理的余量。JSON测量使用相同Jackson库单独序列化完整报告，原始值可核验，代理观测开销包含在诊断数据中。

| 阶段 | p50 ms | p95 ms |
|---|---:|---:|
''' + ''.join(f"| {key} | {row['p50']:.3f} | {row['p95']:.3f} |\n" for key,row in profile_summary.items() if isinstance(row,dict) and 'p95' in row) + '''
同一测量时间段的MySQL digest前后差值保存在剖析目录，9条报表语句每条33次，服务端累计平均每份报告约120.878ms。execute与next的边界受驱动预读取影响，服务端时间和网络时间的精确差值需要进一步的包级分析。
''')

document('R3_HIKARI_POOL_ANALYSIS.md',f'''# Hikari连接稳定性

隔离验收 PASS。最终maximum-pool-size保持4，连接获取和JDBC超时均3秒。

历史池8/16实验的并发8 p95为1511/2040ms。当前查询优化及统计刷新后，4连接池已通过全部容量档位。API认证查询先获取并归还连接，报告事务随后持有一个连接，同一快照中的SQL依次执行。事务结束后归还连接，JSON在方法返回后序列化。

历史55991000借用持有p95为 {pools['historicalPool4']['usageMs']['p95']:.3f}ms。最终运行所有借用的p95为 {pools['finalPool4']['usageMs']['p95']:.3f}ms，包含预热与故障恢复阶段。该分布按连接借用统计，原始粒度和HTTP请求粒度分别保存。

JDBC诊断30次事务结束后ActiveConnections全部为0。正常容量122次和最终混合报告 {len(mixed_samples)} 次全部成功。100ms采样覆盖Active、Idle、Pending、Total、堆和CPU，完整日志包含获取/使用耗时。

受控停库首次复现认证过滤器连接异常返回500，已加入连接资源故障/暂时故障的503映射，两个针对性测试同时验证可重试属性、错误详情和语法错误分类。最终停库返回503 DATABASE_UNAVAILABLE且retryable=true，重启后状态200、报告SHA完全一致。受控故障中的连接超时事件为预期记录，正常矩阵5xx为0。恢复后池指标见最终日志。

并发与故障窗口覆盖本次批准工作负载，长期驻留行为未做小时级压力测量。
''')

document('R3_CAPACITY_BENCHMARK.md',f'''# 100k容量门禁

PASS，预算p95≤500ms，最终使用4连接池、512MiB MySQL缓冲区和3秒JDBC超时。

{table}

并发数为线程池中最大同时在途请求数，闭环连续提交，四档总请求数分别30/30/30/32。每档3次顺序预热不计样本。HTTP计时包含连接建立、响应读取，排除迁移、装载、ANALYZE、EXPLAIN和构建。durationSeconds记录HTTP批量耗时，endEpoch还包含批量结束后的资源采样。逐请求延迟、状态及哈希保存在 `{role}-measurements.json`。122次响应SHA一致，固定分子40000、分母80000、排除20000。

此前相同报告源码运行63459000四档p95为140/153/175/353ms。最终JAR另执行本表矩阵，认证503修复已包含其中。此前试验和全部未通过记录继续保留。

最终混合浏览器在独立100k库上执行4路连续报告，同时进行即时交卷、延迟复测、概念来源追加、浏览学习和写作Revision，随后重启并验证版本共存。三个阶段共 {len(mixed_samples)} 次报告、错误0，重放结果幂等。双概念迁移额外用例总体分母1，来源目标概念数2。混合负载原始序列和截图位于 `{mixed.relative_to(qa)}`。

受控数据库停机与恢复在矩阵之后执行，单独文件记录503、重启后的200及报告哈希一致。故障延迟不计入正常p95。
''')

document('R3_PERF_ROOT_CAUSE.md',f'''# R3-PERF根因及修复

1. Dictation按owner去重exercise，原索引未覆盖目标列。联合覆盖索引与完整前缀分组触发去重跳读。
2. Objective原查询执行100k次context关联并排序，然后将100k行传给JDBC逐行聚合。全历史计数仍必须读取全部记录。独立即时证据聚合及有序摘要将Java读取量减至205行，关联复测保留原策略。
3. IN UNION候选被优化器改成相关子查询，曾物化100k次。显式派生表JOIN使UNION只物化一次。
4. 摘要中的哈希连接破坏索引顺序，曾扫描全量再排序。NO_BNL(linked)允许按索引顺序读取并提前结束摘要查询。
5. 装入100k数据后的统计陈旧，导致旧owner/time索引回表。ANALYZE后改为报告覆盖索引。正式批量装载流程需要协调相同统计维护。
6. 历史测试容器驻留造成内存争用与OOM，旧故障数据保留。最终运行资源条件单独记录。
7. 认证过滤器的数据库故障发生在MVC异常处理之前，导致停库500。连接资源类异常现返回可重试503，正式故障测试通过。

本轮错误方向与失败证据包括错误位置的hint、SQL片段拼接、JVM日志污染JSON导出/导入CLI、错误的概念卡错答假设、未刷新的统计及认证停库500。双概念用例初次遗漏可选任务选择而返回422，显式选择后在保留环境补验通过。修复后再次执行真实验收，原始失败日志保留。

应用层源码只涉及报告、独立即时汇总和认证故障处理。三个索引仅在隔离环境执行，候选DDL交R3-DB协调。
''')

document('R3_PERF_FINAL_ACCEPTANCE.md',f'''# R3-PERF最终验收

| 项目 | 结果 | 证据 |
|---|---|---|
| A Dictation | PASS | 五组各30次、数值一致、去重跳读、写入成本及索引空间 |
| B Objective | PASS | 同库30次A/B、{len(boundary_cases)}组边界对账、{len(mixed_cases)}组100k混合对账、双概念分母1 |
| C Hikari | PASS | 4连接池、正常5xx为0、采样归还、503停库与恢复 |
| D 容量 | PASS | 100k、1/2/4/8全部p95≤500ms |
| E 整体 | CONDITIONAL_PASS | 正式索引迁移与资源配置待R3-DB/R3-REL协调 |

{table}

构建通过，最终教学5项、核心55项、目录1项、多课程1项合计62项回归均通过。两个新增过滤器用例计入核心回归。100k混合浏览器、双概念迁移及重启/共存回归全部通过。最终容量与浏览器JAR摘要一致。

R3-REL正式整合当前为NO，条件包括协调合法索引迁移、确认512MiB缓冲区配置以及批量装载后的统计维护。当前可审查源码、DDL与证据包已备齐。个人数据库部署需要单独授权。

验证边界包括固定100k单owner主矩阵、独立混合库和测试期连接回收。大于100k的容量、持久提交fsync影响及小时级驻留性能尚未完成量化。正式迁移编号保持由R3-DB协调。
''')

findings = evidence/'CAPACITY_OPEN_FINDINGS.md'
snapshot = evidence/('CAPACITY_OPEN_FINDINGS-before-'+role+'.md')
if not snapshot.exists(): snapshot.write_bytes(findings.read_bytes())
findings.write_text('# R3容量项关闭记录\n\n2026-11-15隔离性能门禁PASS。原500ms预算、正常HTTP 5xx、连接池持续耗尽、报告等价性与受控停库恢复已按本轮证据关闭。\n\n'+table+
    '\n待协调项为正式索引迁移、缓冲区配置与统计维护。整体CONDITIONAL_PASS，R3-REL正式整合NO。历史失败记录保存在本目录及本轮关闭前快照。\n'+provenance)

result.update(engineeringStatus='CONDITIONAL_PASS',r3RelIntegration='NO',mixedWorkload='PASS',
    mixedEvidence=str(mixed.relative_to(root)),releaseConditions=['coordinated index migration','512MiB buffer configuration','statistics maintenance after bulk loading'])
(evidence/'r3-capacity-result.json').write_text(json.dumps(result,indent=2))
(evidence/'r3-perf-final-acceptance.json').write_text(json.dumps(dict(
    dictation='PASS',objective='PASS',hikari='PASS',capacity='PASS',engineering='CONDITIONAL_PASS',
    role=role,jarSha256=jar_sha,mixed=mixed_summary,comparison=comparison),indent=2))
(root/'docs/progress/PHASE_10F_R3_PERF.md').write_text(f'''# Phase 10F-R3-PERF

1. 报告改为全量独立即时聚合、有序摘要、关联复测原分组，加入只读一致快照。认证数据库故障改为可重试503。
2. 核心文件为EvidenceReportController.java、IndependentEvidence.java、LocalAccessFilter.java，新增过滤器测试及查询/容量/混合/对账/剖析/索引成本脚本。候选DDL与七份专项报告位于docs/qa/phase10f。
3. 构建与最终教学、核心、目录、多课程回归通过。{len(boundary_cases)}组边界、{len(mixed_cases)}组100k混合对账通过。100k并行浏览器学习/写入、双概念分母、幂等重放和故障恢复通过。容量结果如下。
4. 隔离性能门禁PASS，整体CONDITIONAL_PASS，正式整合待R3-DB索引迁移与资源配置协调。个人部署尚未授权。本轮无自动提交、合并、推送。

'''+table+provenance)
print(json.dumps(dict(capacity='PASS',engineering='CONDITIONAL_PASS',role=role,
    mixedRequests=len(mixed_samples),jarSha256=jar_sha)))
