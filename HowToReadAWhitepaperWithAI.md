<div align="center">

# How to Read a Whitepaper (with AI)

***A Five-Pass Method for LLM-Augmented Research Reading***

**Kenneth Goh Zhen Hao**  
ChainUp · ROAX  
`e0486543@u.nus.edu`

*May 2026*

</div>

---

## Abstract

Reading research papers is a critical but rarely-taught skill. The classic three-pass method of Keshav [1] has been the de facto standard for two decades, prescribing a graduated read at increasing depth. The advent of capable large language models (LLMs) has not, on its own, improved how researchers read; the dominant pattern — asking an LLM to "summarize this paper" — produces fluent text but not durable understanding. We propose a five-pass method that integrates an LLM as a Socratic tutor and an adversarial reviewer rather than a summarizer. The first three passes correspond to Keshav's original passes, augmented with structured prompting techniques drawn from Anthropic's *Prompting 101* [2]. Two new passes — *Teach* and *Revisit* — force the reader to articulate, defend, and recall the paper's claims, addressing the central failure mode of LLM-assisted reading: the illusion of understanding. We provide concrete prompt templates for each pass, a catalog of anti-patterns, and adaptation guidance across theory, systems, survey, and cryptography papers. Our central thesis is operational: *the LLM must teach the reader and then test the reader; passive summarization is a failure mode.*

**Categories and Subject Descriptors:** I.2.7 [Artificial Intelligence]: Natural Language Processing — *language models*; A.1 [Introductory and Survey]; K.3.1 [Computers and Education]: Computer Uses in Education.

**General Terms:** Documentation, Human Factors, Methodology.

**Keywords:** paper reading, prompt engineering, large language models, active recall, Feynman technique, Socratic tutoring, AI-augmented learning.

---

## 1. INTRODUCTION

Researchers spend a substantial fraction of their working lives reading papers. The skill is rarely taught, and the gap between novice and expert readers is large. To address this, Keshav published a one-page note entitled *"How to Read a Paper"* [1], introducing the *three-pass approach*: a quick scan (5–10 minutes), a content-grasping read (~1 hour), and a deep re-implementation read (4–5 hours). The method has remained influential because it is simple and it works.

Two developments since 2007 motivate revisiting the method. First, large language models (LLMs) have become capable of ingesting an entire technical paper, answering questions about it, and sustaining extended dialogue at near-expert level on common subdomains. Second, *prompt engineering* has matured into a structured empirical discipline. Anthropic's *Prompting 101* [2] formalizes a ten-part prompt structure — role, background, rules, examples, request, step-by-step thinking, output format, prefill — and treats prompt design as an iterative test-and-refine loop.

Neither development, by itself, improves how researchers read. The dominant pattern in casual practice — pasting a PDF and asking an LLM to "summarize this paper" — produces fluent prose that the reader has not earned. The reader feels informed; days later, they cannot reconstruct the paper's claims under questioning. We refer to this failure mode as the **illusion of understanding**, and we treat it as the central problem the method must solve.

We propose a *five-pass method* that uses LLMs not as summarizers but as Socratic tutors and adversarial reviewers. The first three passes preserve Keshav's structure — bird's-eye view, content read, deep dive — but augment each with a precise prompt template. Two new passes, *Teach* and *Revisit*, are designed to break the illusion: the reader must articulate the paper's contribution to the LLM, defend it under adversarial questioning, and recall it after a delay.

Our central thesis is operational: **the LLM must teach the reader and then test the reader; passive summarization is a failure mode.** Every prompt template in this paper is engineered to enforce this discipline.

The remainder of the paper is organized as follows. Section 2 recaps Keshav's three-pass baseline. Section 3 characterizes the shift in the cost structure of reading that LLMs introduce. Section 4 presents the five-pass method together with prompt templates. Section 5 catalogs anti-patterns. Section 6 discusses adaptation by paper type. Section 7 discusses limitations and open questions. Section 8 surveys related work. Section 9 concludes.

---

