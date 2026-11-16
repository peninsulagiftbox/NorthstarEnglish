#!/usr/bin/env python3
"""Run the existing transfer contract against UUID-checked 10F targets only."""
import runpy,sys
import phase10f as f
import local
local.environment=f.environment
f.isolated.environment=f.target
sys.argv=[str(f.r.ROOT/'scripts/data-transfer.py'),*sys.argv[1:]]
runpy.run_path(sys.argv[0],run_name='__main__')
