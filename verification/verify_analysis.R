# Independent verification of the AI-assisted survival analysis (Appendix B)
#
# Written separately from analysis.qmd. It uses base R + survival only (no
# tidyverse, gtsummary, ggsurvfit or broom), recodes the raw data from scratch,
# and re-computes key results by hand-coded formulas.
#
# Output: verification/verification_results.md (aggregate results only; no rows)
# Run from the project root:  Rscript verification/verify_analysis.R
#   (uses the real data if present, otherwise the synthetic data; the number
#    traceability check (V4) is only meaningful on the real data)

suppressPackageStartupMessages({ library(haven); library(survival) })

real_file <- "Breast cancer survival_AAA.sav"
data_file <- if (file.exists(real_file)) real_file else "data/synthetic_breast_cancer.sav"
raw <- read_sav(data_file)
raw[] <- lapply(raw, function(x) as.vector(zap_labels(x)))

out <- character()
say <- function(...) out <<- c(out, paste0(...))
tab <- function(df) {
  df[] <- lapply(df, as.character)
  c(paste("|", paste(names(df), collapse = " | "), "|"),
    paste("|", paste(rep("---", ncol(df)), collapse = " | "), "|"),
    apply(df, 1, function(r) paste("|", paste(r, collapse = " | "), "|")), "")
}
verdict <- function(ok) ifelse(ok, "PASS", "**FAIL**")

say("# Verification results\n")
say("Data file: `", ifelse(data_file == real_file, "real data", "SYNTHETIC data"), "`  ")
say("R ", R.version$major, ".", R.version$minor, ", survival ", as.character(packageVersion("survival")), "\n")

# ---------------------------------------------------------------------------
# V1. Independent data reconstruction (base R recoding)
# ---------------------------------------------------------------------------
d <- data.frame(time = raw$time, status = raw$status, age = raw$age)
recode <- function(x, codes, labels) {
  f <- factor(x, levels = codes, labels = labels)
  levels(f) <- c(levels(f), "Unknown"); f[is.na(f)] <- "Unknown"; f
}
d$pathscat <- recode(raw$pathscat, 1:3, c("le2", "2to5", "gt5"))
d$ln_yesno <- factor(raw$ln_yesno, 0:1, c("No", "Yes"))
d$histgrad <- recode(raw$histgrad, 1:3, c("G1", "G2", "G3"))
d$er       <- recode(raw$er, 0:1, c("Neg", "Pos"))
d$pr       <- recode(raw$pr, 0:1, c("Neg", "Pos"))

say("## V1. Independent data reconstruction\n")
counts <- data.frame(
  quantity = c("patients", "deaths", "pathscat Unknown", "histgrad Unknown",
               "er Unknown", "pr Unknown", "node-positive"),
  report   = c(1207, 72, 86, 287, 338, 356, 278),
  independent = c(nrow(d), sum(d$status), sum(d$pathscat == "Unknown"),
                  sum(d$histgrad == "Unknown"), sum(d$er == "Unknown"),
                  sum(d$pr == "Unknown"), sum(d$ln_yesno == "Yes")))
counts$check <- verdict(counts$report == counts$independent)
say(tab(counts))

# ---------------------------------------------------------------------------
# V2. Kaplan-Meier by hand (product-limit) vs survfit
# ---------------------------------------------------------------------------
km_hand <- function(time, status, t0) {
  s <- 1
  for (u in sort(unique(time[status == 1 & time <= t0]))) {
    s <- s * (1 - sum(time == u & status == 1) / sum(time >= u))
  }
  s
}
say("## V2. Kaplan-Meier survival by hand vs `survfit()`\n")
km_fit <- survfit(Surv(time, status) ~ 1, data = d)
km <- data.frame(months = c(12, 36, 60),
                 report_pct = c(99.7, 96.6, 91.8),
                 hand_pct = sapply(c(12, 36, 60), function(t) round(100 * km_hand(d$time, d$status, t), 1)),
                 survfit_pct = round(100 * summary(km_fit, times = c(12, 36, 60))$surv, 1))
