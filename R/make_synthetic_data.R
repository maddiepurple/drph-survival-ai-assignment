# Create a synthetic breast cancer survival dataset with the same structure
# (variable names, types, SPSS value labels) as the real data.
#
# No real records are used: each covariate is drawn from approximate category
# proportions, and survival times are simulated from an exponential model that
# depends on tumour size and lymph node status. The values are NOT real patients
# and the results from this file will differ from the report.

library(haven)
library(tidyverse)
library(here)

set.seed(2026)
n <- 1207

lab <- function(x, labels, label) labelled(x, labels = labels, label = label)

# Covariates ----------------------------------------------------------------
pathscat <- sample(c(1, 2, 3, NA), n, replace = TRUE, prob = c(0.68, 0.23, 0.02, 0.07))
pathsize <- case_when(
  pathscat == 1 ~ round(runif(n, 0.1, 2.0), 1),
  pathscat == 2 ~ round(runif(n, 2.1, 5.0), 1),
  pathscat == 3 ~ round(runif(n, 5.1, 9.0), 1),
  TRUE ~ NA_real_
)
ln_yesno <- rbinom(n, 1, 0.23)
lnpos    <- ifelse(ln_yesno == 1, rpois(n, 3) + 1, 0)
age      <- round(pmin(pmax(rnorm(n, 56, 13), 22), 88))
histgrad <- sample(c(1, 2, 3, NA), n, replace = TRUE, prob = c(0.07, 0.43, 0.27, 0.23))
er       <- sample(c(0, 1, NA), n, replace = TRUE, prob = c(0.28, 0.44, 0.28))
pr       <- ifelse(is.na(er), NA,
                   ifelse(er == 1, rbinom(n, 1, 0.75), rbinom(n, 1, 0.2)))

# Survival times --------------------------------------------------------------
# Higher hazard for larger tumours and node-positive patients
lp <- 1.2 * (pathscat %in% 2) + 1.5 * (pathscat %in% 3) + 0.8 * ln_yesno
event_time  <- rexp(n, rate = 0.0025 * exp(lp))
censor_time <- runif(n, 3, 134)
time   <- round(pmin(event_time, censor_time), 3)
status <- as.numeric(event_time <= censor_time)

# Assemble with SPSS-style labels ---------------------------------------------
synthetic <- tibble(
  id       = seq_len(n),
  age      = labelled(age, label = "Age (years)"),
  pathsize = labelled(pathsize, label = "Pathologic Tumor Size (cm)"),
  lnpos    = labelled(lnpos, label = "Positive Axillary Lymph Nodes"),
  histgrad = lab(histgrad, c(Unknown = 4), "Histologic Grade"),
  er       = lab(er, c(Negative = 0, Positive = 1, Unknown = 2),
                 "Estrogen Receptor Status"),
  pr       = lab(pr, c(Negative = 0, Positive = 1, Unknown = 2),
                 "Progesterone Receptor Status"),
  status   = lab(status, c(Censored = 0, Died = 1), "Status"),
  pathscat = lab(pathscat, c(`0 cm` = 0, `<= 2 cm` = 1, `2-5 cm` = 2, `> 5 cm` = 3),
                 "Pathological Tumor Size (Categories)"),
  ln_yesno = lab(ln_yesno, c(No = 0, Yes = 1), "Lymph Nodes?"),
  time     = labelled(time, label = "Time (months)")
)

dir.create(here("data"), showWarnings = FALSE)
write_sav(synthetic, here("data", "synthetic_breast_cancer.sav"))

cat("Synthetic data written:", n, "rows,", sum(status), "deaths\n")