## 2. THE THREE-PASS BASELINE

We briefly recap Keshav's method [1] for completeness; readers familiar with the original may skip this section.

**The first pass** is a 5- to 10-minute scan: title, abstract, introduction, section headings, and conclusion. At its end, the reader should be able to answer the *five Cs* — Category, Context, Correctness (high-level), Contributions, and Clarity — and decide whether further passes are warranted.

**The second pass** takes approximately one hour. The reader reads the body carefully but ignores proofs. They examine figures and tables, mark references for later, and grasp the paper's claims with supporting evidence.

**The third pass** takes four to five hours for an experienced reader and aims at *virtual re-implementation*: the reader makes the same assumptions as the authors and recreates the result mentally. Comparison of the recreation with the actual work surfaces hidden assumptions, missing citations, and the paper's strong and weak points.

The method has two enduring strengths. First, each pass terminates cleanly: the reader can stop after Pass 1 if the paper is irrelevant, after Pass 2 if it is interesting but not central, and only the most important papers receive Pass 3. Second, it was designed for a solo reader with a notebook — an environment which, in 2007, was a fair model of how reading happened.

---

## 3. WHY AI CHANGES THE PROBLEM

The cost structure of reading has shifted. Five operations that were previously expensive in solo reading become cheap when an LLM is in the loop:

| Cost dimension       | Solo reader                       | AI-augmented reader                |
| -------------------- | --------------------------------- | ---------------------------------- |
| Vocabulary lookup    | minutes per term                  | seconds; in context                |
| Prerequisite recap   | hours digging through references  | minutes; on demand                 |
| Concept analogies    | hard to find on demand            | abundant; reader chooses mapping   |
| Active recall        | requires a study partner          | the LLM *is* the partner           |
| Adversarial review   | requires a senior peer            | the LLM plays reviewer             |

The first three reductions are useful but not transformative; a determined solo reader could approximate them with reference managers, glossaries, and patient note-taking. The last two are *qualitatively* different. Active recall — being asked questions about material one has just read — was historically available only with a study partner. Adversarial review — being attacked on one's understanding by a knowledgeable critic — was historically available only at conferences and seminars. An LLM provides both on demand.

This is the lever the new method pulls. The first three passes (Map, Walk, Dig) take Keshav's passes and inject targeted LLM assistance at the points of highest leverage. The two new passes (Teach, Revisit) operationalize active recall and adversarial review at a frequency that was previously impossible.

A central pitfall threatens the entire approach. An LLM is a fluent conversational partner, and fluency is easily mistaken for understanding. If the LLM does the talking, the reader has not learned. The method is engineered to invert this default: **the LLM should ask, and the reader should answer.**

---

## 4. THE FIVE-PASS METHOD

### 4.1 Overview

The passes are labeled by mnemonic verbs. A one-time setup phase (CALIBRATE) precedes the five reading passes proper:

| Phase  | Name      | Goal                                                            | Time      |
| ------ | --------- | --------------------------------------------------------------- | --------- |
| 0      | CALIBRATE | LLM configured as tutor for *this* reader and *this* paper      | 5–10 min  |
| 1      | MAP       | Bird's-eye scan and concept dependency graph                    | ~15 min   |
| 2      | WALK      | Section-by-section read with Socratic quizzing                  | 60–90 min |
| 3      | DIG       | Deep dive on key theorems with proof walkthroughs               | 2–6 hr    |
| 4      | TEACH     | Reader's explanation audited and red-teamed by the LLM          | ~60 min   |
| 5      | REVISIT   | Delayed spaced-recall quiz, in a fresh session                  | ~15 min   |

Phases 1–3 are AI-augmented analogues of Keshav's original three passes. Phases 4 and 5 are the new contribution. A useful framing is that the first three passes are *input* and the last two are *output*: it is in articulation and recall that understanding compounds.

### 4.2 Prompting principles

The prompt templates that follow embody ten principles distilled from [2]:

