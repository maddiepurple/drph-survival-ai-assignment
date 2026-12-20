# Appendix B: Evaluation of the AI-assisted report

*Draft prepared with the AI assistant; to be reviewed and edited by the group.*

> **Lecturer's instructions (assignment brief, Section 5.3: Part C, Appendix B: Evaluation of the report)**
>
> Your group must design your own evaluation strategy. There is no single correct method; we will mark how rigorous, well-justified and well-applied it is. Include:
>
> 1. **Verification strategy:** how you checked that the AI's code, numbers and interpretation are correct. Examples you might consider (you are not limited to these): re-running code independently, cross-checking against a textbook or a second tool, hand-checking selected estimates, checking for hallucinated output or references, reviewing every statistical assumption.
> 2. **Findings:** what errors, weaknesses or risky suggestions you found, and how you fixed them.
> 3. **Self-assessment:** score your own report against the rubric in Section 7, with a short justification for each criterion.
> 4. **Reflection (brief):** what AI did well, where human judgement was essential, and what you would do differently.

## 1. Verification strategy

We used four simple checks. The first three were applied to the AI's code, numbers and interpretation; the fourth compared our work with a group member's independent analysis.

### Check 1: Re-run the R code

- The whole report (`analysis.qmd`) was rendered again from a fresh R session to confirm that it runs without errors and gives the same results each time.
- It was also run on the synthetic dataset, to confirm that the code works for anyone who downloads the repository.
- A separate short script (`verification/verify_analysis.R`) re-calculated the key results using base R only, without the report's code.

### Check 2: Check the variables and the analysis manually

**Variables.**

- Looked at the raw SPSS codes and labels of every variable before any recoding.
- Compared the counts after recoding with the raw counts: 1,207 patients, 72 deaths, 86 / 287 / 338 / 356 "Unknown" for tumour size / grade / ER / PR, and 278 node-positive.
- Confirmed the event coding (1 = died) and the reference categories (≤ 2 cm, node-negative, grade 1, negative).
- Checked for impossible values (time ≤ 0, implausible ages) and duplicate IDs. Checked that tumour size category matched measured size, and that nodal status matched the node count.

**Analysis.** Selected results were re-calculated by hand.

- **Hazard ratio and 95% CI** from the coefficient (b) and standard error (SE), using HR = e^b and CI = e^(b ± 1.96 × SE):

  | Covariate | b | SE | HR by hand | 95% CI by hand | Report |
  |---|---|---|---|---|---|
  | Tumour 2–5 cm | 1.2011 | 0.2510 | 3.32 | 2.03–5.44 | 3.32 (2.03–5.44) ✔ |
  | Node-positive | 0.8097 | 0.2427 | 2.25 | 1.40–3.62 | 2.25 (1.40–3.62) ✔ |

- **Simple figures:** 72 / 1,207 = 6.0% died ✔; 72 deaths / 56,676 person-months × 1,000 = 1.27 per 1,000 person-months ✔.
- **Kaplan–Meier survival** at 1, 3 and 5 years, re-calculated with the product-limit formula: 99.7%, 96.6% and 91.8% ✔.
- **Log-rank test** for lymph nodes, re-calculated from observed minus expected deaths: χ² = 15.99 ✔ (report: 16.0).
- **Numbers in the text:** every number quoted in Results and Summary (27 numbers) was compared with the R output, and all matched ✔.

### Check 3: Check the interpretation

For every result we checked that:

- the p-value and the 95% CI agree: p < 0.05 when the CI excludes 1, and p ≥ 0.05 when it includes 1;
- only significant results are described as significant;
- the direction of each HR is described correctly (HR > 1 means a higher hazard of death);
- tests of assumptions are read the right way round: a *non-significant* p means the assumption is *not* violated.