km$check <- verdict(km$hand_pct == km$survfit_pct & km$hand_pct == km$report_pct)
say(tab(km))

# ---------------------------------------------------------------------------
# V3. Log-rank test by hand (observed - expected) vs survdiff
# ---------------------------------------------------------------------------
logrank_hand <- function(time, status, g) {
  O <- E <- V <- 0
  for (u in sort(unique(time[status == 1]))) {
    n  <- sum(time >= u);            n1 <- sum(time >= u & g)
    dd <- sum(time == u & status == 1); d1 <- sum(time == u & status == 1 & g)
    O <- O + d1; E <- E + dd * n1 / n
    if (n > 1) V <- V + dd * (n1 / n) * (1 - n1 / n) * (n - dd) / (n - 1)
  }
  (O - E)^2 / V
}
say("## V3. Log-rank test by hand vs `survdiff()` (lymph node involvement)\n")
lr_hand <- logrank_hand(d$time, d$status, d$ln_yesno == "Yes")
lr_soft <- survdiff(Surv(time, status) ~ ln_yesno, data = d)$chisq
say(tab(data.frame(statistic = "chi-square (1 df)", report = 16.0,
                   hand = round(lr_hand, 2), survdiff = round(lr_soft, 2),
                   check = verdict(abs(lr_hand - lr_soft) < 0.01 & round(lr_hand, 1) == 16.0))))

# ---------------------------------------------------------------------------
# V4. Cox model by own partial-likelihood maximisation vs coxph
# ---------------------------------------------------------------------------
X <- model.matrix(~ pathscat + ln_yesno, data = d)[, -1]
ev_times <- sort(unique(d$time[d$status == 1]))
negll <- function(b) {          # Breslow partial log-likelihood
  eta <- drop(X %*% b); ll <- 0
  for (u in ev_times) {
    D  <- d$time == u & d$status == 1
    ll <- ll + sum(eta[D]) - sum(D) * log(sum(exp(eta[d$time >= u])))
  }
  -ll
}
opt <- optim(rep(0, ncol(X)), negll, method = "BFGS", hessian = TRUE)
se_own <- sqrt(diag(solve(opt$hessian)))
m_bres <- coxph(Surv(time, status) ~ pathscat + ln_yesno, data = d, ties = "breslow")
m_efr  <- coxph(Surv(time, status) ~ pathscat + ln_yesno, data = d)  # Efron (report)

say("## V4. Cox coefficients: own optimiser vs `coxph()`\n")
cmp <- data.frame(term = colnames(X),
                  own_b = round(opt$par, 4), coxph_breslow_b = round(coef(m_bres), 4),
                  coxph_efron_b = round(coef(m_efr), 4),
                  own_se = round(se_own, 4), coxph_se = round(sqrt(diag(vcov(m_bres))), 4))
cmp$check <- verdict(abs(cmp$own_b - cmp$coxph_breslow_b) < 1e-3 &
                     abs(cmp$own_se - cmp$coxph_se) < 1e-3)
say(tab(cmp))

# ---------------------------------------------------------------------------
# V5. Number traceability: every number quoted in Results/Summary text
# ---------------------------------------------------------------------------
s <- summary(m_efr); ci <- exp(confint(m_efr)); hr <- exp(coef(m_efr))
fu <- survfit(Surv(time, status == 0) ~ 1, data = d)
km5 <- function(v, lev) {
  f <- survfit(Surv(time, status) ~ 1, data = d[d[[v]] == lev, ])
  round(100 * summary(f, times = 60)$surv, 1)
}
zp <- sapply(c("km", "rank", "identity", "log"),
             function(tr) cox.zph(m_efr, transform = tr)$table["GLOBAL", "p"])
ia <- anova(m_efr, update(m_efr, . ~ . + pathscat:ln_yesno))
dfb <- rowSums(residuals(m_efr, type = "dfbetas")^2)

