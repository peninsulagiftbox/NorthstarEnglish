#!/usr/bin/env python3
"""Reuse repository Playwright CLI flow with a dedicated R1 session and outputs."""
import phase10e_r1
r=phase10e_r1.r
script=r.ROOT/'scripts/phase10e_browser.py'
code=script.read_text().replace('--session=phase10e-','--session=phase10e-r1-').replace('output/playwright/phase10e','output/playwright/phase10e-r1')
exec(compile(code,str(script),'exec'))
