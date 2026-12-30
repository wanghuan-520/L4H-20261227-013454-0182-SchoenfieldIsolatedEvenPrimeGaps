import CheckGap
namespace Isolated

theorem isolateFlexible {n p : ℕ} (hn : 0 < n) (hp : Nat.Prime p)
    (h3 : 2*n+2 < p) (hq : Nat.Prime (p+2*n))
    (left : ¬ Nat.Prime (p-2*n) ∨ ∃ r, Nat.Prime r ∧ p-2*n < r ∧ r < p)
    (right : ¬ Nat.Prime (p+4*n) ∨ ∃ r, Nat.Prime r ∧ p+2*n < r ∧ r < p+4*n)
    (empty : ∀ r, p < r → r < p+2*n → ¬ Nat.Prime r) : Occurs n := by
  have u : P (Nat.count Nat.Prime p) = p := Nat.nth_count hp
  generalize Nat.count Nat.Prime p = i at u
  cases i with
  | zero => simp [P] at u; omega
  | succ k =>
    have v := adjacent u (show p < p+2*n by omega) hq empty
    have f : StrictMono P := Nat.nth_strictMono Nat.infinite_setOfPred_prime
    have a := f (Nat.lt_succ_self k)
    have b := f (Nat.lt_succ_self (k+2))
    change P (k+1) = p at u
    change P (k+2) = p+2*n at v
    change P k < P (k+1) at a
    change P (k+2) < P (k+3) at b
    refine ⟨k,?_,?_,?_⟩
    · change P (k+2)-P (k+1)=_
      omega
    · change P (k+1)-P k ≠ _
      intro h
      have ep : p-2*n=P k := by omega
      rcases left with no | ⟨r,hr,lr,rr⟩
      · exact no (ep ▸ Nat.prime_nth_prime k)
      · have w := Nat.le_nth_of_lt_nth_succ (k := k) (by simpa [u] using rr) hr
        change r ≤ P k at w
        omega
    · change P (k+3)-P (k+2) ≠ _
      intro h
      have ep : p+4*n=P (k+3) := by omega
      rcases right with no | ⟨r,hr,lr,rr⟩
      · exact no (ep ▸ Nat.prime_nth_prime (k+3))
      · have w := Nat.le_nth_of_lt_nth_succ (k := k+2) (by omega : r < P (k+3)) hr
        change r ≤ P (k+2) at w
        omega

theorem witnessFlexible (n p : ℕ) (ds : List ℕ) (hn : 0 < n) (h : 2*n+2 < p)
    (len : ds.length+1=2*n) (a : Nat.Prime p) (b : Nat.Prime (p+2*n))
    (left : ¬ Nat.Prime (p-2*n) ∨ ∃ r, Nat.Prime r ∧ p-2*n < r ∧ r < p)
    (right : ¬ Nat.Prime (p+4*n) ∨ ∃ r, Nat.Prime r ∧ p+2*n < r ∧ r < p+4*n)
    (ok : clear (p+1) ds) : Occurs n := by
  exact isolateFlexible hn a h b left right fun x u v => allClear _ _ ok x u (by omega)

end Isolated
