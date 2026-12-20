# AI-Assisted Survival Analysis: Breast Cancer (Kaplan–Meier and Cox PH)

DrPH group assignment: Kaplan–Meier and Cox proportional hazards modelling, with an AI assistant directing the workflow.

## Group members

| Name | Matric number |
|---|---|
| Dr. Aidil Hasibuan bin Abd Rahman | 24203204 |
| Dr. Amalina binti Anuar | 24203205 |
| Dr. Yazreen Najihah binti Mohd Nor | 24203206 |
| Dr. Madiihah binti Mohamad Nasriff | 24203199 |

## Dataset

A de-identified breast cancer survival cohort with 1,207 patients and 72 deaths:

- **Outcome:** time from diagnosis to death in months (`time`), with event indicator `status` (1 = died, 0 = censored).
- **Covariates:** age, tumour size category, lymph node involvement, histologic grade, ER status, PR status.

Every variable is described in [`data_dictionary.md`](data_dictionary.md).

**The real data are not in this repository.** They are available to the lecturer on request. A **synthetic dataset** with the same structure (`data/synthetic_breast_cancer.sav`) lets the code run from start to finish. It was simulated by `R/make_synthetic_data.R`, contains no real records, and gives different results from the report.

## Repository contents

| File | Purpose |
|---|---|
| `analysis.qmd` | Report source (Quarto): Objectives, Analysis, Results, Interpretation, Summary, plus a Supplementary analysis section with all the working |
| `analysis.html` | Rendered report, run on the real data |
| `data_dictionary.md` | Description of every variable |
| `data/synthetic_breast_cancer.sav` | Synthetic data with the same structure as the real file |
| `R/make_synthetic_data.R` | Script that generates the synthetic data |
| `.claude/skills/cox-survival/SKILL.md` | Claude Code skill that directed the AI workflow (RREAAAPP steps) |
| `appendix_A_ai_workflow.md` | Appendix A: project environment, context, prompts, workflow diagram |
| `appendix_A_prompt_transcripts.md` | Appendix A sub-appendix: sanitised prompt transcript |
| `appendix_B_evaluation.md` | Appendix B: verification strategy, findings, self-assessment, reflection |
| `verification/verify_analysis.R` | Independent verification script (base R + survival): hand-coded KM, log-rank and Cox likelihood, number traceability, PH re-check, sensitivity analyses |
| `verification/verification_results.md` | Output of the verification script on the real data (aggregates only) |

## How to reproduce

1. Install R (≥ 4.5) and Quarto.
2. Install the R packages:

   ```r
   install.packages(c("haven", "tidyverse", "here", "gtsummary", "survival",
                      "ggsurvfit", "broom", "mfp"))
   ```

3. Clone this repository and open the folder as the working directory.
4. Render the report:

   ```
   quarto render analysis.qmd
   ```

   Without the real file `Breast cancer survival_AAA.sav` in the project root, the report uses the synthetic data automatically and shows a warning banner. In that case the numbers in the text (taken from the real data) will not match the tables.

5. Optional: regenerate the synthetic data with `Rscript R/make_synthetic_data.R`.

## Methods in brief

- Kaplan–Meier estimates and log-rank tests.
- Cox PH regression built by purposeful selection (univariable p < 0.20; LR tests; ≥ 20% change-in-coefficient check for confounding; interaction tested).
- Assumption checks: censoring, linearity of age (martingale residuals, fractional polynomials), proportional hazards (log-minus-log plots, scaled Schoenfeld residuals).
- Diagnostics: dfbetas influence, Grønnesby–Borgan goodness of fit, Cox–Snell residuals, concordance.

## References

- Course notes: Musa KI. *Survival Analysis for Health and Medicine* (2026). https://drkamarul.github.io/Survival-Analysis-2026/
- Musa KI. Lecture notes and practicals: Survival Analysis, DrPH Multivariable Course.
- Hosmer DW, Lemeshow S, May S. *Applied Survival Analysis: Regression Modeling of Time-to-Event Data*. 2nd ed. Wiley; 2008.
- R packages: survival (Therneau), ggsurvfit, gtsummary (Sjoberg et al.), broom, mfp, haven, tidyverse, here.
