from pathlib import Path
import sys,ast,os
root=Path('/private/tmp/northstar-r3-rel-g1-integration-20261115');sys.path.insert(0,str(root/'scripts'));import phase10f as f
f.isolated.LABEL='northstar-r3-rel-g1-02-20261115';role='receiver-targeted';f.isolated.verify(role);schema='northstar_g1_restore_grant_probe2'
f.isolated.sql(role,'CREATE DATABASE '+schema+';'+''.join('CREATE TABLE '+schema+'.'+table+'(id INT PRIMARY KEY);' for table in ['user_account','auth_session','knowledge_projection']))
module=ast.parse((root/'scripts/data-transfer.py').read_text());function=next(n for n in module.body if isinstance(n,ast.FunctionDef) and n.name=='main');nodes=function.body;start=next(i for i,n in enumerate(nodes) if isinstance(n,ast.Assign) and any(isinstance(t,ast.Name) and t.id=='grants' for t in n.targets));stop=next(i for i,n in enumerate(nodes[start:],start) if isinstance(n,ast.Expr) and isinstance(n.value,ast.Call) and isinstance(n.value.func,ast.Name) and n.value.func.id=='target_sql')
context={'target':schema,'payload':{'tables':{'user_account':{},'auth_session':{},'knowledge_projection':{}}},'target_sql':lambda sql:f.isolated.sql(role,sql)}
exec(compile(ast.Module(body=nodes[start:stop+1],type_ignores=[]),'data-transfer.py restore grants','exec'),context)
java=root/'.local/RestoreGrantProbe.java';java.write_text('''import java.sql.*;
class RestoreGrantProbe { public static void main(String[] args) throws Exception {
 var e=System.getenv();try(var c=DriverManager.getConnection("jdbc:mysql://127.0.0.1:"+e.get("MYSQL_PORT")+"/northstar_g1_restore_grant_probe2","northstar_app",e.get("DB_PASSWORD"));var s=c.createStatement()) {
 s.executeUpdate("INSERT INTO user_account VALUES(1)");s.executeUpdate("UPDATE user_account SET id=2 WHERE id=1");
 s.executeUpdate("INSERT INTO auth_session VALUES(1)");s.executeUpdate("UPDATE auth_session SET id=2 WHERE id=1");
 if(s.executeUpdate("DELETE FROM auth_session WHERE id=2")!=1)throw new AssertionError();
 System.out.println("RESTORE_ACCOUNT_GRANTS_PASS");}}}''')
env=f.target(role);cp=(root/'apps/api/target/import-classpath.txt').read_text().strip();f.r.record('receiver-restore-grant-probe',[env['JAVA_HOME']+'/bin/java','-cp',cp,str(java)],env=env,cwd=root)
print('RESTORE_ACCOUNT_GRANTS_PASS')
