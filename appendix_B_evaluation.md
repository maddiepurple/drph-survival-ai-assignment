# Appendix B: Evaluation of the AI-assisted report

*Draft prepared with the AI assistant. The group must review it, add at least one check run by a member outside the AI session, and agree the final scores.*

## 1. Verification strategy

### 1.1 Design

The rubric holds us responsible for every number, assumption and conclusion. We therefore did not ask "does the output look right?". For each kind of AI error we asked "how would we detect it?", and built one layer of checks per error type. Each layer has a stated method, an external benchmark and a pass rule.

| Layer | AI error it targets | Method | Benchmark (reference) |
|---|---|---|---|
| L1 Data integrity | Wrong recoding or silent data loss | Raw codes tabulated before coding; the data rebuilt from scratch in base R and the counts compared | Course practicals (Read/Explore steps) |
| L2 Computational correctness | Software misuse or wrong numbers | Key estimates re-computed with **hand-coded formulas**, independent of the report code: Kaplan–Meier product limit, log-rank O − E, and the Cox partial likelihood maximised with our own optimiser | Lecture notes 2018 §1.4–1.8; Hosmer et al. (2008) ch. 2–3 |
| L3 Number traceability | Hallucinated or mis-transcribed numbers in the prose | Every number quoted in Results and Summary recomputed independently and matched at the reported precision | Our own rule: zero mismatches allowed |
| L4 Assumptions | Unchecked or wrongly judged assumptions | Each assumption audited against the lecture notes; PH re-tested with a **different method** (covariate × log(t)) from the one the report used (Schoenfeld) | Lecture notes 2018 §1.4.3, 1.8.3; 2026 notes §10; Kleinbaum & Klein (2012) ch. 4; Grambsch & Therneau (1994) |
| L5 Robustness | Conclusions that hinge on one analytic choice | Seven pre-specified sensitivity analyses (ties method, missing data, covariate set, coding) | STROBE item 12e; Bradburn et al. (2003) |
| L6 Reporting completeness | Missing items that reviewers expect | Report scored item by item against published checklists | STROBE cohort checklist (von Elm et al. 2007); SAMPL (Lang & Altman 2015); Altman et al. (1995) |
| L7 Interpretation | Wrong HR wording, causal over-claiming | Text audited against the interpretation rules in the course notes and textbook | 2026 notes §5.3, §10.6; Hosmer et al. (2008) ch. 4 |
| L8 Sources and hallucination | Invented references or methods | Every method traced to the allowed sources; every reference checked to exist | Assignment brief §8 |
| L9 Reproducibility and privacy | Code that runs only on our machine; data leaks | Clean renders on the real and synthetic data; scan of all committed files | Assignment brief §6 |

Layers L1–L5 are automated in **`verification/verify_analysis.R`**. It uses base R and `survival` only, and shares no code with `analysis.qmd`. Its output is saved in `verification/verification_results.md`.

### 1.2 Reference materials used for the evaluation

| Reference | Used for |
|---|---|
| Musa KI. *Survival Analysis for Health and Medicine* (2026), lecture §10 and practical §4, §6. https://drkamarul.github.io/Survival-Analysis-2026/ | Assessment benchmark: PH under several time transforms, influence and refit, Grønnesby–Borgan, Cox–Snell, presentation rules |
| Musa KI. Lecture notes *Survival Analysis* (2018), §1.4.3, §1.8 | Censoring assumptions; PH tests, including time-dependent covariates |
| Hosmer DW, Lemeshow S, May S. *Applied Survival Analysis*, 2nd ed. Wiley; 2008 (ch. 4–6) | Interpretation of HRs, purposeful selection, model assessment |
| Kleinbaum DG, Klein M. *Survival Analysis: A Self-Learning Text*, 3rd ed. Springer; 2012 (ch. 4) | The three ways to evaluate PH: graphical, goodness-of-fit test, time-dependent covariate |
| Grambsch PM, Therneau TM. Proportional hazards tests and diagnostics based on weighted residuals. *Biometrika* 1994;81(3):515–526 | Theory behind `cox.zph()` |
| Altman DG, De Stavola BL, Love SB, Stepniewska KA. Review of survival analyses published in cancer journals. *Br J Cancer* 1995;72:511–518. https://doi.org/10.1038/bjc.1995.364 | The common reporting failures (follow-up not summarised, end points undefined, p-values without estimates, poor curves) used as audit items |
| Bradburn MJ, Clark TG, Love SB, Altman DG. Survival analysis part III: multivariate data analysis – choosing a model and assessing its adequacy and fit. *Br J Cancer* 2003;89:605–611. https://doi.org/10.1038/sj.bjc.6601120 | Model building is driven by events, not n; logical model building; checking adequacy |
| Peduzzi P, Concato J, Feinstein AR, Holford TR. Importance of events per independent variable in proportional hazards regression analysis II. *J Clin Epidemiol* 1995;48(12):1503–1510 | The guide of about 10 events per variable |
| von Elm E, Altman DG, Egger M, et al. The STROBE statement. *Lancet* 2007;370:1453–1457 | Cohort reporting items 12a–e, 14c, 16a |
| Lang TA, Altman DG. Basic statistical reporting for articles published in biomedical journals: the SAMPL guidelines. *Int J Nurs Stud* 2015;52:5–9 | General statistical reporting items |

