"""Reproduce results in a temporary directory. Python 3.12, see README.md."""
import argparse
import csv
import math
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

BASE=Path(__file__).resolve().parent
ENV=dict(os.environ, OPENBLAS_NUM_THREADS="1", OMP_NUM_THREADS="1",
         MKL_NUM_THREADS="1", PYTHONDONTWRITEBYTECODE="1", PYTHONUNBUFFERED="1")

def rows(path):
    with path.open(newline="") as f:
        return list(csv.DictReader(f))

def inspect_tables(folder):
    seeds=rows(folder/"seeds.csv")
    assert len(seeds)==len({x["seed"] for x in seeds})==440
    assert all(x["exact_sign"] in ("positive","infeasible") for x in seeds)
    pos=[x for x in seeds if x["exact_sign"]=="positive"]
    counts=[sum(lo<=int(x["seed"])<=hi for x in pos) for lo,hi in [(0,39),(0,399),(1700,1739)]]
    print("Positive fits, 0-39 / 0-399 / 1700-1739",counts)
    assert counts==[25,213,22]
    probes=rows(folder/"probe_errors.csv")
    assert len(probes)==30
    h=sorted({float(x["h"]) for x in probes},reverse=True)
    errors=[max(float(x["error"]) for x in probes if float(x["h"])==a) for a in h]
    orders=[math.log2(a/b) for a,b in zip(errors,errors[1:])]
    print("Constant design, maximum error halving orders",orders)
    assert abs(orders[-1]-6)<.25
    extra=rows(folder/"other_seeds.csv")
    assert len(extra)==16
    final=[(x["seed"],float(x["order"])) for x in extra if float(x["h"])==2**-10]
    print("Additional designs and reference, last halving",final)
    assert len(final)==4 and all(abs(v-6)<.25 for _,v in final)

def main():
    if not __debug__:
        raise SystemExit("Run with Python assertions enabled.")
    a=argparse.ArgumentParser(description=__doc__)
    a.add_argument("group",nargs="?",default="quick",
                   choices=["quick","constant","sweep","variable","components","all"])
    args=a.parse_args()
    def want(name):
        return args.group in ("all",name)
    with tempfile.TemporaryDirectory(prefix="photonic-bandgap-") as folder:
        root=Path(folder)/"verification"
        shutil.copytree(BASE,root,ignore=shutil.ignore_patterns("__pycache__","*.pyc",".git",".venv","venv"))
        def call(script,*argv,record=None):
            print("\nRunning",script,*argv,flush=True)
            prog=root/script
            cmd=[sys.executable,str(prog),*argv]
            if record:
                log=root/record
                with log.open("w") as f:
                    p=subprocess.run(cmd,env=ENV,cwd=prog.parent,stdout=f)
                print(log.read_text(),flush=True)
                p.check_returncode()
            else:
                subprocess.run(cmd,check=True,env=ENV,cwd=prog.parent)
        inspect_tables(root)
        if want("quick"):
            call("derivative_check.py")
            call("variable_checks.py")
        if want("sweep"):
            call("seeds.py")
            call("other_seeds.py")
        if want("variable"):
            call("variable.py")
            call("variable.py","--refine",record="variable_refine.log")
            call("variable_checks.py")
        if want("components"):
            call("prior/run_checks.py")
        if want("constant"):
            call("independent.py")
            call("profile.py")
            call("n5.py")
        inspect_tables(root)
    print("\nChecks passed for group",args.group,"| distributed files unchanged.")

if __name__=="__main__":
    main()

