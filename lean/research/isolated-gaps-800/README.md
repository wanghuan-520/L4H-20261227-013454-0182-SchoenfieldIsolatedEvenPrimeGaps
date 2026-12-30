# Lean certificate for isolated even gaps through 800

The [note](audit.md) explains the new range and credits the older proof modules and candidate data. Theorem `Isolated.through800` covers every positive even gap up to 800. The unrestricted target remains open.

To reproduce the kernel checks, place Lean 4.35.0 and `leanchecker` on `PATH`. Set `LEAN_PATH` to the built library paths for Mathlib revision `56a005855ea17e0b0958f73ec801ae140b0a1679`, then run `zsh reproduce.sh` from this directory. A built checkout reports that path with `lake env printenv LEAN_PATH`. The script retrieves the credited earlier public Lean modules and matches their checksums. It checks the frozen target in the repository and verifies the newly generated declarations. The original replay logs are included.

For an independent arithmetic check, compile `trial-replay.cpp` with `clang++ -O3 -std=c++17 -Wall -Wextra -Werror trial-replay.cpp -o trial-replay` and run `./trial-replay source-witnesses.txt`.

Original text and proof material in this directory are contributed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The starting-point selection in `source-witnesses.txt` and the corresponding source fields in the certificate data credit the contributors to [OEIS A000230](https://oeis.org/A000230/b000230.txt) and retain the applicable [OEIS CC BY-SA 4.0 terms](https://oeis.org/wiki/The_OEIS_End-User_License_Agreement). Earlier Lean modules are retrieved from the cited issue at replay time. The existing repository files retain their licenses.