1. **Role and task context first.** The LLM is told it is a tutor in a specific field, not a generic summarizer.
2. **Background before request.** The paper and reader background are supplied before any question is asked.
3. **XML delimiters.** Sections of the prompt are wrapped in XML-style tags (`<paper>`, `<my_background>`, `<task>`); Claude is trained to respect such structure.
4. **Examples beat descriptions.** Where a particular form of explanation is desired, an example is supplied.
5. **Confidence calibration.** The LLM is instructed to mark uncertainty explicitly, which empirically reduces hallucination.
6. **Quotes before answers.** For factual claims about the paper, the LLM is required to surface a verbatim quote and answer using only that quote.
7. **Reasoning before output.** For derivations, the LLM is asked to think step by step before stating a conclusion.
8. **Specified output format.** Markdown, table, or XML is explicitly requested.
9. **Prefill where appropriate.** The assistant turn is pre-seeded with the desired opening (e.g. `<calibration>`).
10. **Empirical iteration.** A failing answer is treated as a failing prompt; the prompt is refined rather than the answer argued.

These ten principles are not novel to this paper; they are an applied distillation of [2]. Their contribution here is in their composition into reading-specific templates.

### 4.3 Phase 0 — CALIBRATE: configure the LLM as a tutor

**Goal.** Replace "generic helpful assistant" with "a tutor who knows your background, the paper, and what you want from it."

**Procedure.** Open a fresh chat (Claude with extended thinking enabled is recommended for theorem-heavy papers). Attach the PDF. Run the calibration prompt below once, at the top of the session.

**LLM output.** A short report-back confirming what it has inferred about the reader, what it can see in the paper, and what it cannot yet evaluate. This pins context for every later prompt in the session.

**Why it works.** The accident-form demonstration in [2] showed that the same input PDF and the same model produce qualitatively different outputs as the role specification tightens. Whitepapers are no exception.

**Prompt template.**

```text
<role>
You are a research tutor specialized in <YOUR FIELD>. Your job is not
to summarize papers for me. Your job is to teach me how to read this
paper, and then test me on it. Push back when I am unclear or wrong.
</role>

<my_background>
- I have <X> years of experience in <FIELD>.
- I have read <KEY PAPERS YOU'VE READ>.
- I have NOT read <PAPERS YOU HAVEN'T>.
- My goal in reading this paper is <e.g. "decide whether to use this
  protocol in production">.
</my_background>

<paper>
[PDF attached]
</paper>

<rules>
- If a question requires information not in the paper, say so explicitly.
- If you are not fully confident in a claim, say so and explain why.
- When citing the paper, quote the exact line and give the section number.
- Do not invent references that do not appear in the paper.
- Use LaTeX for math. Use plain prose for intuition.
</rules>

<task>
Before we begin, do three things:
1. Confirm what the paper is, in 2–3 sentences, in your own words.
2. List the top 5 prerequisite concepts I will need, given my background.
   For each, tell me whether you think I already have it, or whether I
   will need a primer.
3. Tell me what aspects of the paper you cannot evaluate from the PDF
   alone (e.g. missing context, undefined symbols on first scan).
Wrap your response in <calibration> ... </calibration>.
</task>
```

**Self-check.** The reader should *disagree* with at least one item in the LLM's report-back, or feel surprised by one item. Total agreement is a signal of sycophancy and should be challenged.

### 4.4 Phase 1 — MAP: bird's-eye view and concept graph

**Goal.** Recover Keshav's first pass — the *five Cs* — and additionally produce a concept dependency graph that triages prerequisites.

**Procedure.** The reader first reads the title, abstract, headings, and conclusion *unaided*, for about five minutes. Only then is the MAP prompt issued. The unaided read is non-negotiable: an LLM-supplied frame contaminates the reader's own first impression and is difficult to undo.

**LLM output.** The five Cs; a list of 8–15 important concepts with their interdependencies; a triage of those concepts against the reader's background; and a recommended reading path through the paper, which need not match the authors' section order.

**Why it works.** Without a concept graph, a reader stalls on the first unfamiliar term and reads sequentially regardless of dependencies. With one, the reader can defer non-blocking concepts and prioritize prerequisites.

