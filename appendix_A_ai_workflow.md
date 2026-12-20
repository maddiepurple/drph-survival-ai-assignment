# Appendix A: AI workflow

*Draft prepared with the AI assistant; to be reviewed and edited by the group.*

## 1. Project environment

| Component | Setup |
|---|---|
| AI assistant | Claude Code (Anthropic), in the Claude desktop app's **Code** tab. Model: Claude Opus 5.5 (`claude-opus-5-5`) |
| Interface | Agentic chat: the assistant reads files, runs R and Quarto commands on the local machine through its shell tool, and edits files directly. Every step was reviewed in the chat |
| Operating system | Windows 10 |
| Analysis software | R 4.5.1 with `haven`, `tidyverse`, `here`, `gtsummary`, `survival`, `ggsurvfit`, `broom`, `mfp` |
| Reporting | Quarto, `analysis.qmd` rendered to self-contained HTML |
| Version control | Git, plus the GitHub CLI to create the public repository |

**File organisation.** There is one project folder. The report source (`analysis.qmd`) sits at the root. The synthetic data are in `data/`, the generator script is in `R/`, and the skill is in `.claude/skills/cox-survival/`. The real data file and the course materials also sit in the folder, but `.gitignore` keeps them out of the repository.

## 2. Context given to the AI

- **Assignment brief** (`drph_survival_ai_assignment.pdf`): the required report sections, the rubric and the repository rules.
- **Course materials:**
  - the lecture notes (`04_survival_analysis.pdf`);
  - two practicals (`05_`, `06_`);
  - the 2026 course notes (https://drkamarul.github.io/Survival-Analysis-2026/).
- **Two extra web pages** named in the first prompt (R Views, DataCamp).
- **Our linear regression skill** (the "RREAAAPP" outline) as a template.
- **The skill file** `SKILL.md`, which the AI wrote with us. It carries the instructions into every later step: use only the given sources, copy methods but not numbers from the 2026 notes, never paste data rows into chat, never commit the real `.sav` file.

**Data confidentiality.**

- The dataset is de-identified: no names or dates, and a sequential ID only.
- The real data stayed on our computer. The AI ran R locally and saw only variable names, labels, counts and model output, never individual rows. All check code was written to print aggregates.
- Aggregate outputs did pass through the AI service as part of the conversation.
- The real `.sav` file is excluded by `.gitignore`. A **synthetic dataset** (`R/make_synthetic_data.R`) was simulated, not resampled from real rows, so the code can be run publicly.
- Before pushing, all committed files were scanned for names, email addresses, local paths and secrets.

## 3. Prompting strategy

We used **plan first, then gated execution**:

1. **Build the instructions before any analysis.** The first prompt asked for a skill, not results, and explicitly said *"do not execute yet, ask me questions until you understand"*. The AI asked four rounds of multiple-choice questions before writing anything:
   - packaging (a single skill);
   - Kaplan–Meier included;
   - handling of "Unknown" categories;
   - categorical vs numeric covariates;
   - selection method and interactions;
   - what to do if PH is violated;
   - where the Assumptions step goes, and how to publish.
2. **Source control.** When an outside list of assumptions was pasted in, we asked the AI to check it against the lecture notes. It sorted each item into "in the course materials" or "outside source" and dropped the outside content.
3. **Iterate on the instructions.** After pointing it to the 2026 course notes, we asked for *"the best assumptions derived from this materials and prev ones"*. The skill was then updated: p < 0.20 screening, `ggsurvfit`, four `cox.zph` transforms, Grønnesby–Borgan test, influence analysis that keeps all patients.
4. **One step per prompt.** Execution ran as *"Start step 1"* … *"Start step 8"*. After each step the AI showed the key output and stopped for review. Whenever the data contradicted an earlier decision, the AI stopped and asked again (for example, the "Unknown" codes did not exist in the file, and there were only 72 deaths).

**Key prompts** (verbatim, from the user):

> 1. "create skills for my assignment- to run cox proportionate hazard regression using data breast cancer..read the documents i provide and create suitable skills following the example i gave for linear regression- follow the RREAAPP format but tailor according to survival analysis, do not execute yet, ask me questions until you understand, i want simple easy set of skills … ensure the assumptions following the lecture notes i provide, only use given references"
> 2. "check this assumptions" (with a pasted list from outside sources)
> 3. "https://drkamarul.github.io/Survival-Analysis-2026/ read the material- give the best assumptions derived from this materials and prev ones"
> 4. "Update assumptions + 2026"
> 5. "Start step 4" (one of eight step prompts)

The sanitised prompt transcript is in the sub-appendix (`appendix_A_prompt_transcripts.md`).

4. **Simplify after peer comparison.** After comparing our work with two group members' versions, we asked for the skill to be *"easy and has human in the loop- not too complicated"*. The revised skill is shorter, and every step now ends with a written **Human check** (for example, "do the counts after recoding match the raw counts?") before the AI may continue.

## 4. Workflow architecture

```mermaid
flowchart TD
    subgraph Inputs
      A1[Assignment brief + rubric]
      A2[Lecture notes 2018 + practicals]
      A3[2026 course notes - web]
      A4[Linear regression RREAAAPP example]
    end
    A1 & A2 & A3 & A4 --> B[Clarifying Q&A<br/>4 rounds of questions]
    B --> C[["Skill: cox-survival/SKILL.md<br/>(RREAAAPP instructions)"]]
    C --> S1[1 Reason<br/>objectives, t0, censoring]
    S1 --> S2[2 Read<br/>haven, factors, Unknown level]
    S2 --> S3[3 Explore<br/>checks, Table 1, KM, log-rank]
    S3 --> S4[4 Analyze<br/>purposeful selection, interaction]
    S4 --> S5[5 Assumptions<br/>censoring, mfp, cox.zph]
    S5 --> S6[6 Assessment<br/>influence, GOF, Cox-Snell]
    S6 --> S7[7 Presentation<br/>5-section report, 991 words]
    S7 --> S8[8 Publish<br/>synthetic data, README, GitHub]
    D[(Real .sav<br/>local only)] -.read by R.-> S2
    S1 & S2 & S3 & S4 & S5 & S6 & S7 --> Q{Human review<br/>after each step}
    Q -- correction --> C
    S8 --> R[(Public GitHub repo)]
```

**Design choices and why we made them.**

- **One skill instead of several agents.** The task is a fixed sequence in which each step depends on the last. A single skill with eight ordered steps keeps the method in one auditable file (`SKILL.md`, in the repository), and it can be rerun one step at a time.
- **Human checkpoint after every step.** The rubric holds us responsible for every number. Pausing after each step let us catch problems early, for example the missing "Unknown" codes and the small number of events.
- **Subagent and tools.**
  - One web-fetch subagent was used to read the 2026 course site. It returned only page titles, because the pages are large. It did not invent the content, and the AI then downloaded the raw pages with `curl` instead.
  - Other tools: the shell (R, Quarto), the built-in browser and PNG exports to check the figures, and the GitHub CLI.
- **Publishing.** The GitHub CLI login was not finished, so the assistant created the repository using the user's existing Git credential (stored by Git Credential Manager), with the user's go-ahead. The credential was not shown or saved anywhere new.
