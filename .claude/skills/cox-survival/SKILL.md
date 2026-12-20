---
name: cox-survival
description: Run a Kaplan-Meier and Cox proportional hazards survival analysis in R on the breast cancer dataset (Breast cancer survival_AAA.sav), following the RREAAAPP steps (Reason, Read, Explore, Analyze, Assumptions, Assessment, Presentation, Publish) and writing everything into a Quarto report. Use when asked to do the survival / Cox regression assignment or any single RREAAAPP step of it.
---

# Cox PH survival analysis — RREAAAPP

Work through the steps in order. After each step, show the key output and pause so the user can check it before moving on.

**Ground rules**
- Use only these sources. No other outside sources.
  - The course materials in this folder: `04_survival_analysis.pdf` and the `05_`/`06_survival_analysis_practicals` files.
  - The 2026 course notes: https://drkamarul.github.io/Survival-Analysis-2026/ (lecture and practical).
  - https://rviews.rstudio.com/2017/09/25/survival-analysis-with-r/ and https://www.datacamp.com/tutorial/survival-analysis-R
- Copy methods from the 2026 notes, never their numbers (those come from a stroke cohort).
- Write all code as chunks in `analysis.qmd` (Quarto, renders to HTML). Use `here::here()` for paths, never `setwd()`.
- Packages: `haven`, `tidyverse`, `here`, `gtsummary`, `survival`, `ggsurvfit`, `broom`, `mfp`.
- Never paste raw data rows into chat. Never commit the real `.sav` file.

---

## 1. Reason
- Outcome: **time to death**, from `time` (months of follow-up) and `status` (1 = Died = event, 0 = Censored).
- Define t = 0 and the event clearly. **Ask the user for the time origin** (e.g. diagnosis or surgery). Only right censoring is assumed: alive at last follow-up, lost to follow-up, or withdrawn.
- Aim: estimate and compare survival (Kaplan-Meier, log-rank), then find factors associated with survival using Cox PH regression in R.
- Covariates: `age`, `pathscat`, `ln_yesno`, `histgrad`, `er`, `pr`.

## 2. Read
- Read `Breast cancer survival_AAA.sav` with `haven::read_sav()`.
- Check variable names are lowercase and clean; rename if needed.
- Convert labelled variables to factors with `haven::as_factor()`.
- **Keep "Unknown" as its own category** for `er`, `pr` (code 2) and `histgrad` (code 4). Do not recode to NA.
- Set sensible reference levels (e.g. `er`/`pr` = Negative, `ln_yesno` = No, lowest `pathscat`, grade 1).
- Keep `status` numeric 0/1 for `Surv()`.

## 3. Explore
- Data checks: missing values, impossible values (time ≤ 0, age out of range), data-entry errors, duplicate `id`.
- Count deaths, censored and person-months; crude mortality rate. Median follow-up by reverse KM (swap event and censoring).
- Numerical (`age`, `time`): histogram and box plot. Categorical: bar chart.
- Descriptive table: `gtsummary::tbl_summary(by = status)`. This also compares censored vs died on each covariate.
- **Kaplan-Meier**, using `survfit2(Surv(time, status) ~ 1)` and `~ group` for each categorical covariate:
  - plot with `ggsurvfit() + add_confidence_interval() + add_risktable()`;
  - median survival with 95% CI;
  - survival probability at chosen times, e.g. 12, 36 and 60 months (`summary(fit, times = ...)`).
- **Compare groups** with `survdiff()`. Run the log-rank test (`rho = 0`) and the Peto-Peto/Wilcoxon test (`rho = 1`). If they agree, report only the log-rank. If they disagree, report both: log-rank picks up late differences, Wilcoxon picks up early ones.

