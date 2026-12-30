from pathlib import Path
import textwrap

gaps = {}
primes = {}
for line in Path("certificate-data.txt").read_text().splitlines():
    kind, *fields = line.split()
    values = list(map(int, fields))
    if kind == "G":
        n,p,l,r,dl,dr,*ds = values
        assert len(ds) == 2*n-1
        gaps[n]=(p,l,r,dl,dr,ds)
    else:
        p,a,*fs=values
        primes[p]=(a,fs)
assert set(gaps)==set(range(113,401))


def prime_proof(p):
    return f"exact prime{p}" if p in primes else "decide +kernel"


def needed(ends):
    done=set()
    todo=list(ends)
    while todo:
        p=todo.pop()
        if p not in primes or p in done:
            continue
        done.add(p)
        todo.extend(primes[p][1])
    return sorted(done)


def prime_lines(p):
    a,fs=primes[p]
    facs="["+", ".join(map(str,fs))+"]"
    cases=" | ".join(["rfl"]*len(fs))
    return [f"private theorem prime{p} : Nat.Prime {p} := by",
            f"  apply prime_by_order (a := {a}) (fs := {facs})",
            "  · decide +kernel","  · decide +kernel","  · decide +kernel",
            "  · intro q hq",
            "    simp only [List.mem_cons, List.not_mem_nil, or_false] at hq",
            f"    rcases hq with {cases}"]+[
            "    · "+prime_proof(q) for q in fs]+[
            "  · decide +kernel",
            "  · intro q hq",
            "    simp only [List.mem_cons, List.not_mem_nil, or_false] at hq",
            f"    rcases hq with {cases} <;> decide +kernel",""]


def gap_lines(n,p,l,r,dl,dr,ds):
    numbers="["+", ".join(map(str,ds))+"]"
    numbers=textwrap.fill(numbers,width=108,initial_indent="    ",subsequent_indent="    ")
    if l or r:
        out=[f"lemma gap{n} : Occurs {n} := by",
             f"  apply witnessFlexible {n} {p}",numbers,
             "  · decide","  · decide","  · decide +kernel",
             "  · "+prime_proof(p),"  · "+prime_proof(p+2*n)]
        for prime,factor in [(l,dl),(r,dr)]:
            if prime:
                out.extend([f"  · right","    refine ⟨"+str(prime)+", ?_, by decide, by decide⟩",
                            "    "+prime_proof(prime)])
            else:
                out.append(f"  · exact Or.inl (notPrime (d := {factor}) (by decide +kernel))")
        return out+["  · decide +kernel",""]
    return [f"lemma gap{n} : Occurs {n} := by",
            f"  apply witness {n} {p} {dl} {dr}",numbers,
            "  · decide","  · decide","  · decide +kernel",
            "  · "+prime_proof(p),"  · "+prime_proof(p+2*n),
            "  · decide +kernel","  · decide +kernel","  · decide +kernel",""]

chunks=[]
for lo in range(113,401,12):
    hi=min(lo+11,400)
    chunks.append((lo,hi))
    ends=set()
    for n in range(lo,hi+1):
        p,l,r,*_=gaps[n]
        ends.update([p,p+2*n,l,r])
    lines=["import Flexible","import PrimeCertificate","namespace Isolated","","set_option maxRecDepth 65536",
           "set_option maxHeartbeats 0",""]
    for p in needed(ends):
        lines.extend(prime_lines(p))
    for n in range(lo,hi+1):
        lines.extend(gap_lines(n,*gaps[n]))
    lines.extend([f"theorem range{lo} (n : ℕ) (lo : {lo} ≤ n) (hi : n ≤ {hi}) : Occurs n := by",
                  "  interval_cases n",
                  *[f"  · exact gap{n}" for n in range(lo,hi+1)],
                  "",
                  "end Isolated"])
    Path(f"Range{lo}.lean").write_text("\n".join(lines)+"\n")

def aggregate(name,last):
    lines=[f"import Range{lo}" for lo,hi in chunks if hi<=last]
    lines += ["namespace Isolated","",f"theorem {name} (n : ℕ) (lo : 113 ≤ n) (hi : n ≤ {last}) : Occurs n := by"]
    for lo,hi in chunks:
        if hi>last: break
        if hi<last: lines.extend([f"  by_cases h{lo} : n ≤ {hi}",f"  · exact range{lo} n (by omega) h{lo}"])
        else: lines.append(f"  exact range{lo} n (by omega) hi")
    lines += ["","end Isolated",f"#print axioms Isolated.{name}"]
    Path(name.capitalize()+".lean").write_text("\n".join(lines)+"\n")

aggregate("certified136",136)
aggregate("certified400",400)
