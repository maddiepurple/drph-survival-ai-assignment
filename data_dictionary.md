# Data dictionary

Dataset: breast cancer survival cohort, SPSS format (`Breast cancer survival_AAA.sav`, **not included** in this repository).
A synthetic file with the same structure is provided at `data/synthetic_breast_cancer.sav`.

1,207 patients, one row per patient, 11 variables.

| Variable | Label (SPSS) | Type | Values / units | Missing (real data) | Use in analysis |
|---|---|---|---|---|---|
| `id` | — | Numeric | Patient identifier (sequential number, not identifiable) | 0 | Duplicate check only |
| `age` | Age (years) | Numeric | Years at diagnosis (22–88) | 0 | Covariate (continuous) |
| `pathsize` | Pathologic Tumor Size (cm) | Numeric | Centimetres | 86 | Data-entry check against `pathscat` |
| `lnpos` | Positive Axillary Lymph Nodes | Numeric | Count of positive nodes | 0 | Data-entry check against `ln_yesno` |
| `histgrad` | Histologic Grade | Labelled numeric | 1, 2, 3 (4 = Unknown, not used in the file) | 287 → "Unknown" | Covariate (categorical; ref = Grade 1) |
| `er` | Estrogen Receptor Status | Labelled numeric | 0 = Negative, 1 = Positive (2 = Unknown, not used in the file) | 338 → "Unknown" | Covariate (categorical; ref = Negative) |
| `pr` | Progesterone Receptor Status | Labelled numeric | 0 = Negative, 1 = Positive (2 = Unknown, not used in the file) | 356 → "Unknown" | Covariate (categorical; ref = Negative) |
| `status` | Status | Labelled numeric | 0 = Censored, 1 = Died | 0 | **Event indicator** (event = death) |
| `pathscat` | Pathological Tumor Size (Categories) | Labelled numeric | 1 = ≤ 2 cm, 2 = 2–5 cm, 3 = > 5 cm (0 = 0 cm, no patients) | 86 → "Unknown" | Covariate (categorical; ref = ≤ 2 cm) |
| `ln_yesno` | Lymph Nodes? | Labelled numeric | 0 = No, 1 = Yes | 0 | Covariate (categorical; ref = No) |
| `time` | Time (months) | Numeric | Months from diagnosis to death or last follow-up (2.6–133.8) | 0 | **Survival time** |

**Derived coding used in the analysis**

- Missing values in `pathscat`, `histgrad`, `er` and `pr` are recoded to an explicit "Unknown" category, so all patients are kept.
- Time origin (t = 0) is the date of diagnosis. Censoring is right censoring: alive at the end of the study, lost to follow-up, or withdrawn.