trace <- data.frame(
  quoted = c("1,207 patients", "72 deaths", "6.0% died", "56,676 person-months",
             "median age 56", "median follow-up 45.9 mo", "68% tumours <= 2 cm",
             "23% node-positive", "1-y survival 99.7%", "3-y survival 96.6%",
             "5-y survival 91.8%", "5-y <= 2 cm 95.5%", "5-y 2-5 cm 81.3%",
             "5-y node-neg 94.2%", "5-y node-pos 84.0%",
             "HR 2-5 cm 3.32", "CI 2.03-5.44", "HR > 5 cm 4.64", "CI 1.08-19.81",
             "HR nodes 2.25", "CI 1.40-3.62", "interaction LR p 0.49",
             "global PH p min 0.53", "global PH p max 0.78", "LR chi-square 37.2",
             "concordance 0.695", "9 influential patients"),
  text = c("1207", "72", "6.0", "56676", "56", "45.9", "68", "23", "99.7", "96.6",
           "91.8", "95.5", "81.3", "94.2", "84.0", "3.32", "2.03-5.44", "4.64",
           "1.08-19.81", "2.25", "1.40-3.62", "0.49", "0.53", "0.78", "37.2",
           "0.695", "9"),
  recomputed = c(nrow(d), sum(d$status), sprintf("%.1f", 100 * mean(d$status)),
                 round(sum(d$time)), median(d$age),
                 sprintf("%.1f", summary(fu)$table["median"]),
                 round(100 * mean(d$pathscat == "le2")),
                 round(100 * mean(d$ln_yesno == "Yes")),
                 sprintf("%.1f", km[1, "hand_pct"]), sprintf("%.1f", km[2, "hand_pct"]),
                 sprintf("%.1f", km[3, "hand_pct"]),
                 sprintf("%.1f", km5("pathscat", "le2")), sprintf("%.1f", km5("pathscat", "2to5")),
                 sprintf("%.1f", km5("ln_yesno", "No")), sprintf("%.1f", km5("ln_yesno", "Yes")),
                 sprintf("%.2f", hr[1]), sprintf("%.2f-%.2f", ci[1, 1], ci[1, 2]),
                 sprintf("%.2f", hr[2]), sprintf("%.2f-%.2f", ci[2, 1], ci[2, 2]),
                 sprintf("%.2f", hr[4]), sprintf("%.2f-%.2f", ci[4, 1], ci[4, 2]),
                 sprintf("%.2f", ia$`Pr(>|Chi|)`[2]),
                 sprintf("%.2f", min(zp)), sprintf("%.2f", max(zp)),
                 sprintf("%.1f", s$logtest["test"]), sprintf("%.3f", s$concordance[1]),
                 sum(dfb > mean(dfb) + 3 * sd(dfb))))
trace$check <- verdict(trace$text == trace$recomputed)
say("## V5. Number traceability (text of report vs independent recomputation)\n")
say(tab(trace))

# ---------------------------------------------------------------------------
# V6. Independent PH check: time-dependent covariate (lecture notes 2018, 1.8.3)
# ---------------------------------------------------------------------------
m_tt <- coxph(Surv(time, status) ~ pathscat + ln_yesno + tt(ln_yesno == "Yes"),
              data = d, tt = function(x, t, ...) x * log(t))
p_tt <- summary(m_tt)$coefficients[nrow(summary(m_tt)$coefficients), "Pr(>|z|)"]
m_tt2 <- coxph(Surv(time, status) ~ pathscat + ln_yesno + tt(pathscat == "2to5"),
               data = d, tt = function(x, t, ...) x * log(t))
p_tt2 <- summary(m_tt2)$coefficients[nrow(summary(m_tt2)$coefficients), "Pr(>|z|)"]
say("## V6. PH re-checked with a covariate x log(time) interaction\n")
say(tab(data.frame(covariate = c("node-positive x log(t)", "size 2-5 cm x log(t)"),
                   p = signif(c(p_tt, p_tt2), 3),
                   check = verdict(c(p_tt, p_tt2) > 0.05))))