**Prompt template.**

```text
<task>
Treating the paper as a whole, produce a "reading map" with four parts:

1. <five_cs> — Keshav's five Cs:
   - Category: theory / system / measurement / survey?
   - Context: what literature does it sit in?
   - Correctness: do the assumptions look valid (high level)?
   - Contributions: what are the specific new claims?
   - Clarity: is it well written?

2. <concept_graph> — list the 8–15 most important concepts. For each,
   give one line of definition AND list which other concepts in your
   list it depends on. Format:
     - ConceptA (depends on: ConceptB, ConceptC) — definition.

3. <prereq_triage> — given my background, classify each concept as:
   "I already know this", "I need a 5-minute primer", or
   "I need to read another paper first".

4. <reading_path> — the recommended order to read the sections of
   THIS paper, given my background. It does NOT have to be the
   author-supplied order.

Use exact section numbers from the paper. Find quotes to support
each claim about contributions. If you cannot find a quote, say so.
</task>
```

**Self-check.** The reader should be able to answer, in one sentence each, *what does this paper claim, and against which baselines?* If not, the prompt is rerun with the gap stated explicitly.

### 4.5 Phase 2 — WALK: Socratic skim

**Goal.** Read the paper end-to-end at medium depth. Crucially, instead of asking the LLM to summarize each section, the LLM is asked to *quiz* the reader after each section.

**Procedure.** For each section of the reading path produced in Phase 1, the reader (i) reads the section unaided and takes brief notes, (ii) issues the WALK prompt, (iii) answers the questions in chat without referring back to the paper, and (iv) is graded.

**LLM output.** Per section: three questions of escalating Bloom's-taxonomy depth — recall, understanding, application — followed by graded feedback that identifies the specific misconception, not merely the score.

**Why it works.** This pass is the operational core of the method. It forces *active recall*, the cognitive mechanism by which short-term comprehension is converted to durable memory. Without it, a reader emerges from the paper feeling informed and discovers, three days later, that nothing has been retained.

**Prompt template (run once per section).**

```text
<task>
I just finished reading Section <N>: <SECTION TITLE>.

Quiz me. Generate exactly 3 questions, in increasing difficulty:
  Q1 — Recall. A factual question with a verbatim or near-verbatim
       answer in the section.
  Q2 — Understanding. A question that requires me to put the
       section's idea in my own words, or to explain WHY a
       definition is the way it is.
  Q3 — Application. A question that asks me to apply the section's
       idea to a slightly different setting, or to predict what
       would happen if a parameter changed.

Number them. Do NOT give the answers up front. Wait for my responses.

After I respond, grade me as follows:
  - For each question, say "correct", "partially correct", or
    "incorrect".
  - For partial / incorrect answers, give the answer with a quote
    from the paper.
  - Identify the SPECIFIC misconception, not just the score.
  - End with one follow-up question if I had any misconception.

Wrap each round in <quiz> ... </quiz>.
</task>
```

**Self-check.** The reader should achieve at least 2 of 3 on Q1+Q2 per section. Sustained underperformance across three consecutive sections indicates that Phase 1 prerequisites were skipped; the reader should return to MAP.

### 4.6 Phase 3 — DIG: deep dive with Socratic proof walkthroughs

**Goal.** Recover Keshav's third pass — challenge every assumption, walk through every key proof — but with an LLM acting as a Socratic prover rather than an explainer.

**Procedure.** For each theorem or lemma identified in Phase 2 as central, the reader issues the DIG prompt. The LLM scaffolds the proof but does not produce its steps. The reader produces each step; the LLM verifies, hints when stuck, and supplies the step only after two failed attempts, with a citation to the paper.

**LLM output.** A scaffold and a sequence of hints. Crucially, *not* a complete proof.

**Why it works.** Mathematical understanding is produced, not received. Reading a proof at any depth is not the same as constructing it. The DIG prompt explicitly inverts the default LLM behavior — withholding the next step — to force production.

