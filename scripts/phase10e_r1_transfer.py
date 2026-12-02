#!/usr/bin/env python3
"""Run unchanged backup/restore flow with only R1-labelled target resolution."""
import runpy
import sys
import phase10e_r1
r=phase10e_r1.r
if sys.argv[1:2]==['--entry']:
    import local
    local.environment=phase10e_r1.environment
    sys.argv=[str(r.ROOT/'scripts/data-transfer.py'),*sys.argv[2:]]
    runpy.run_path(sys.argv[0],run_name='__main__')
else:
    import phase10e_transfer_test
    original=r.record
    def record(name,argv,**kwargs):
        if len(argv)>1 and str(argv[1])==str(r.ROOT/'scripts/data-transfer.py'):
            argv=[argv[0],str(r.ROOT/'scripts/phase10e_r1_transfer.py'),'--entry',*argv[2:]]
        return original(name,argv,**kwargs)
    r.record=record
    phase10e_transfer_test.run()
