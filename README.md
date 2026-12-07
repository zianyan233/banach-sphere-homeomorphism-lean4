# A Machine-Checked Proof in Lean 4 that Every Infinite-Dimensional Banach Space is Homeomorphic to Its Unit Sphere

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24931561.svg)](https://doi.org/10.5281/zenodo.24931561)

Yuanhongde Wang · December 2026 · cs.LO · Interactive theorem proving and formal verification. [ORCID 0009-0002-0915-1481](https://orcid.org/0009-0002-0915-1481)

[Read the paper (PDF)](paper/main.pdf) · [Lean proof](lean/mo-157725.lean) · [Verification transcript](lean/verification.log) · [Build status](BUILD_STATUS.txt)

For every infinite-dimensional real or complex Banach space in Lean's universe `Type`, the proof constructs evidence of a homeomorphism to the metric unit sphere. The proof isolates a closed subspace with a Schauder basis and carries the quotient as a separate factor. This lets a countable Hilbert-cube argument establish the theorem for nonseparable spaces as well.

The mathematical result is classical. Bessaga proved a smooth sphere theorem for Hilbert spaces in 1966. Kadec's 1966 theorem classifies separable infinite-dimensional Banach spaces. Pełczyński and Bessaga give the general Banach-space sphere statement as Theorem 13.11(i). This preprint documents its Lean 4 formalization. [Classical statement, p. 278](https://kielich.amu.edu.pl/Stefan_Banach/pdf/oeuvres2/02pelczynski.pdf#page=60)

## Provenance

- **Question and statement.** `dankan257` posed MathOverflow #157725. The statement file in `lefttosolve2/open-math-agents` credits `@journeyseeker29-dotcom`. Its submission was included in batch #131022. [MathOverflow question](https://mathoverflow.net/questions/157725) · [Statement submission](https://github.com/lefttosolve2/open-math-agents/pull/147528) · [Statement at the proof merge](https://github.com/lefttosolve2/open-math-agents/blob/023aa01b30ce4edabeab5dd7ab39dc22249c4288/statements/mo-157725.lean)
- **Proof.** OMA credits the solver account `@zianyan233`. PR #213752 merged on 7 December 2026 at commit `023aa01b30ce4edabeab5dd7ab39dc22249c4288`. Both local Lean sources were fetched from upstream `main` and matched byte-for-byte against the merge revision. The statement is stored under its importable module name. [Merged PR](https://github.com/lefttosolve2/open-math-agents/pull/213752) · [Proof at the merge](https://github.com/lefttosolve2/open-math-agents/blob/023aa01b30ce4edabeab5dd7ab39dc22249c4288/proofs/mo-157725.lean)
- **Reuse.** The proof header identifies Modules 1–6 as independent implementations. Modules 7–8 adapt axiom-free PaperLib patterns for finite unions of compact Z-sets, limits of small homeomorphisms, and cap-set back-and-forth. [TorunczykCompactCore](https://github.com/google-deepmind/formal-papers/blob/91adefe6461210c45db016e24d90cbff62062886/PaperLib/Geometry/Symplectic/ClarkeContactTorunczykCore/TorunczykCompactCore.lean) · [HilbertCubeHomogeneous](https://github.com/google-deepmind/formal-papers/blob/91adefe6461210c45db016e24d90cbff62062886/PaperLib/Topology/Homeomorph/HilbertCubeHomogeneous.lean) · [CapSetUniqueness](https://github.com/google-deepmind/formal-papers/blob/91adefe6461210c45db016e24d90cbff62062886/PaperLib/Topology/Manifold/CurtisDobrowolskiMogilski/CapSetUniqueness.lean)
- **AI assistance.** Generative AI assisted proof development. OpenAI Codex assisted with the manuscript, packaging, and execution of the recorded checks.

## Reproduce the Lean audit

From the repository root, run the verifier with Bash, Python 3, Git, Elan, and the prepared OMA Mathlib environment.

```sh
./lean/verify.sh
```

The script invokes `lake --dir "$HOME/open-math-agents/.oma/formal-conjectures" env lean` with Elan on `PATH`. It checks the recorded source digests and Mathlib revision, compiles the imported statement and proof, and checks the exported theorem's type and axiom list. All generated Lean objects and module-resolution files go to a temporary directory. The audit uses the locally compiled statement even if another OMA statement is installed.

The same script accepts an absolute or relative path to another prepared Mathlib environment. For a machine with Elan and no OMA checkout, prepare Mathlib in a fresh directory and use it directly.

```sh
export PATH="$HOME/.elan/bin:$PATH"
deps=$(mktemp -d)
git clone --depth 1 --branch v4.33.1 https://github.com/leanprover-community/mathlib4.git "$deps/mathlib4"
(cd "$deps/mathlib4" && lake exe cache get)
./lean/verify.sh "$deps/mathlib4"
```

| Check | Recorded result |
| --- | --- |
| Exact proof file | 523,011 bytes, 9,351 lines, 9 `theorem` and 231 `lemma` declarations, zero proof holes |
| Default Lean 4.33.1 run | Exit 0, five `linter.style.haveILetI` warnings |
| Same source with that style linter off and warnings as errors | Exit 0, zero warnings |
| Verbatim statement context | 1,518 bytes, 33 lines, one admitted benchmark theorem and its expected warning |
| `#print axioms OMA.solution` | `[propext, Classical.choice, Quot.sound]` |

The export copies the proposition using `type_of% @OMA.S_mo_157725.main`. The transcript also prints the benchmark's axiom list. Only the benchmark contains `sorryAx`. [Statement context](lean/OMAStatements/S_mo_157725.lean) · [Audit commands](lean/Audit.lean)

## Rebuild the paper

Run the following from the repository root with pdfLaTeX and BibTeX. The distributed `main.bbl` resolves citations on the first pass of a fresh checkout. BibTeX regenerates it from the bibliography.

```sh
cd paper &&
pdflatex -halt-on-error main.tex &&
bibtex main &&
pdflatex -halt-on-error main.tex &&
pdflatex -halt-on-error main.tex
```

## Citation and licensing

Cite Yuanhongde Wang using the preferred preprint citation in [CITATION.cff](CITATION.cff) (Zenodo DOI: [`10.5281/zenodo.24931561`](https://doi.org/10.5281/zenodo.24931561)). [Deposit metadata](.zenodo.json)

The Lean sources and verification code use Apache-2.0, matching OMA. The manuscript, bibliography, and PDF are © 2026 Yuanhongde Wang, licensed under CC BY 4.0. [Code license](LICENSE) · [Paper license](paper/LICENSE)
