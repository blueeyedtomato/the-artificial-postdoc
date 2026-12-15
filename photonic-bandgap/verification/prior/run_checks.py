"""Rerun all probes. The saved transcripts are left intact."""
import sys
import subprocess
from pathlib import Path
base = Path(__file__).resolve().parent
for name in ["cone","weight","transfer","schur","laminate"]:
    print("Running",name,flush=True)
    subprocess.run([sys.executable,str(base/(name+"_check.py"))],check=True,cwd=base)
print("All checks completed.")