## 4. Analyze (purposeful selection)
1. Fit a **univariable Cox** model (`coxph()`, Efron ties) for each covariate and summarise with `tbl_uvregression()`. Candidates: **p < 0.20** plus clinically important variables.
2. Fit the multivariable model. Drop non-significant variables one at a time, using Wald p and the LR test (`anova(m1, m2, test = "Chisq")`).
3. After each drop, check the remaining coefficients. If any changes by **≥ 20%**, the dropped variable is a confounder: put it back.
4. Add back each variable excluded at step 1, one at a time, to confirm it is neither significant nor a confounder. The result is the main-effects model.
5. Check the scale of `age` (see Assumptions 3).
6. Test **1–2 plausible interactions** (e.g. `er:pr`, `pathscat:ln_yesno`) with the LR test. Keep only if p < 0.05, and always keep both main effects.
- Check the number of events: about **1 coefficient per 10 deaths**. The "Unknown" levels add coefficients, so count them too.

## 5. Assumptions
The Cox model assumes no distribution for survival time (it is semiparametric). It does assume:

| # | Assumption | Check | If violated |
|---|---|---|---|
| 1 | **Right censoring, clear t = 0 and event** | State the time origin and the event | Fix the definitions |
| 2 | **Non-informative (independent, random) censoring**: censored patients have the same risk as those still followed | Not testable from data. Inspect the censoring pattern by group (Table 1 by status, KM by group). Discuss study design and follow-up | Report as a limitation |
| 3 | **Linearity of the log hazard** for `age` | (a) Martingale residuals from the **null model** `coxph(Surv(time, status) ~ 1)` plotted against `age` with a loess smooth. (b) Fractional polynomials: `mfp(Surv(time, status) ~ fp(age) + ..., family = cox)` | Use the transformation the fractional polynomials select |
| 4 | **Proportional hazards**: the HR is constant over time | (a) Graphs: KM curves roughly parallel; log-minus-log plot `plot(fit, fun = "cloglog")`. (b) `cox.zph()` (scaled Schoenfeld residuals) with **km, rank, identity and log** transforms; read GLOBAL and per-term p. (c) `plot(cox.zph(model)[i], resid = TRUE, se = TRUE)`: a flat smooth means PH holds | **Report it** as a limitation. Name the possible remedies (stratify, time-varying coefficient, split follow-up) without fitting them |

## 6. Assessment
- **Overall model:** LR, Wald and score tests from `summary(coxph)`. Concordance (`summary(model)$concordance`).
- **Residuals** with `residuals()`: martingale, deviance, score, Schoenfeld, dfbetas.
- **Influence:**
  - For each patient, sum the squared `dfbetas` across coefficients. Flag patients above a declared cut-off of **mean + 3 SD**.
  - Refit without the flagged patients and compare each coefficient (change in log hazard, ≥ 20%).
  - **Keep all observations.** Document the influential patients; do not delete them.
- **Goodness of fit:**
  - **Grønnesby–Borgan test:** cut the linear predictor into deciles, add the decile indicators to the model, and test them jointly.
  - **Cox–Snell residuals** (`status - martingale`): plot their cumulative hazard against the 45° line.
- Use `broom::tidy()`, `glance()` and `augment()` to collect results.

## 7. Presentation
- Table 1: descriptive table by status.
- KM figure(s) with number at risk; table of median survival (95% CI) and log-rank p-values.
- Cox tables: univariable and multivariable side by side (`tbl_merge()`), showing **log hazard (coef), HR, 95% CI, p-value**. Present the full model, not just one exposure.
- Exponentiate only after model checking is finished.
- Continuous covariates: report the HR per a clinically meaningful unit (e.g. per 5 years of age, `exp(5 * beta)`) and state the unit.
- If an interaction is kept, do not report a single HR for the interacting covariates. Give HRs at each level of the modifier instead.
- Assumption and assessment tables: `cox.zph` results, influence summary, goodness of fit, concordance.
- Plain-language interpretation of median survival, KM curves and adjusted HRs. Add the public health meaning and the limitations: censoring, confounding, data quality, "Unknown" categories, any PH violation.

## 8. Publish
- Render `analysis.qmd` to HTML; fix any errors.
- Create these files:
  - `README.md`: group members, dataset description, how to reproduce.
  - `data_dictionary.md`: every variable.
  - A **synthetic dataset** with the same structure, so the code runs end to end.
  - `.gitignore`: excludes `*.sav` and any other real data.
- Check every file (including chat transcripts) for real data, identifiable information or secrets.
- Run `git init` and commit. **Ask the user to confirm** before creating the public repo and pushing with `gh repo create --public --source . --push`.
