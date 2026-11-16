"""Real role authentication and grants against a registered synthetic MySQL only."""
import json
import re
import subprocess
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[3]/'scripts/g3'))
from security import require, ownership

def check(run, role):
    require(run.label.startswith('northstar-g3-install-s1-'), 'TestScopeError: G3-S1 synthetic database required')
    ownership(run,role)
    ident=run.identities[role];credentials=run.credentials[role];schema=run.schema
    require(len(set(credentials.values()))==4 and all(len(v)==64 for v in credentials.values()), 'CredentialError: four independent strong credentials required')
    results=[]
    def query(user,password,sql,denied=False):
        # Password arrives on stdin, never argv or a report. Error text contains only MySQL diagnostics.
        command=['docker','exec','-i',ident['container'],'sh','-c',
            'IFS= read -r MYSQL_PWD; export MYSQL_PWD; exec mysql -h127.0.0.1 -u'+user+' -N --batch --raw']
        result=subprocess.run(command,input=(password+'\n'+sql).encode(),capture_output=True)
        text=result.stderr.decode()
        require((result.returncode!=0) is denied,'RoleTestError: expected '+('denial' if denied else 'success')+' for '+user+' '+sql)
        error=re.search(r'ERROR (\d+)',text)
        if denied: require(error is not None and error[1] in ('1045','1142','1044','1227'), 'RoleTestError: wrong denial reason')
        results.append(dict(user=user,sql=sql,expectedRejection=denied,exitCode=result.returncode,errorCode=error[1] if error else None))
        return result.stdout.decode()
    grants={}
    for key,user in [('root','root'),('app','northstar_app'),('migrator','northstar_migrator'),('importer','northstar_importer')]:
        query(user,credentials[key],'SELECT 1')
        grants[key]=query(user,credentials[key],'SHOW GRANTS')
    for source,user in [('app','northstar_migrator'),('app','root'),('importer','northstar_migrator')]:
        query(user,credentials[source],'SELECT 1',True)
    before=run.snapshot(role,'role-probe-before')
    for sql in [f'CREATE TABLE {schema}.forbidden_s1(id INT)',f'DROP TABLE {schema}.book',"CREATE USER 'forbidden_s1'@'%' IDENTIFIED BY 'not-a-real-secret'",'CREATE DATABASE forbidden_s1','SELECT * FROM mysql.user',f'ALTER TABLE {schema}.book ADD forbidden_s1 INT']:
        query('northstar_app',credentials['app'],sql,True)
    for sql in [f'CREATE TABLE {schema}.forbidden_s1(id INT)',"CREATE USER 'forbidden_s1'@'%' IDENTIFIED BY 'not-a-real-secret'",'SELECT * FROM mysql.user']:
        query('northstar_importer',credentials['importer'],sql,True)
    query('northstar_migrator',credentials['migrator'],f'CREATE TABLE {schema}.forbidden_s1(id INT)',True)
    run.compare(before,run.snapshot(role,'role-probe-after'),'role-probe-no-effects',False)
    for key in ('app','importer','migrator'):
        require('GRANT ALL' not in grants[key] and 'WITH GRANT OPTION' not in grants[key], 'GrantError: excessive privilege')
    return dict(status='PASS',distinctCredentials=True,grants=grants,tests=results,noUnauthorizedSideEffect=True,
        migratorRuntime='schema DML/SELECT/SHOW VIEW/TRIGGER only; DDL granted only around controlled Flyway; TRIGGER retained for frozen DEFINER execution')