# ---------------------------------------------------------------------------
# V7. Sensitivity analyses: are the conclusions robust?
# ---------------------------------------------------------------------------
fit_hr <- function(m, label) {
  ci <- exp(confint(m)); hr <- exp(coef(m))
  g <- function(term) if (term %in% names(hr))
    sprintf("%.2f (%.2f-%.2f)", hr[term], ci[term, 1], ci[term, 2]) else "-"
  data.frame(model = label, n = m$n, events = m$nevent,
             `HR 2-5 cm` = g("pathscat2to5"), `HR node+` = g("ln_yesnoYes"),
             check.names = FALSE)
}
cc <- subset(d, pathscat != "Unknown" & histgrad != "Unknown" &
               er != "Unknown" & pr != "Unknown")
cc <- droplevels(cc)
d$gt2 <- factor(ifelse(d$pathscat %in% c("2to5", "gt5"), ">2 cm",
                       ifelse(d$pathscat == "le2", "le2", "Unknown")),
                levels = c("le2", ">2 cm", "Unknown"))
sens <- rbind(
  fit_hr(m_efr, "S0 Final model (report)"),
  fit_hr(m_bres, "S1 Breslow ties"),
  fit_hr(coxph(Surv(time, status) ~ pathscat + ln_yesno,
               data = droplevels(subset(d, pathscat != "Unknown"))),
         "S2 Complete case (size known)"),
  fit_hr(coxph(Surv(time, status) ~ pathscat + ln_yesno, data = cc),
         "S3a Final model, complete-case subset (all known)"),
  fit_hr(coxph(Surv(time, status) ~ age + pathscat + ln_yesno + histgrad + er + pr,
               data = cc), "S3b Full model, complete case (all known)"),
  fit_hr(coxph(Surv(time, status) ~ age + pathscat + ln_yesno + histgrad + er + pr,
               data = d), "S4 Full model, Unknown as category"),
  fit_hr(coxph(Surv(time, status) ~ age + pathscat + ln_yesno, data = d),
         "S5 Age forced in")
)
m_gt2 <- coxph(Surv(time, status) ~ gt2 + ln_yesno, data = d)
sens <- rbind(sens, data.frame(model = "S6 Size merged (> 2 cm vs <= 2 cm)",
  n = m_gt2$n, events = m_gt2$nevent,
  `HR 2-5 cm` = sprintf("%.2f (%.2f-%.2f) [> 2 cm]", exp(coef(m_gt2))[1],
                        exp(confint(m_gt2))[1, 1], exp(confint(m_gt2))[1, 2]),
  `HR node+` = sprintf("%.2f (%.2f-%.2f)", exp(coef(m_gt2))[3],
                       exp(confint(m_gt2))[3, 1], exp(confint(m_gt2))[3, 2]),
  check.names = FALSE))
m_num <- coxph(Surv(time, status) ~ pathsize + lnpos, data = raw)
sens_num <- summary(m_num)$conf.int[, c(1, 3, 4)]
say("## V7. Sensitivity analyses\n")
say(tab(sens))
say("Numeric covariates instead of categories (complete case for size): HR per cm = ",
    sprintf("%.2f (%.2f-%.2f)", sens_num[1, 1], sens_num[1, 2], sens_num[1, 3]),
    "; HR per positive node = ",
    sprintf("%.2f (%.2f-%.2f)", sens_num[2, 1], sens_num[2, 2], sens_num[2, 3]),
    "; n = ", m_num$n, ", events = ", m_num$nevent, "\n")

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
all_checks <- c(counts$check, km$check, cmp$check, trace$check,
                verdict(abs(lr_hand - lr_soft) < 0.01), verdict(c(p_tt, p_tt2) > 0.05))
say("## Summary\n")
say(sum(all_checks == "PASS"), " of ", length(all_checks), " automated checks passed.\n")

dir.create("verification", showWarnings = FALSE)
writeLines(out, "verification/verification_results.md", useBytes = TRUE)
cat(out, sep = "\n")
