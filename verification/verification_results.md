# Verification results

Data file: `real data`  
R 4.5.1, survival 3.8.3

## V1. Independent data reconstruction

| quantity | report | independent | check |
| --- | --- | --- | --- |
| patients | 1207 | 1207 | PASS |
| deaths | 72 | 72 | PASS |
| pathscat Unknown | 86 | 86 | PASS |
| histgrad Unknown | 287 | 287 | PASS |
| er Unknown | 338 | 338 | PASS |
| pr Unknown | 356 | 356 | PASS |
| node-positive | 278 | 278 | PASS |

## V2. Kaplan-Meier survival by hand vs `survfit()`

| months | report_pct | hand_pct | survfit_pct | check |
| --- | --- | --- | --- | --- |
| 12 | 99.7 | 99.7 | 99.7 | PASS |
| 36 | 96.6 | 96.6 | 96.6 | PASS |
| 60 | 91.8 | 91.8 | 91.8 | PASS |

## V3. Log-rank test by hand vs `survdiff()` (lymph node involvement)

| statistic | report | hand | survdiff | check |
| --- | --- | --- | --- | --- |
| chi-square (1 df) | 16 | 15.99 | 15.99 | PASS |

## V4. Cox coefficients: own optimiser vs `coxph()`

| term | own_b | coxph_breslow_b | coxph_efron_b | own_se | coxph_se | check |
| --- | --- | --- | --- | --- | --- | --- |
| pathscat2to5 | 1.2012 | 1.2012 | 1.2011 | 0.251 | 0.251 | PASS |
| pathscatgt5 | 1.5338 | 1.5337 | 1.5337 | 0.7411 | 0.7411 | PASS |
| pathscatUnknown | 0.4705 | 0.4706 | 0.4705 | 0.4464 | 0.4464 | PASS |
| ln_yesnoYes | 0.8098 | 0.8097 | 0.8097 | 0.2427 | 0.2427 | PASS |

## V5. Number traceability (text of report vs independent recomputation)

| quoted | text | recomputed | check |
| --- | --- | --- | --- |
| 1,207 patients | 1207 | 1207 | PASS |
| 72 deaths | 72 | 72 | PASS |
| 6.0% died | 6.0 | 6.0 | PASS |
| 56,676 person-months | 56676 | 56676 | PASS |
| median age 56 | 56 | 56 | PASS |
| median follow-up 45.9 mo | 45.9 | 45.9 | PASS |
| 68% tumours <= 2 cm | 68 | 68 | PASS |
| 23% node-positive | 23 | 23 | PASS |
| 1-y survival 99.7% | 99.7 | 99.7 | PASS |
| 3-y survival 96.6% | 96.6 | 96.6 | PASS |
| 5-y survival 91.8% | 91.8 | 91.8 | PASS |
| 5-y <= 2 cm 95.5% | 95.5 | 95.5 | PASS |
| 5-y 2-5 cm 81.3% | 81.3 | 81.3 | PASS |
| 5-y node-neg 94.2% | 94.2 | 94.2 | PASS |
| 5-y node-pos 84.0% | 84.0 | 84.0 | PASS |
| HR 2-5 cm 3.32 | 3.32 | 3.32 | PASS |
| CI 2.03-5.44 | 2.03-5.44 | 2.03-5.44 | PASS |
| HR > 5 cm 4.64 | 4.64 | 4.64 | PASS |
| CI 1.08-19.81 | 1.08-19.81 | 1.08-19.81 | PASS |
| HR nodes 2.25 | 2.25 | 2.25 | PASS |
| CI 1.40-3.62 | 1.40-3.62 | 1.40-3.62 | PASS |
| interaction LR p 0.49 | 0.49 | 0.49 | PASS |
| global PH p min 0.53 | 0.53 | 0.53 | PASS |
| global PH p max 0.78 | 0.78 | 0.78 | PASS |
| LR chi-square 37.2 | 37.2 | 37.2 | PASS |
| concordance 0.695 | 0.695 | 0.695 | PASS |
| 9 influential patients | 9 | 9 | PASS |

## V6. PH re-checked with a covariate x log(time) interaction

| covariate | p | check |
| --- | --- | --- |
| node-positive x log(t) | 0.575 | PASS |
| size 2-5 cm x log(t) | 0.333 | PASS |

## V7. Sensitivity analyses

| model | n | events | HR 2-5 cm | HR node+ |
| --- | --- | --- | --- | --- |
| S0 Final model (report) | 1207 | 72 | 3.32 (2.03-5.44) | 2.25 (1.40-3.62) |
| S1 Breslow ties | 1207 | 72 | 3.32 (2.03-5.44) | 2.25 (1.40-3.62) |
| S2 Complete case (size known) | 1121 | 66 | 3.34 (2.04-5.46) | 2.13 (1.29-3.50) |
| S3a Final model, complete-case subset (all known) | 660 | 40 | 2.25 (1.19-4.25) | 2.34 (1.24-4.38) |
| S3b Full model, complete case (all known) | 660 | 40 | 1.89 (0.98-3.66) | 2.06 (1.06-4.00) |
| S4 Full model, Unknown as category | 1207 | 72 | 3.16 (1.90-5.27) | 2.19 (1.34-3.58) |
| S5 Age forced in | 1207 | 72 | 3.21 (1.96-5.28) | 2.15 (1.33-3.48) |
| S6 Size merged (> 2 cm vs <= 2 cm) | 1207 | 72 | 3.37 (2.08-5.48) [> 2 cm] | 2.28 (1.42-3.65) |

Numeric covariates instead of categories (complete case for size): HR per cm = 1.74 (1.46-2.07); HR per positive node = 1.09 (1.04-1.14); n = 1121, events = 66

## Summary

44 of 44 automated checks passed.

