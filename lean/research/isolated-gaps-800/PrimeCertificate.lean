import Mathlib

namespace Isolated

def modExp (n a e : ℕ) : ℕ :=
  if h : e = 0 then 1 % n
  else
    let t := modExp n a (e/2)
    if e % 2 = 0 then (t*t)%n else (t*t*a)%n
termination_by e

theorem modExp_eq (n a e : ℕ) : modExp n a e = (a^e)%n := by
  induction e using Nat.strong_induction_on with
  | h e ih =>
    conv_lhs => rw [modExp]
    split_ifs with hz hm
    · simp [hz]
    · rw [ih _ (by omega)]
      dsimp only
      rw [← Nat.mul_mod, ← pow_add, show e/2+e/2=e by omega]
    · rw [ih _ (by omega)]
      dsimp only
      rw [Nat.mul_mod _ a n, ← Nat.mul_mod (a^(e/2)) (a^(e/2)) n, ← Nat.mul_mod]
      rw [← pow_add, ← pow_succ, show e/2+e/2+1=e by omega]

private theorem mem_of_prime_dvd_prod {q : ℕ} (hq : q.Prime) {l : List ℕ}
    (hl : ∀ p ∈ l, p.Prime) (hd : q ∣ l.prod) : q ∈ l := by
  induction l with
  | nil => simp_all [hq.ne_one]
  | cons p ps ih =>
    rw [List.prod_cons] at hd
    rcases (Nat.Prime.dvd_mul hq).mp hd with h | h
    · exact List.mem_cons.mpr (Or.inl ((Nat.prime_dvd_prime_iff_eq hq (hl p (by simp))).mp h))
    · exact List.mem_cons.mpr (Or.inr (ih (fun r hr => hl r (List.mem_cons_of_mem _ hr)) h))

/-- A Lucas primality certificate with modular powers checked by kernel reduction. -/
theorem prime_by_order {n a : ℕ} {fs : List ℕ}
    (hn : 1 < n) (ha : Nat.Coprime a n) (hp : fs.prod=n-1)
    (hfs : ∀ q ∈ fs, q.Prime)
    (hone : modExp n a (n-1)=1)
    (hnot : ∀ q ∈ fs, modExp n a ((n-1)/q) ≠ 1) : Nat.Prime n := by
  let x : ZMod n := a
  have hcast (e : ℕ) : modExp n a e = 1 ↔ x^e = 1 := by
    rw [modExp_eq]
    dsimp only [x]
    rw [show (1:ZMod n) = (↑(1:ℕ):ZMod n) from Nat.cast_one.symm,
      ← Nat.cast_pow, ZMod.natCast_eq_natCast_iff', Nat.mod_eq_of_lt hn]
  have ho : orderOf x = n-1 := by
    refine orderOf_eq_of_pow_and_pow_div_prime (by omega) ((hcast _).mp hone) ?_
    intro q hq hqd
    exact fun h => hnot q (mem_of_prime_dvd_prod hq hfs (hp ▸ hqd)) ((hcast _).mpr h)
  have ht : modExp n a n.totient = 1 := by
    rw [modExp_eq]
    simpa only [Nat.ModEq, Nat.mod_eq_of_lt hn] using (Nat.ModEq.pow_totient ha)
  have hd : n-1 ∣ n.totient := by
    rw [← ho]
    exact orderOf_dvd_of_pow_eq_one ((hcast _).mp ht)
  have hlow := Nat.le_of_dvd (Nat.totient_pos.mpr (by omega)) hd
  have hup := Nat.totient_lt n hn
  exact (Nat.totient_eq_iff_prime (by omega)).mp (by omega)

end Isolated