**Prompt template.**

```text
<task>
I want to deeply understand <THEOREM N.M / LEMMA N.M / PROOF OF X>
in Section <N>.

Run a Socratic walkthrough with these rules:

1. First, restate the theorem in your own words and confirm I agree.
2. Then ask me what I think the FIRST step of the proof should be.
3. For each step, do not give me the next step. Instead:
   - If my step is correct, confirm and ask me for the next one.
   - If my step is wrong, do NOT give the right step. Give a hint
     that points toward it. Ask me to try again.
   - If I am stuck after 2 hints, give the step but explain WHY it
     is the right move, citing a quote from the paper.
4. After we finish, ask me one robustness question: "what if
   assumption X were weaker — would the proof still go through?"
   Push me to find where the assumption is used.

Do not answer questions I have not asked. Do not skip ahead.

Begin with the restatement.
</task>
```

**Self-check.** At the end of a DIG session, the reader should be able to draw the proof structure on a whiteboard without referring to the paper. Failure to do so indicates that comprehension was cached, not produced; the session is repeated.

### 4.7 Phase 4 — TEACH: Feynman articulation and adversarial review

**Goal.** Confirm that the reader can explain the paper to a non-reader (Feynman technique) and that the explanation survives hostile questioning (adversarial review).

**Procedure.** The reader selects the *single* main contribution of the paper and types a five-minute explanation as if to a colleague who has not read the paper. The TEACH prompt then runs in two stages: (i) a comprehension audit comparing the explanation to the paper, and (ii) a sequence of five attacks of escalating difficulty from a simulated program-committee reviewer.

**LLM output.** A four-way classification of the reader's explanation (correct / incorrect / missing / vague), followed by five adversarial attacks and per-attack evaluation of the reader's defense.

**Why it works.** This is where casual claims of comprehension fail. A reader may have read every line; whether they can survive a hostile question is a separate test. Articulation forces the reader to commit to specific claims, which then become attack surfaces.

**Prompt template.**

```text
<my_explanation>
[Reader pastes a 5-minute explanation here.]
</my_explanation>

<task>
Run two stages.

STAGE 1 — Comprehension audit. Compare my explanation to the paper:
  - <correct> — claims I made that are correct, with paper quotes.
  - <incorrect> — claims I made that are wrong, with the actual claim.
  - <missing> — important points I did NOT mention. Rank by importance.
  - <vague> — claims that are technically right but too vague to
    defend in a review.

STAGE 2 — Adversarial review. Now play a skeptical PC member at a
top venue. Generate 5 attacks on the contribution, in order:
  1. A nitpick on definitions.
  2. A challenge to a stated assumption.
  3. A challenge to one of the empirical claims.
  4. A challenge to the comparison with prior work.
  5. A "so what" challenge — why does this matter?

After each attack, wait for my response. Then evaluate whether the
response (a) directly answers the attack, (b) cites the paper or
invents claims, (c) would satisfy the PC member. If weak, push back
once more.

Be tough. The point is to find the cracks before a real reviewer does.
</task>
```

**Self-check.** The reader should fail at least one of the five attacks. A perfect defense indicates an over-soft simulation; the prompt is rerun with explicit instruction to be more aggressive.

### 4.8 Phase 5 — REVISIT: spaced recall

**Goal.** Convert short-term comprehension into long-term memory using spaced repetition.

**Procedure.** Three to seven days after Phase 4, in a *fresh* chat session (the prior session is not continued), the reader re-attaches the paper and runs the REVISIT prompt. The fresh session is critical: it prevents leaning on prior conversational context and approximates true recall.

**LLM output.** A 10-question quiz mixing recall, understanding, application, and connection-to-other-work, followed by graded feedback and per-weakness study recommendations.

**Why it works.** Spaced repetition increases long-term retention substantially relative to a single-session read. The fresh session enforces that recall, not retrieval-from-history, is what is being tested.

**Prompt template.**