## 2. Results of the verification

### 2.1 Automated checks (L1–L4): 44 of 44 passed

| Layer | Check | Result |
|---|---|---|
| L1 | 7 counts rebuilt independently (n, deaths, Unknown levels, node-positive) | 7/7 identical |
| L2 | Kaplan–Meier by hand at 12, 36 and 60 months | 99.7%, 96.6%, 91.8%: identical to `survfit()` and the report |
| L2 | Log-rank test by hand (lymph nodes) | χ² = 15.99, identical to `survdiff()` (report: 16.0) |
| L2 | Cox model, own partial-likelihood maximiser (Breslow) vs `coxph()` | All 4 coefficients and SEs agree to 3 decimals; Efron vs Breslow differ by < 0.0002 |
| L2 | Hand-calculated HR = exp(b), CI = exp(b ± 1.96 SE) | 3.32 (2.03–5.44) and 2.25 (1.40–3.62): identical |
| L3 | **27 numbers quoted in the text** recomputed independently | 27/27 match; no fabricated or mis-copied number |
| L4 | PH re-tested with covariate × log(t) | Node-positive p = 0.575; size 2–5 cm p = 0.333. Agrees with the Schoenfeld test |

### 2.2 Sensitivity analyses (L5)

| Model | n (events) | HR 2–5 cm vs ≤ 2 cm | HR node-positive |
|---|---|---|---|
| S0 Final model (report) | 1,207 (72) | 3.32 (2.03–5.44) | 2.25 (1.40–3.62) |
| S1 Breslow ties | 1,207 (72) | 3.32 (2.03–5.44) | 2.25 (1.40–3.62) |
| S2 Complete case for size | 1,121 (66) | 3.34 (2.04–5.46) | 2.13 (1.29–3.50) |
| S3a Final model, patients with all covariates known | 660 (40) | 2.25 (1.19–4.25) | 2.34 (1.24–4.38) |
| S3b Full model, patients with all covariates known | 660 (40) | **1.89 (0.98–3.66)** | 2.06 (1.06–4.00) |
| S4 Full model, Unknown as category | 1,207 (72) | 3.16 (1.90–5.27) | 2.19 (1.34–3.58) |
| S5 Age forced in | 1,207 (72) | 3.21 (1.96–5.28) | 2.15 (1.33–3.48) |
| S6 Size merged (> 2 cm vs ≤ 2 cm) | 1,207 (72) | 3.37 (2.08–5.48) | 2.28 (1.42–3.65) |
| Numeric covariates | 1,121 (66) | HR 1.74 per cm (1.46–2.07) | HR 1.09 per node (1.04–1.14) |

**What the sensitivity analyses show.**

- **Lymph node effect: robust.** The HR stays between 2.1 and 2.3 in every model.
- **Tumour size: direction robust, size of effect not.**
  - The effect is always harmful, and confirmed as a continuous measure.
  - Among the 660 patients with complete grade, ER and PR data, the HR falls to 2.25 *before* any extra adjustment, so these patients differ from the rest.
  - The HR falls further to 1.89 (CI crosses 1) after adjusting for grade, ER and PR, and that model has only 40 events.
  - Our main estimate of 3.3 should therefore be read as an upper-range estimate.

