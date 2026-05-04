#!/usr/bin/env bash
# Build the two-column ACM-style PDF from HowToReadAWhitepaperWithAI.md
# without mutating the source markdown.

set -euo pipefail

SRC="HowToReadAWhitepaperWithAI.md"
TMP_MD="$(mktemp -t htraw_build.XXXXXX).md"
TMP_TEX="$(mktemp -t htraw_build.XXXXXX).tex"
OUT="HowToReadAWhitepaperWithAI.pdf"
BUILD_DIR="$(mktemp -d -t htraw_pdf.XXXXXX)"

cleanup() { rm -f "$TMP_MD" "$TMP_TEX"; rm -rf "$BUILD_DIR"; }
trap cleanup EXIT

# Step 1: Build markdown with YAML frontmatter, body title block stripped.
cat > "$TMP_MD" << 'EOF'
---
title: "How to Read a Whitepaper (with AI)"
subtitle: "A Five-Pass Method for LLM-Augmented Research Reading"
author: |
  Kenneth Goh Zhen Hao \
  ChainUp $\cdot$ ROAX \
  \texttt{e0486543@u.nus.edu}
date: "May 2026"
abstract: |
  Reading research papers is a critical but rarely-taught skill. The classic three-pass method of Keshav [1] has been the de facto standard for two decades, prescribing a graduated read at increasing depth. The advent of capable large language models (LLMs) has not, on its own, improved how researchers read; the dominant pattern --- asking an LLM to "summarize this paper" --- produces fluent text but not durable understanding. We propose a five-pass method that integrates an LLM as a Socratic tutor and an adversarial reviewer rather than a summarizer. The first three passes correspond to Keshav's original passes, augmented with structured prompting techniques drawn from Anthropic's *Prompting 101* [2]. Two new passes --- *Teach* and *Revisit* --- force the reader to articulate, defend, and recall the paper's claims, addressing the central failure mode of LLM-assisted reading: the illusion of understanding. We provide concrete prompt templates for each pass, a catalog of anti-patterns, and adaptation guidance across theory, systems, survey, and cryptography papers. Our central thesis is operational: *the LLM must teach the reader and then test the reader; passive summarization is a failure mode.*
documentclass: article
classoption:
  - twocolumn
  - 10pt
geometry:
  - margin=0.75in
  - top=0.85in
fontfamily: times
colorlinks: true
linkcolor: black
urlcolor: blue
citecolor: blue
header-includes:
  - \setcounter{secnumdepth}{-1}
  - \usepackage{titlesec}
  - \titleformat{\section}{\normalfont\large\bfseries}{}{0em}{\MakeUppercase}
  - \titleformat{\subsection}{\normalfont\normalsize\bfseries}{}{0em}{}
  - \titlespacing*{\section}{0pt}{1.4ex plus 0.4ex}{0.6ex plus 0.2ex}
  - \titlespacing*{\subsection}{0pt}{1.0ex plus 0.3ex}{0.4ex plus 0.2ex}
  - \setlength{\columnsep}{0.28in}
  - \usepackage{microtype}
  - \usepackage{enumitem}
  - \setlist{nosep,leftmargin=1.4em}
  - \usepackage{booktabs}
  - \usepackage{array}
  - \usepackage{tabularx}
  - \usepackage{ragged2e}
  - \newcolumntype{Y}{>{\RaggedRight\arraybackslash}X}
  - \renewcommand{\arraystretch}{1.15}
  - \usepackage{xcolor}
  - \usepackage{listings}
  - \lstset{
      basicstyle=\footnotesize\ttfamily,
      breaklines=true,
      breakatwhitespace=false,
      breakindent=0pt,
      columns=fullflexible,
      keepspaces=true,
      frame=single,
      framesep=4pt,
      rulecolor=\color{black!30},
      xleftmargin=2pt,
      xrightmargin=2pt,
      showstringspaces=false,
      aboveskip=0.6em,
      belowskip=0.6em,
    }
---

EOF

awk '
  /^<div align="center">/ { in_title=1; next }
  in_title && /^<\/div>/  { in_title=0; next }
  in_title { next }
  /^## Abstract/ { in_abs=1; next }
  in_abs && /^---$/ { in_abs=0; next }
  in_abs { next }
  !seen_first_hr && /^---$/ { seen_first_hr=1; next }
  { print }
