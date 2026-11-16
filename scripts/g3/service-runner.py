#!/usr/bin/env python3
"""Own one child process and cap its logs; forward stop signals to that child."""
import argparse
import logging
from logging.handlers import RotatingFileHandler
import os
from pathlib import Path
import signal
import subprocess

parser=argparse.ArgumentParser()
parser.add_argument('--log',type=Path,required=True)
parser.add_argument('command',nargs=argparse.REMAINDER)
args=parser.parse_args()
os.umask(0o077)
logger=logging.getLogger('service')
logger.setLevel(logging.INFO)
logger.addHandler(RotatingFileHandler(args.log,maxBytes=10*1024*1024,backupCount=3))
child=subprocess.Popen(args.command,stdout=subprocess.PIPE,stderr=subprocess.STDOUT)
def stop(signum,frame):
    if child.poll() is None:
        child.send_signal(signal.SIGTERM)
signal.signal(signal.SIGTERM,stop)
signal.signal(signal.SIGINT,stop)
secrets=[os.environ.get(name,'') for name in ('DB_PASSWORD','DB_MIGRATION_PASSWORD','DB_IMPORT_PASSWORD')]
for line in iter(child.stdout.readline,b''):
    message=line.decode(errors='replace').rstrip()
    for value in secrets:
        if value:message=message.replace(value,'[REDACTED_DB_SECRET]')
    logger.info(message)
raise SystemExit(child.wait())
