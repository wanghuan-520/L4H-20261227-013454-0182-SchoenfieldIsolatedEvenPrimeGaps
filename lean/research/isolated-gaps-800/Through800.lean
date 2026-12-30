import Prefix
import Extension0
import Extension1
import Extension2
import Extension3
import Extension4
import Extension5
import Certified400

namespace Isolated

theorem through800 (n : ℕ) (hn : 0 < n) (hu : n ≤ 400) : Occurs n := by
  by_cases h₁ : n ≤ 78
  · exact gapPrefix n (by omega) h₁
  by_cases h₂ : n ≤ 112
  · interval_cases n
    · exact gap79
    · exact gap80
    · exact gap81
    · exact gap82
    · exact gap83
    · exact gap84
    · exact gap85
    · exact gap86
    · exact gap87
    · exact gap88
    · exact gap89
    · exact gap90
    · exact gap91
    · exact gap92
    · exact gap93
    · exact gap94
    · exact gap95
    · exact gap96
    · exact gap97
    · exact gap98
    · exact gap99
    · exact gap100
    · exact gap101
    · exact gap102
    · exact gap103
    · exact gap104
    · exact gap105
    · exact gap106
    · exact gap107
    · exact gap108
    · exact gap109
    · exact gap110
    · exact gap111
    · exact gap112
  exact certified400 n (by omega) hu

end Isolated

#print axioms Isolated.through800
