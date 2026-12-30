import concurrent.futures as cf
import subprocess
import sys
from pathlib import Path

def one(module):
    with Path(f"{module}.log").open("w") as out:
        run=subprocess.run(["zsh","-c",
            'lean --trust=0 -s65536 -DwarningAsError=true -o "$1.olean" "$1.lean" && leanchecker "$1"',
            "check",module],stdout=out,stderr=subprocess.STDOUT)
    return module,run.returncode

def batch(mods):
    with cf.ThreadPoolExecutor(max_workers=4) as pool:
        result=dict(pool.map(one,mods))
    for m,r in result.items():
        print(m,"success" if not r else f"failed {r}",flush=True)
    assert not any(result.values()), result

if __name__=="__main__":
    batch(sys.argv[1:] or [f"Range{lo}" for lo in range(113,401,12)])
