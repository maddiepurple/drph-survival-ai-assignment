---
name: cox-survival
description: Run a Kaplan-Meier and Cox proportional hazards survival analysis in R on the breast cancer dataset (Breast cancer survival_AAA.sav), following the RREAAAPP steps (Reason, Read, Explore, Analyze, Assumptions, Assessment, Presentation, Publish) and writing everything into a Quarto report. Use when asked to do the survival / Cox regression assignment or any single RREAAAPP step of it.
---

# Cox PH survival analysis (RREAAAPP)

Do **one step at a time**. At the end of each step, show the key output and stop at the **Human check**. Move on only when the user says so.

## Ground rules

- **Sources.** Use only:
  - the course notes in this folder (`04_`, `05_`, `06_survival_analysis` files);
  - the 2026 notes: https://drkamarul.github.io/Survival-Analysis-2026/;
  - https://rviews.rstudio.com/2017/09/25/survival-analysis-with-r/ and https://www.datacamp.com/tutorial/survival-analysis-R.
- **Course notes.** Copy their methods, never their numbers (those are from a stroke cohort).
- **Code.** Write all code as chunks in `analysis.qmd`. Use `here::here()`, never `setwd()`.
- **Packages:** `haven`, `tidyverse`, `here`, `gtsummary`, `survival`, `ggsurvfit`, `broom`, `mfp`.
- **Privacy.** Never paste raw data rows into chat. Never commit the real `.sav` file.

---

## 1. Reason

- Outcome: time to death (`time` in months, `status` 1 = died, 0 = censored). Right censoring only.
- Write the question, the general objective and the specific objectives.
- **Human check:**
  - What is time zero (diagnosis or surgery)?
  - Is death all-cause or from breast cancer?
  - Which covariates should be included?

## 2. Read

- Read the `.sav` with `haven::read_sav()`. **Show the raw codes and labels before recoding.**
- Recode to factors with clear labels and reference levels. Missing grade, ER and PR become an "Unknown" level, so no patient is lost.
- **Human check:** do the counts after recoding match the raw counts? Is `status` 1 = died?

## 3. Explore

- **Data checks:**
  - time ≤ 0, impossible ages, duplicate IDs;
  - size category against measured size, and node yes/no against node count;
  - the pattern of IDs among deaths (deaths clustered in one ID block suggest the file was sorted).
- **Events:** deaths, censored, person-months; median follow-up by reverse KM.
- **Descriptive table:** `tbl_summary(by = status)`.
- **Kaplan–Meier:** overall and by group, with number at risk. Report median survival (95% CI), or "not reached" with 1-, 3- and 5-year survival.
- **Group comparison:** log-rank test (`rho = 0`); also run Peto-Peto (`rho = 1`) and report both only if they disagree.
- **Human check:** are any data problems worth fixing? Which groups differ?

## 4. Analyze (purposeful selection)

1. Run a univariable Cox model for each covariate. Keep those with p < 0.20.
2. Fit the multivariable model and drop variables one at a time by LR test. If a remaining coefficient changes by ≥ 20%, put the dropped variable back.
3. Add back each excluded variable to confirm it is not needed.
4. Test 1–2 plausible interactions by LR test. Keep one only if p < 0.05.
5. Count events: about 10 deaths per coefficient.
- **Human check:** is the final model sensible and clinically plausible?

## 5. Assumptions

| Assumption | How to check | If violated |
|---|---|---|
| Right censoring, clear time zero and event | State them | Fix the definitions |
| Non-informative censoring | Not testable. Compare follow-up (reverse KM) across groups, including "Unknown" groups | Report as a limitation |
| Linear age effect | Martingale residuals (null model) and `mfp` | Use the fractional polynomial form |
| Proportional hazards | Log-minus-log plots, and `cox.zph()` with km, rank, identity and log transforms | Report it and name the remedies (stratify, time-varying effect) |

- **Human check:** do the plots agree with the tests? Write down what the plots actually show.

## 6. Assessment

- **Overall fit:** LR, Wald and score tests, and concordance (about 0.7 is *moderate*).
- **Influence:** sum of squared dfbetas; flag patients above mean + 3 SD; refit without them. **Keep all patients.**
- **Goodness of fit:** Grønnesby–Borgan test, and Cox–Snell residual plot.
- **Human check:** is any patient unduly influential? Is the fit acceptable?

## 7. Presentation

- **Tables and figures:**
  - Table 1 by status;
  - KM figures with number at risk;
  - a survival table;
  - crude and adjusted HR (95% CI) side by side;
  - a PH test table.
- **Interpretation checklist:**
  - p < 0.05 goes with a CI that excludes 1. Call only those results significant.
  - HR > 1 means a higher hazard. Give the reference group.
  - Use "associated with", not "increased" or "caused" (observational data).
  - A non-significant assumption test means the assumption holds.
  - Do not claim the results prove early detection works. They show prognosis only.
  - Give the limitations: few deaths, "Unknown" categories, censoring, confounding.
- Keep the main text ≤ 1,000 words and state the word count.
- **Human check:** read every sentence against the tables. Does each number match?

## 8. Publish

- **Render** `analysis.qmd` on the real data; it must render without errors.
- **Create these files:**
  - `README.md` with all member names and matric numbers;
  - `data_dictionary.md`;
  - synthetic data;
  - a `.gitignore` excluding the real data.
- **Check every file** for real data, personal details or secrets.
- **Human check:** confirm before creating the public repo and pushing.
