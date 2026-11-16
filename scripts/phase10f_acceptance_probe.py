#!/usr/bin/env python3
"""Measure the running isolated candidate without using personal learning data."""
import http.client
import json
import math
import statistics
import subprocess
import time
from urllib.parse import urlencode

import phase10f as campaign
from phase10f_runtime import services


def run():
    role = 'release'
    env = campaign.target(role)
    sql = campaign.isolated.sql
    schema = env['DB_NAME']
    queries = [
        'SELECT COUNT(*) FROM exercise_attempt',
        'SELECT a.id FROM exercise_attempt a LEFT JOIN attempt_context c ON c.attempt_id=a.id ORDER BY a.recorded_at DESC,a.id LIMIT 100',
    ]
    explain = [sql(role, 'EXPLAIN ANALYZE ' + query + ';', schema=schema).decode().strip() for query in queries]
    counts = sql(role, 'SELECT (SELECT COUNT(*) FROM lesson),(SELECT COUNT(*) FROM sentence),(SELECT COUNT(*) FROM exercise_attempt),(SELECT COUNT(*) FROM task_evidence);', schema=schema).decode().split()
    result = {'dataset': dict(zip(('lessons','sentences','attempts','taskEvidence'),map(int,counts))),
              'explain': explain, 'host': subprocess.check_output(['sysctl','-n','hw.model','hw.memsize','hw.logicalcpu'],text=True).splitlines(),
              'warm': {}, 'boundaryChecks': {}}
    origin = 'http://127.0.0.1:' + env['WEB_PORT']
    with services(env, label='acceptance-probe'):
        conn = http.client.HTTPConnection('127.0.0.1', int(env['API_PORT']), timeout=10)

        def request(path, method='GET', body=None, headers=None):
            conn.request(method, '/api/v1'+path, body, headers or {})
            response = conn.getresponse()
            return response.status, response.read()

        for endpoint in ('/lessons', '/teaching/reports', '/teaching/evidence?limit=100', '/lessons/demo-01'):
            for _ in range(3):
                assert request(endpoint)[0] == 200
            samples = []
            for _ in range(30):
                start = time.perf_counter()
                status, data = request(endpoint)
                samples.append(round((time.perf_counter()-start)*1000, 3))
                assert status == 200
                if endpoint.startswith('/teaching/evidence'):
                    assert len(json.loads(data)) <= 100
            result['warm'][endpoint] = {'p50Ms': statistics.median(samples), 'p95Ms': sorted(samples)[math.ceil(len(samples)*.95)-1], 'samplesMs': samples}
        headers = {'Origin': origin, 'X-Northstar-Request': 'local-workspace', 'Content-Type': 'application/json'}
        checks = {
            'foreignHost': request('/health', headers={'Host':'invalid.example'})[0],
            'foreignOrigin': request('/health', headers={'Origin':'https://invalid.example'})[0],
            'missingWriteHeader': request('/teaching/instances', 'POST', '{}', {'Origin':origin,'Content-Type':'application/json'})[0],
            'invalidJson': request('/teaching/instances', 'POST', '{', headers)[0],
            'historyPageLimit': request('/teaching/evidence?limit=101')[0],
            'missingRecording': request('/recordings/00000000-0000-4000-8000-000000000000/audio')[0],
        }
        result['boundaryChecks'] = checks
        assert checks == dict(foreignHost=403,foreignOrigin=403,missingWriteHeader=403,invalidJson=400,historyPageLimit=400,missingRecording=404), checks
        query = urlencode({'lessonId': "unlisted'lesson"})
        status, raw = request('/teaching/evidence?' + query)
        assert status == 200 and json.loads(raw) == []
        conn.close()
    result['passed'] = all(item['p95Ms'] <= 500 for item in result['warm'].values())
    path = campaign.r.OUT / ('acceptance-probe-' + str(time.time_ns()) + '.json')
    path.write_text(json.dumps(result, indent=2))
    print(path.name)
    assert result['passed']


if __name__ == '__main__':
    run()