| Result | Value | p | CI includes 1? | Report says | Correct? |
|---|---|---|---|---|---|
| Tumour 2–5 cm (adjusted) | HR 3.32 (2.03–5.44) | < 0.001 | No | Higher hazard, significant | ✔ |
| Tumour > 5 cm (adjusted) | HR 4.64 (1.08–19.81) | 0.039 | No | Higher hazard, but imprecise (2 deaths) | ✔ |
| Tumour size unknown (adjusted) | HR 1.60 (0.67–3.84) | 0.292 | Yes | Not claimed as significant | ✔ |
| Node-positive (adjusted) | HR 2.25 (1.40–3.62) | < 0.001 | No | Higher hazard, significant | ✔ |
| Age (crude) | HR 0.98 (0.96–1.00) | 0.026 | No (upper limit 0.997) | Associated in crude analysis only; not significant after adjustment (p = 0.76) | ✔ |
| Grade 3 (crude) | HR 3.90 (0.93–16.39) | 0.063 | Yes | Grade described from the overall LR test (p = 0.038), not this level | ✔ |
| Log-rank tests (5 covariates) | — | 0.031 to < 0.001 | — | Survival differs for all five | ✔ |
| Size × node interaction | LR test | 0.49 | — | Not significant, not kept | ✔ |
| PH test (global) | Schoenfeld | 0.53–0.78 | — | Not significant, so the PH assumption is met | ✔ |
| Goodness of fit | Grønnesby–Borgan | 0.38 | — | Not significant, so no lack of fit | ✔ |
| Median survival | Not reached | — | — | Reported as "not reached"; 5-year survival used instead | ✔ |

### Check 4: Compare with a group member's independent analysis

One group member (Amalina) analysed the same data separately, outside this AI session, with a different AI tool (Antigravity) and different modelling choices: continuous log tumour size and log node count, and a combined ER/PR variable. We re-ran her model on the real data and compared the two analyses.

| Result | Our analysis | Independent analysis | Agree? |
|---|---|---|---|
| Patients / deaths | 1,207 / 72 | 1,207 / 72 | ✔ |
| 5-year survival | 91.8% (89.8–94.0) | 91.85% (89.78–93.96) | ✔ |
| Median follow-up (reverse KM) | 45.9 months | 45.9 months | ✔ |
| Tumour size | Significant: HR 3.32 for 2–5 cm | Significant: HR 3.36 per unit of log size | ✔ same direction |
| Lymph nodes | Significant: HR 2.25 node-positive | Significant: HR 1.53 per unit of log(nodes + 1) | ✔ same direction |
| Age, grade, ER/PR after adjustment | Not significant | Not significant | ✔ |
| PH assumption (global test) | Met (p = 0.57) | Met (p = 0.58) | ✔ |

Two different analysts, AI tools and model forms reached the same conclusions. The comparison also found things our first draft had missed (findings 9–11).

## 2. Findings

| # | Problem found | How we found it | How we fixed it |
|---|---|---|---|
| 1 | The SPSS labels list "Unknown" codes (ER/PR = 2, grade = 4), but no patient has them: these patients are stored as missing | Check 2: raw codes | Missing values recoded to an "Unknown" category so no patient is lost; stated in the report |
| 2 | Only 72 deaths, too few for all 12 coefficients of the full model | Check 2: event count | Purposeful selection reduced the model to 4 coefficients (18 deaths per coefficient); noted as a limitation |
| 3 | `add_global_p()` gave an error (the `car` package was missing) | Check 1: re-run | Replaced with LR p-values from `broom::glance()` |
| 4 | The AI's text said the log-minus-log curves "do not cross", but the plot showed crossing for the small groups | Check 3: text against figure | Text corrected, with a caveat for the small groups |
| 5 | The "≤ 2 cm" label disappeared from the tables in the HTML output | Check 1: reading the rendered report | Label changed to "≤" |
| 6 | The Grønnesby–Borgan code from the course notes (10 groups) could not run, because the model's risk score has only 8 values | Check 1: re-run | Adapted to 5 groups; explained in the report |
| 7 | Removing the 9 influential patients made two coefficients infinite | Check 2: refit | Removal rejected and all patients kept, as the course notes advise |
| 8 | The Summary used the word "increased" for an association from an observational study | Check 3: wording | Changed to "were independently associated with a higher hazard of death" |
| 9 | The report said the results "support" screening and earlier detection, but a prognostic factor cannot show that earlier detection improves survival (lead-time bias) | Check 3 and Check 4 (the same claim appeared in the independent analysis) | Reworded: the factors identify a higher-risk group for closer follow-up; the data describe prognosis only |
| 10 | All 72 deaths have IDs 1101–1250, so the file was probably sorted before de-identification | Check 4: found in the independent analysis, then confirmed on our data | Added to the data checks and the report; ID is not used in any analysis |
| 11 | Patients with unknown ER status were followed longer (median 52 vs 43 months, p < 0.001), which may reflect an earlier diagnosis period | Check 4: found in the independent analysis, then confirmed on our data | Added to the censoring assumption and the limitations |

