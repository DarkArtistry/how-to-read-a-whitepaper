# How to Read a Whitepaper (with AI)

A five-pass method for reading research papers with the help of large language models. The method extends S. Keshav's classic three-pass approach [1] with structured prompt engineering principles from Anthropic's *Prompting 101* [2] and two new active-recall passes — *Teach* and *Revisit*.

**Central thesis:** *the LLM must teach the reader and then test the reader; passive summarization is a failure mode.*

---

## Contents

| File                                  | Description                                                  |
| ------------------------------------- | ------------------------------------------------------------ |
| `HowToReadAWhitepaperWithAI.md`       | Source markdown of the paper                                 |
| `HowToReadAWhitepaperWithAI.pdf`      | Rendered two-column whitepaper (7 pages, ACM-style)          |
| `build_paper.sh`                      | Build script that regenerates the PDF from the markdown      |
| `LICENSE`                             | MIT license                                                  |
| `README.md`                           | This file                                                    |

The reference work this method extends — S. Keshav's *How to Read a Paper* — is not bundled in the repo; see the link in the References section below.

---

## The method, at a glance

| Phase | Name      | Time              | What happens                                            |
| ----- | --------- | ----------------- | ------------------------------------------------------- |
| 0     | CALIBRATE | 5–10 min          | Configure the LLM as a tutor for *this* reader          |
| 1     | MAP       | ~15 min           | Bird's-eye scan and concept dependency graph            |
| 2     | WALK      | 60–90 min         | Socratic skim — LLM quizzes the reader per section      |
| 3     | DIG       | 2–6 hr            | Deep dive on key theorems with Socratic proof walkthroughs |
| 4     | TEACH     | ~60 min           | Reader explains the paper; LLM audits and red-teams     |
| 5     | REVISIT   | ~15 min, 3–7 days later | Spaced-recall quiz in a fresh session              |

Phases 1–3 are AI-augmented analogues of Keshav's original three passes. Phases 4 and 5 are the new contribution: the AI must teach the reader and then test the reader. See the paper for full prompt templates.

---

## Reading the paper

Open `HowToReadAWhitepaperWithAI.pdf` for the formatted version, or read `HowToReadAWhitepaperWithAI.md` directly if you prefer the source.

---

## Building the PDF

The PDF is regenerated from the markdown by `build_paper.sh`. The source markdown is never mutated; the build pipeline operates on temporary copies.

### Prerequisites

- `pandoc` (tested with version 2.12)
- A LaTeX distribution providing `xelatex` (MacTeX / TeX Live / MiKTeX) with the packages `tabularx`, `booktabs`, `listings`, `microtype`, `titlesec`, `enumitem`, `ragged2e`, `xcolor`
- `python3` (for the post-processor that adapts pandoc's LaTeX output for two-column layout)

### Build

```bash
./build_paper.sh
```

The script:

1. Prepends a YAML frontmatter block (title, author, abstract, LaTeX options) to a temporary copy of the markdown, with the body title block stripped to avoid duplication.
2. Runs `pandoc --listings` to produce LaTeX (`lstlisting` is used for code blocks so long lines wrap inside a column).
3. Post-processes the LaTeX with a small Python step:
   - Converts `longtable` (which is incompatible with `twocolumn` mode) into `tabularx` with `Y` (RaggedRight) columns wrapped in `table*` floats so tables span both columns.
   - Inlines the Appendix A index table at column width to prevent it from float-drifting onto a near-empty page.
4. Compiles via `xelatex` twice (so cross-references settle) and emits `HowToReadAWhitepaperWithAI.pdf`.

Output goes next to the script. Intermediate files use `mktemp` and are cleaned up automatically.

---

## Citing

If you find the method useful and want to cite it:

> Goh, K. *How to Read a Whitepaper (with AI): A Five-Pass Method for LLM-Augmented Research Reading.* 2026.

---

## References

[1] S. Keshav. *How to Read a Paper.* ACM SIGCOMM Computer Communication Review, 2007.
   <https://web.stanford.edu/class/ee384m/Handouts/HowtoReadPaper.pdf>

[2] C. Ryan and H. Moran. *Prompting 101.* Anthropic, May 2025.
   <https://www.youtube.com/watch?v=ysPbXH0LpIE>

---

## Author

Kenneth Goh Zhen Hao
ChainUp · ROAX
[`e0486543@u.nus.edu`](mailto:e0486543@u.nus.edu)