```text
<paper>
[Re-attach the paper. Context is gone in a fresh chat.]
</paper>

<my_prior_familiarity>
I read this paper <N> days ago using the five-pass AI-assisted
method. I want a delayed recall quiz to test what stuck.
</my_prior_familiarity>

<task>
Generate a 10-question quiz, distributed as:
  - 3 recall (basic facts, definitions, parameters)
  - 4 understanding (why are things the way they are)
  - 2 application (predict behavior under modified assumptions)
  - 1 connection (how does this relate to <NEAREST RELATED PAPER>)

Number the questions. Do NOT give the answers up front. Wait for
my responses.

After I respond to all 10, grade each, identify which question types
I am weakest on, and give me a one-line study recommendation for
each weak area.
</task>
```

**Self-check.** A score of at least 7 out of 10 indicates durable comprehension. Below this threshold, the reader returns to Phase 3 on the weak areas.

---

## 5. ANTI-PATTERNS

We identify seven failure modes characteristic of casual LLM-assisted reading. Each is paired with the corrective practice prescribed by the method.

| Anti-pattern                              | Why it fails                                                                | Corrective                                                  |
| ----------------------------------------- | --------------------------------------------------------------------------- | ----------------------------------------------------------- |
| "Just summarize this paper for me."       | Produces fluent text the reader has not earned; builds illusion.            | Use the WALK and TEACH prompts; force the LLM to ask.       |
| Skipping the unaided first read.          | The LLM's frame contaminates the reader's own first impression.             | Always read title, abstract, headings, conclusion unaided.  |
| Trusting unquoted claims.                 | LLMs hallucinate references, theorem statements, and parameters.            | Require verbatim quotes for factual claims; if no quote, no claim. |
| One giant prompt.                         | Long, unstructured prompts violate the delimiter principle of [2].          | Split per phase; use XML tags.                              |
| Continuing a stale session.               | Context drifts; the LLM conflates papers across long sessions.              | A fresh session for Phase 0 and (mandatorily) for Phase 5.  |
| Reading without writing.                  | Silent comprehension is not durable comprehension.                          | Phase 4 forces articulation; do not skip.                   |
| Trusting LLM arithmetic and algebra.      | Symbolic edge cases fail unpredictably.                                     | Re-derive on paper; the LLM's role is Socratic, not calculator. |

---

## 6. ADAPTING THE METHOD TO PAPER TYPE

The method is parameterized: not every paper warrants every pass at full depth. The table below gives heuristics by paper type.

| Paper type                            | Spend extra time on                              | Save time on                  |
| ------------------------------------- | ------------------------------------------------ | ----------------------------- |
| Theory paper (proof-heavy)            | Phase 3 — proof walkthroughs                     | Phase 1 — narrow literature   |
| Systems paper (implementation-heavy)  | Phase 2 — design rationale; Phase 4 — evaluation | Phase 3 — fewer formal proofs |
| Survey paper                          | Phase 1 — concept graph; Phase 5 — connections   | Phase 3 — no central proofs   |
| Cryptography / IOP paper              | Phase 0 — heavy prerequisites; Phase 3 — soundness | (none — full method)        |

In all cases, Phases 4 and 5 are the easiest passes to skip — and the most quickly punished when skipped. We urge readers not to skip them.

---

## 7. DISCUSSION

We discuss three limitations of the proposal and three directions for further work.

**Empirical validation.** The method is, at the time of writing, a structured proposal grounded in cognitive-science principles — active recall, the testing effect, spaced repetition, the Feynman technique — and in the prompt-engineering practice of [2]. We have not yet conducted a controlled study comparing five-pass reading with three-pass reading or with passive LLM summarization. The natural design is a within-subject crossover with a delayed comprehension test, and we invite such work.

**Domain dependence.** The method is designed with technical papers in mind, particularly theorem-proof, systems, and cryptography work. Adaptation to humanities or qualitative empirical scholarship likely requires substantial adjustment to the WALK and DIG prompts, where the notion of a "correct answer" is less well-defined.