' "$SRC" >> "$TMP_MD"

# Step 2: Pandoc → .tex (so we can post-process for two-column compatibility).
# --listings makes pandoc emit lstlisting environments for code blocks; lstlisting
# wraps long lines reliably inside a column.
pandoc "$TMP_MD" \
  -o "$TMP_TEX" \
  --pdf-engine=xelatex \
  --standalone \
  --listings

# Step 3: Convert longtable → tabularx with column-fitting wrapped X columns,
# and convert verbatim → Verbatim with breaklines so code blocks fit a column.
python3 - "$TMP_TEX" << 'PYEOF'
import re, sys, pathlib
p = pathlib.Path(sys.argv[1])
src = p.read_text()

def repl_table(m):
    raw = m.group(1).strip()
    # Parse column count: count single-char cols (l/c/r/X) and p{...} groups.
    inner = re.sub(r"@\{[^}]*\}", "", raw.strip("{}"))
    cols = re.findall(r"p\{[^}]+\}|[lcrX]", inner)
    n = max(1, len(cols))
    # Use Y (RaggedRight wrapping) columns sized to span the full text width.
    new_spec = "{@{}" + ("Y" * n) + "@{}}"

    body = m.group(2)
    for cmd in ("endhead", "endfirsthead", "endfoot", "endlastfoot"):
        body = re.sub(rf"^\\{cmd}\s*$", "", body, flags=re.M)
    body = re.sub(r"^\\caption\{.*?\}\\\\\s*$", "", body, flags=re.M | re.S)
    body = re.sub(r"\n\s*\n+", "\n", body)

    # table* spans both columns at top/bottom of page in twocolumn layout —
    # the conventional academic-paper layout for tables that don't fit a column.
    return (
        "\\begin{table*}[!htbp]\n"
        "\\centering\\footnotesize\n"
        f"\\begin{{tabularx}}{{\\textwidth}}{new_spec}\n"
        f"{body.strip()}\n"
        "\\end{tabularx}\n"
        "\\end{table*}"
    )

src = re.sub(
    r"\\begin\{longtable\}\[\]?(\{[^}]*\})(.*?)\\end\{longtable\}",
    repl_table, src, flags=re.S,
)

# For the *last* table (the Appendix A index), rewrite it as inline tabularx
# at column width — this keeps it from float-drifting onto a near-empty page.
# The appendix table is short enough to fit in a single column at scriptsize.
last_iter = list(re.finditer(
    r"\\begin\{table\*\}\[!htbp\]\n\\centering\\footnotesize\n"
    r"\\begin\{tabularx\}\{\\textwidth\}(\{[^}]*\})(.*?)\\end\{tabularx\}\n"
    r"\\end\{table\*\}",
    src, flags=re.S,
))
if last_iter:
    m = last_iter[-1]
    colspec = m.group(1)
    body = m.group(2)
    inline = (
        "\\begin{center}\\scriptsize\n"
        f"\\begin{{tabularx}}{{\\columnwidth}}{colspec}{body}\\end{{tabularx}}\n"
        "\\end{center}"
    )
    src = src[:m.start()] + inline + src[m.end():]

p.write_text(src)
print("Tables rewritten; appendix table inlined; code blocks handled by lstlisting.")
PYEOF

# Step 4: Compile via xelatex (two passes to settle refs). xelatex may return
# nonzero on warnings; we check the output PDF instead.
cp "$TMP_TEX" "$BUILD_DIR/paper.tex"
( cd "$BUILD_DIR" && xelatex -interaction=nonstopmode paper.tex >/dev/null 2>&1 ) || true
( cd "$BUILD_DIR" && xelatex -interaction=nonstopmode paper.tex >/dev/null 2>&1 ) || true

if [ ! -f "$BUILD_DIR/paper.pdf" ]; then
  echo "Build failed. Latest xelatex log:" >&2
  tail -40 "$BUILD_DIR/paper.log" >&2 || true
  exit 1
fi

cp "$BUILD_DIR/paper.pdf" "$OUT"
echo "Built: $OUT ($(du -h "$OUT" | cut -f1))"