### 2.3 Checklist audit (L6–L8)

| Source | Item | Status | Evidence / gap |
|---|---|---|---|
| STROBE 12a | Methods, including confounding control | Met | Purposeful selection with the 20% change rule (Analysis section) |
| STROBE 12b | Interactions | Met | Size × node LR test, p = 0.49 |
| STROBE 12c | Missing data | Partly | "Unknown" category described, but the bias risk of a missing-indicator approach is not discussed in Methods |
| STROBE 12d | Loss to follow-up | Partly | Censoring defined; reasons for censoring not recorded (stated as a limitation) |
| STROBE 12e | Sensitivity analyses | **Not met in report** | Done here (S1–S6) but not mentioned in the report |
| STROBE 14c / Altman 1995 | Follow-up summarised | Met | Median 45.9 months (reverse KM); 56,676 person-months |
| Altman 1995 | End point clearly defined | Met | Event, time origin and censoring table |
| Altman 1995 / SAMPL | Estimates with CIs, not only p-values | Met | 5-year survival (95% CI); crude and adjusted HR (95% CI) |
| Altman 1995 | Survival curves with numbers at risk | Met | KM figure with risk tables |
| STROBE 16a | Unadjusted and adjusted estimates | Met | Table 3, crude and adjusted side by side |
| SAMPL | n and events for each analysis | Met | Table footnotes (n = 1,207, 72 deaths) |
| Peduzzi 1995 | ≥ 10 events per variable | Partly | Final model 18 per coefficient; initial full model only 6 (72/12) |
| Kleinbaum ch. 4 | PH checked 3 ways | Partly | Graph and Schoenfeld test in the report; time-dependent covariate check only here (V6) |
| 2026 §10 | Assessment set (PH, influence, refit, GOF, concordance) | Met | Supplementary analysis, Model assessment |
| 2026 §10.6 | HRs only after model checking; full model shown | Met | Table 3 |
| 2026 §5.3 / Hosmer ch. 4 | HR described as hazard, not risk; not causal | **Partly** | See F13–F14 |
| Assignment §8 | References exist; no invented methods | Met | All 10 references checked; every method traced to the course materials |

## 3. Findings: errors, weaknesses and risky suggestions

**Found during the analysis** (each fixed in the step where it appeared):

| # | Problem | Detected by | Fix |
|---|---|---|---|
| F1 | The SPSS labels declared "Unknown" codes (ER/PR = 2, grade = 4), but none occur in the file; these patients are stored as missing | L1 raw tabulation | Missing values recoded to an explicit "Unknown" level, by group decision; stated in the report |
| F2 | A pasted assumption list included outside content (Python `lifelines`, frailty models, splines) and a false "no intercept" assumption | L8 source check | Rejected; assumptions taken from the course materials only |
| F3 | The first skill used p < 0.25 screening and `survminer`, which differ from the 2026 notes | L8 | Skill updated before analysis |
| F4 | The web-fetch subagent returned only page titles from the 2026 notes | L8 | The AI did not fill the gap from memory; it read the raw HTML instead |
| F5 | `add_global_p()` failed because the `car` package was missing | Render error | LR p-values computed with `broom::glance()` |
| F6 | The first PH text said the log-minus-log curves "do not cross"; the plot showed crossing for the sparse groups | L4 text vs figure | Text corrected, with a caveat on the sparse categories |
| F7 | The 2026 Grønnesby–Borgan code (deciles) cannot run when the risk score has only 8 values | Runtime check | Adapted to 5 groups and 3 df; explained in the report |
| F8 | Deleting the 9 influential patients sent two coefficients to −∞ | L5 | Deletion rejected and all patients kept, as the 2026 notes advise |
| F9 | The "≤ 2 cm" label disappeared from the HTML tables (pandoc read `<=` as a tag) | Inspecting the HTML | Label changed to "≤" |
| F10 | The KM figure cross-reference failed | Render warning | Subcaptions added |
| F11 | Percentage-change rule gave meaningless values for the near-zero age coefficient | Review of the selection log | Rule applied to the retained coefficients only |

