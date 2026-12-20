# Appendix B: Evaluation of the AI-assisted report

*Draft prepared with the AI assistant; the group must review it, add its own independent checks, and adjust the scores.*

## 1. Verification strategy

We treated every AI output as unverified until it passed at least one of the checks below.

| # | Check | What it guards against | How it was applied |
|---|---|---|---|
| V1 | **Source restriction** | Hallucinated or outside methods | The skill allows only the course materials and two named web pages. A pasted list of assumptions was checked item by item against the lecture notes, and outside-only content was dropped |
| V2 | **Look at raw data before coding** | Wrong coding assumptions | Raw SPSS codes were tabulated before the Read code was written |
| V3 | **Reconcile counts** | Recoding errors | Factor counts after recoding were compared with the raw tabulation (e.g. 72 deaths, 287 unknown grade) |
| V4 | **Internal consistency checks** | Data-entry errors | `pathscat` against `pathsize`, `ln_yesno` against `lnpos`, impossible values, duplicate IDs |
| V5 | **Alternative methods for the same question** | Conclusions that depend on one test | Log-rank vs Peto–Peto; PH under four time transforms; linearity by martingale residuals *and* fractional polynomials; model refitted without influential patients |
| V6 | **Hand calculation** | Software or transcription errors | HR and 95% CI recalculated from b and SE: exp(1.2011) = 3.32 (2.03–5.44) and exp(0.8097) = 2.25 (1.40–3.62), both matching the table. Also 72/1,207 = 6.0% and 72/56,676 × 1,000 = 1.27 |
| V7 | **Check text against figures** | Prose that does not match the output | Each figure was viewed (browser pane or exported PNG) and compared with the sentence describing it |
| V8 | **Independent re-run** | Code that runs only on the author's machine or data | Rendered from scratch on the real data and on the synthetic data (`USE_SYNTHETIC=1`) |
| V9 | **Privacy scan** | Leaking data or secrets | Every committed file was searched for names, email addresses, local paths, keys and tokens, and the HTML was checked for individual rows |

## 2. Findings: errors, weaknesses and risky suggestions

| # | Problem found | Found by | Fix |
|---|---|---|---|
| F1 | The SPSS labels declared "Unknown" codes (ER/PR = 2, grade = 4), but **none occur in the file**: those patients are stored as missing. The plan had assumed the codes existed | V2 | The group decided to recode missing values to an explicit "Unknown" level. This is stated in the report |
| F2 | The pasted assumption list included **outside content**: Python `lifelines`, clustering/frailty models, splines. It also listed "no intercept" as if it were an assumption | V1 | Rejected. The final assumptions come from the 2018 notes and the 2026 course notes only |
| F3 | The first skill used **p < 0.25** screening and `survminer`. The 2026 notes use **p < 0.20**, the 20% change-in-coefficient rule and `ggsurvfit` | V1 | Skill updated before the analysis was run |
| F4 | The web-fetch subagent returned **only page titles** from the 2026 notes | Reading the AI's report | The AI did not fill the gap from memory. It downloaded the raw HTML and read the relevant sections |
| F5 | `add_global_p()` **failed**: it needs the `car` package, which was not installed | Render error | Replaced with LR p-values from `broom::glance()` |
| F6 | The first PH text said the log-minus-log curves **"do not cross"**. The plot showed the "> 5 cm" and "Unknown" curves crossing | V7 | Text rewritten: PH is supported, but the graphical evidence for the sparse categories is weak |
| F7 | The 2026 **Grønnesby–Borgan code (deciles) could not run**: with two categorical covariates the risk score has only 8 distinct values | Runtime check | Groups were formed from the unique quantile breaks (5 groups), aliased indicators were dropped, and the score test was run on 3 df. The adaptation is explained in the report |
| F8 | Removing the 9 influential patients sent two coefficients to **−∞**, with a convergence warning | V5 | Deletion rejected and all patients kept, following the 2026 notes |
| F9 | The "≤ 2 cm" label **disappeared** from the Markdown tables, because pandoc read `<=` as HTML | Inspecting the rendered HTML | Label changed to "≤" |
| F10 | The KM figure cross-reference failed (three plots under one label) | Render warning | Subcaptions added |
| F11 | Assessment ggplots **were not drawn** when the code was run outside Quarto, so the first visual check would have missed them | V7 | Plots saved separately as PNG and checked |
| F12 | **Percentage-change rule on near-zero coefficients:** the age coefficient (−0.003) gave changes of more than 100% that mean nothing | Reviewing the selection log | Applied the 20% rule to the coefficients of the covariates kept in the final model, and stated that rule in the report. Percentage changes on near-zero coefficients were not used |

**Remaining weaknesses (not fixed):**

- **Hard-coded numbers.** The figures quoted in the text are typed in, so they will not update if the data change.
- **Time origin.** The date of diagnosis is the group's statement; the dataset does not document it.
- **Missing-indicator coding.** Treating missing values as "Unknown" keeps every patient, but it can bias estimates if the missingness is informative.
- **Table 1 p-values.** They compare censored with died patients, not survival.
- **Cox–Snell check.** It covers only a cumulative hazard up to about 0.4, because there are few events.

## 3. Self-assessment against the rubric

*Provisional scores. The group should agree the final values.*

| Component | Criterion | Max | Score | Justification |
|---|---|---|---|---|
| Report | Objectives | 5 | 5 | Question, general and specific objectives; event, t = 0 and censoring defined in a table |
| | Analysis | 15 | 14 | Full KM, log-rank, purposeful selection, all four assumptions and diagnostics. Minus 1: interaction testing was limited to one term |
| | Results | 15 | 14 | All required tables and figures, with number at risk, 95% CIs and PH results. Minus 1: median not reached, so no median (95% CI) could be shown |
| | Interpretation | 15 | 13 | Plain-language HRs, public health meaning, five limitations. The "> 5 cm" estimate is imprecise and is discussed only briefly |
| | Summary | 5 | 5 | Consistent with the results |
| | Writing and word limit | 5 | 4 | 945 words; some sentences are dense |
| Appendix A | Environment and context; data protection | 5 | 5 | Tools, versions, file layout, context and the confidentiality approach described |
| | Prompts | 5 | 4 | Strategy and five key prompts; the full transcript is still to be added |
| | Workflow architecture | 10 | 9 | Diagram, and the single-skill design justified. Only one subagent, and it failed |
| Appendix B | Evaluation | 15 | 13 | Nine checks, twelve documented findings with fixes. Most checks were run inside the same AI session, so a second tool should be added |
| Reproducibility | README, dictionary, synthetic data, renders | 5 | 4 | All present, and the report renders on synthetic data. Group names are still placeholders |
| **Total** | | **100** | **90** | |

## 4. Reflection

**What the AI did well.**

- It turned the lecture material into a repeatable, step-by-step skill.
- It asked focused questions before acting.
- It wrote and ran all the R code, and recovered from tool failures (F4, F5, F7, F10).
- It flagged data problems we had not spotted (F1, the 72 deaths, the overlap between ER and PR "Unknown").

**Where human judgement was essential.**

- Choosing how to handle missing data and sparse categories.
- Deciding what counts as an acceptable source (F2, F3).
- Accepting a PH verdict with a caveat rather than a clean "met".
- Rejecting deletion of influential patients.
- Agreeing the public health interpretation.

The AI also stated a false visual claim (F6), which was caught only because we compared the text with the figure.

**What we would do differently.**

- Run the key models independently in a second tool or by a group member outside the AI session.
- Generate the numbers in the text from code with inline R.
- Ask the data owner how the time origin and the reasons for censoring were recorded.