**Tooling brittleness.** The prompt templates assume an LLM with a long context window, the ability to ingest PDFs, and stable behavior under the role-and-rule pattern of [2]. Specific phrasings will degrade as models change. Following [2], we treat the templates as starting points for empirical refinement and not as fixed artifacts.

**Future work.** First, the WALK prompt could be enhanced with adaptive difficulty, where Q3 is replaced by a more challenging variant if the reader passes Q1 and Q2 cleanly. Second, the REVISIT phase invites a tooling layer — a lightweight scheduler that maintains a queue of papers and surfaces them on a spaced-repetition curve. Third, the method as a whole is naturally instrumented: per-pass scores, time-on-task, and weakness diagnostics could form the basis for a longitudinal study of reader development.

---

## 8. RELATED WORK

The work most directly antecedent to ours is Keshav [1], whose three-pass method we extend rather than replace. We preserve the staged, terminate-early structure of [1] and graft onto it the prompt-structuring practice of [2]. We are not aware of prior published work that explicitly composes structured prompt engineering with classical paper-reading methodology.

The cognitive-science literature underwriting our two new passes is well established. Active recall and the *testing effect* — the finding that retrieval practice produces stronger long-term retention than re-reading — are robust empirical results. Spaced repetition has a long empirical history. The *Feynman technique* — explaining a concept in plain language to expose gaps — is folk wisdom with broad practitioner uptake. We do not add new findings to these literatures, but rather a new packaging that brings them within reach of a researcher reading a paper alone with an LLM.

On the LLM side, *Prompting 101* [2] is a representative public summary of structured prompting practice; the role-context-rules-examples-task pattern we use throughout is its direct application.

---

## 9. CONCLUSION

We have proposed a five-pass method for reading research papers, augmenting Keshav's three-pass approach [1] with structured prompt engineering [2] and two new passes — *Teach* and *Revisit* — designed to enforce active recall and adversarial review. Our central thesis is that the LLM must teach the reader and then test the reader; passive summarization produces only the illusion of understanding. We have provided concrete prompt templates for each pass, an anti-pattern catalog, and per-paper-type adaptation guidance.

We invite the community to test, refine, and contribute back to this method, in the spirit of Keshav's original "living document" intent [1].

---

## ACKNOWLEDGMENTS

We thank S. Keshav for the original three-pass method, and the Anthropic Applied AI team for *Prompting 101*. The development of this document made use of Claude as a drafting and critique partner — an instance, we hope, of the method working on itself.

---

## REFERENCES

[1] S. Keshav. *How to Read a Paper.* ACM SIGCOMM Computer Communication Review, 2007. <https://web.stanford.edu/class/ee384m/Handouts/HowtoReadPaper.pdf>

[2] C. Ryan and H. Moran. *Prompting 101.* Anthropic, May 2025. <https://www.youtube.com/watch?v=ysPbXH0LpIE>

---

## APPENDIX A — QUICK PROMPT INDEX

For readers who have internalized the method and want only the templates.

| Phase         | Purpose                                        | Key prompt fields                                                          |
| ------------- | ---------------------------------------------- | -------------------------------------------------------------------------- |
| 0 — Calibrate | Pin role, background, paper, rules             | `<role>`, `<my_background>`, `<paper>`, `<rules>`, `<task>`                |
| 1 — Map       | Five Cs, concept graph, reading path           | `<task>` with `<five_cs>`, `<concept_graph>`, `<prereq_triage>`, `<reading_path>` |
| 2 — Walk      | Per-section quiz of three escalating questions | `<task>` with Q1/Q2/Q3, then graded feedback                               |
| 3 — Dig       | Socratic proof walkthrough                     | `<task>` with no-spoiler rule, hint-on-stuck rule                          |
| 4 — Teach     | Feynman audit + five adversarial attacks       | `<my_explanation>`, two-stage `<task>`                                     |
| 5 — Revisit   | Delayed 10-question quiz, fresh session        | `<paper>` re-attached, `<my_prior_familiarity>`, mixed quiz                |