## 3. Self-assessment against the rubric

*Scored against the marking rubric in Section 7 of the assignment brief (criteria as worded by the lecturer). Provisional; the group should agree the final values.*

| Component | Criterion (lecturer's rubric) | Marks | Our score | Justification |
|---|---|---|---|---|
| **Analytic report (60)** | Objectives: clear, answerable, outcome/time/censoring defined | 5 | 5 | Public health question, general and specific objectives, and a table defining the event (death), time origin (diagnosis) and right censoring |
| | Analysis: appropriate KM, log-rank, Cox model building, PH assumption checked and handled | 15 | 14 | KM and log-rank for all covariates; purposeful selection with LR tests and an interaction test; PH checked with log-minus-log plots and Schoenfeld tests (4 time transforms), plus linearity of age, influence and goodness of fit |
| | Results: correct, complete, well-presented tables and figures | 15 | 14 | Descriptive table, KM curves with number at risk, 5-year survival (95% CI), log-rank results, crude and adjusted HR table, PH table. All 27 quoted numbers verified. Median not reached, so no median (95% CI) |
| | Interpretation: accurate HR/survival interpretation, public health meaning, limitations | 15 | 14 | HRs, p-values and CIs interpreted correctly (Check 3); association wording used; public health meaning limited to what prognostic data can show; five limitations, including follow-up differences by ER status |
| | Summary: concise and consistent with results | 5 | 5 | Short, consistent with the results, and uses association wording |
| | Writing quality and adherence to the 1,000-word limit | 5 | 4 | 991 words (stated in the report): within the limit but close to it, and dense in places |
| **Appendix A: AI workflow (20)** | Project environment and context clearly described; data protection addressed | 5 | 5 | AI tool and model, interface, R/Quarto setup, packages and file layout described; context given to the AI listed; real data kept local and excluded from GitHub, synthetic data provided |
| | Prompts: purposeful, well-structured, iteration shown | 5 | 5 | Prompting strategy, 5 key prompts and a sanitised prompt transcript (sub-appendix), showing iteration: the skill was revised after the course notes and again after the peer comparison |
| | Workflow architecture: coherent design, diagram, justified use of agents/skills/tools | 10 | 9 | Workflow diagram, and the single RREAAAPP skill with a human check after each step is justified; subagent and tool use explained |
| **Appendix B: Evaluation (15)** | Rigour and originality of verification strategy; errors found and fixed; honest self-assessment and reflection | 15 | 14 | Code re-run, variables and selected results checked by hand, every p-value and its interpretation checked, and a comparison with a group member's independent analysis done outside this AI session; 11 real problems found and fixed |
| **Reproducibility (5)** | README with all member names; data dictionary; synthetic data; code renders without error | 5 | 5 | All four member names and matric numbers, data dictionary, synthetic data and an error-free render |
| **Total** | | **100** | **94** | |

**Overall level (performance descriptors, Section 7.0.1):** *Excellent (80–100%):* "Correct and complete analysis; assumptions rigorously checked; insightful interpretation; transparent, well-designed AI workflow; evaluation strategy is systematic and catches real issues." Our provisional score of 94 falls in this band.

## 4. Reflection

- **What the AI did well:** it wrote and ran all the R code, flagged data problems early (the missing "Unknown" codes, the few deaths), and every number it reported was correct when we checked.
- **Where human judgement was essential:**
  - deciding how to handle the missing data;
  - rejecting the removal of influential patients;
  - comparing the AI's text with the actual figures, where it made one false statement;
  - choosing careful wording for the interpretation.
- **What the peer comparison taught us:** a second analyst with a different AI tool caught two data patterns we had missed and showed that both AI tools made the same over-claim about early detection. Independent human comparison was more useful than asking the AI to check itself.
- **What we would do differently:** compare analyses between group members earlier, before writing the interpretation, and keep the skill simple with a human check after every step (as in the revised skill).