**Found by this evaluation** (decisions pending for the group):

| # | Problem | Detected by | Recommended fix |
|---|---|---|---|
| F12 | **Tumour-size HR is sensitive** to the missing-data approach (3.32 overall; 1.89 in complete cases with full adjustment) | L5 (S3a, S3b) | Add one sentence to Results or Limitations: "In sensitivity analyses the node effect was stable (HR 2.1–2.3); the size effect was consistently harmful but smaller among patients with complete data (HR 1.9–2.3)." |
| F13 | The Summary says size and nodes "**increased** the hazard", which is causal wording for an observational association | L7 | Change to "were independently **associated with** a higher hazard of death" |
| F14 | "This supports programmes that find breast cancer earlier" goes **beyond the data**: a prognostic factor does not show that earlier detection improves survival (lead-time and length bias) | L7 | Reword to "...identifies stage at diagnosis as a key prognostic marker; whether earlier detection improves survival cannot be judged from these data." |
| F15 | STROBE 12e: sensitivity analyses are not mentioned in the report | L6 | Covered by the sentence in F12 |
| F16 | The initial multivariable model had only 6 events per coefficient | L6 (Peduzzi) | Add to Limitations: "the initial model had fewer than 10 events per coefficient" |

**Remaining weaknesses (not fixable with these data):**

- The time origin is the group's statement, not documented in the dataset.
- The reasons for censoring are unknown.
- Table 1 p-values compare censored with died patients.
- The numbers in the text are typed in rather than generated by inline R.

## 4. Self-assessment against the rubric

*Provisional; the group should agree the final values.*

| Component | Criterion | Max | Score | Justification |
|---|---|---|---|---|
| Report | Objectives | 5 | 5 | Question, general and specific objectives; event, t = 0 and censoring defined |
| | Analysis | 15 | 13 | KM, log-rank, purposeful selection, all assumptions, full diagnostics. Missing-data handling and sensitivity analyses are not described in the report (F12, F15) |
| | Results | 15 | 14 | All required tables and figures; 27/27 quoted numbers verified. Median not reached, so no median (95% CI) |
| | Interpretation | 15 | 12 | HRs correctly framed as hazards, with five limitations. Causal wording (F13) and an over-reaching public health claim (F14) still to fix |
| | Summary | 5 | 4 | Consistent with the results, apart from the causal verb |
| | Writing and word limit | 5 | 4 | 945 words; dense in places |
| Appendix A | Environment, context, data protection | 5 | 5 | Complete |
| | Prompts | 5 | 4 | Five key prompts and the strategy; transcript still to add |
| | Workflow architecture | 10 | 9 | Diagram and justified single-skill design |
| Appendix B | Evaluation | 15 | 14 | Nine layers mapped to error types and published benchmarks; independent re-implementation; 44 automated checks; sensitivity analyses that found a real weakness. Not yet repeated by a group member outside the AI session |
| Reproducibility | README, dictionary, synthetic data, renders | 5 | 4 | All present; member names still placeholders |
| **Total** | | **100** | **88** | |

## 5. Reflection

**What the AI did well.**

- Turned the lecture notes into a step-by-step skill.
- Asked before acting.
- Wrote all the analysis code.
- Recovered from tool failures without inventing content (F4, F5, F7).
- When asked to verify itself, wrote checks that do not depend on its own report code.
- Every number it quoted turned out to be correct (27/27).

**Where human judgement was essential.**

- Defining what counts as an allowed source.
- Choosing how to handle missing data.
- Accepting PH with a caveat rather than a clean pass.
- Rejecting deletion of influential patients.
- Judging what the results mean for public health. The AI's first draft over-reached here (F14), and it stated one false visual claim (F6).

The most important weakness, the sensitivity of the tumour-size estimate (F12), was found only because we deliberately tried to break the conclusion.

**What we would do differently.**

- Pre-specify the sensitivity analyses in the Analysis plan.
- Generate the numbers in the text from code.
- Have a group member re-run the key models in a second tool (e.g. Stata or SPSS) before writing.
- Ask the data owner how the time origin and the reasons for censoring were recorded.
