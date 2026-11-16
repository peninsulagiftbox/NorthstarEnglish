"""Check executable help and guide contract without a database or Java runtime."""
from pathlib import Path
import subprocess
import sys
import unittest

ROOT=Path(__file__).resolve().parents[2]

class CliContractTests(unittest.TestCase):
    def test_help_is_offline_and_lists_real_positions(self):
        result=subprocess.run([sys.executable,str(ROOT/'scripts/northstar-content.py'),'--help'],capture_output=True,text=True)
        self.assertEqual(result.returncode,0)
        for command in ['inspect --root ROOT','extract --root ROOT','validate PACKAGE_DIR','dry-run PACKAGE_DIR','apply PACKAGE_DIR PLAN.json APPROVED_PLAN_HASH','resume PACKAGE_DIR PLAN.json APPROVED_PLAN_HASH','publish PACKAGE_DIR OPERATION_UUID EXPECTED_CURRENT_ID_OR_null ACTOR','status PACKAGE_ID','verify PACKAGE_DIR']:
            self.assertIn(command,result.stdout)
    def test_guide_uses_real_json_keys_and_plan_approval(self):
        guide=(ROOT/'docs/phase10/10E_IMPORT_USER_GUIDE.md').read_text()
        for forbidden in ['approved_package_sha256','plan_sha256`：','package_sha256`：','--plan-hash','--approve']:
            self.assertNotIn(forbidden,guide)
        for snippet in ['apply "$PACKAGE" plan.json "$APPROVED_PLAN_HASH"','resume "$PACKAGE" plan.json "$APPROVED_PLAN_HASH"','["planHash"]','"$EXPECTED_CURRENT" "$ACTOR"']:
            self.assertIn(snippet,guide)
        self.assertIn('不会静默重新生成计划',guide)

if __name__=='__main__':unittest.main()
