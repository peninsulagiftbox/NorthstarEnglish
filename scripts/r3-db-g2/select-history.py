#!/usr/bin/env python3
"""Offline history gate. Input is an explicitly obtained read-only TSV, never a DB connection."""
import argparse,json,sys,zlib
from pathlib import Path

def checksum(path):
 value=0
 for line in path.read_text(encoding='utf-8-sig').splitlines():value=zlib.crc32(line.encode(),value)
 return value if value<2**31 else value-2**32

def classify(history,root):
 rows=[]
 for line in history.splitlines():
  rank,version,script,digest,success=line.split('\t')
  if version=='NULL':continue
  rows.append((version,script,int(digest),success))
 if not rows:return {'status':'TARGET_HISTORY_NOT_VERIFIED','reason':'Empty history is not proof of an empty schema'}
 if any(r[3]!='1' for r in rows):return {'status':'RESTORE_REQUIRED','reason':'Preserve failed instance; use verified pre-failure backup and a new empty volume. No in-place retry.'}
 matches=[]
 for route in ('teaching','account'):
  files={p.name:checksum(p) for p in (root/route).glob('V*.sql')}
  if all(files.get(script)==digest for version,script,digest,success in rows):matches.append(route)
 if not matches:return {'status':'BLOCKED_UNKNOWN_HISTORY','reason':'Executed SQL missing or checksum mismatch'}
 # An original account 014 with no teaching lineage must retain its own location.
 route='account' if any(script=='V014_01__accounts_and_auth_sessions.sql' for _,script,_,_ in rows) else 'teaching'
 if route not in matches:return {'status':'BLOCKED_BRANCH_MIX'}
 return {'status':'HISTORY_SIGNATURE_MATCH_ONLY','location':route,'requirements':['Full source history and schema inventory verification','Validated complete backup including media','App stopped for migration','Real Flyway validate before migrate'],'personalTarget':'TARGET_HISTORY_NOT_VERIFIED'}
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('history');args=p.parse_args()
 result=classify(Path(args.history).read_text(),Path(__file__).resolve().parents[2]/'database/r3-g2');print(json.dumps(result,ensure_ascii=False,indent=2))
 sys.exit(0 if result['status']=='HISTORY_SIGNATURE_MATCH_ONLY' else 2)
