# Replication: Zika et al. (2023) – trait anxiety and hidden-state inference

Independent replication of the behavioural analyses and model comparison reported in:

> Zika, O., Wiech, K., Reinecke, A., Browning, M., & Schuck, N. W. (2023). Trait anxiety is associated with hidden state inference during aversive reversal learning. *Nature Communications*, 14, 4203. https://doi.org/10.1038/s41467-023-39825-3

This repository is **not affiliated with the original authors**. Their code and data are at https://github.com/ozika/trait-anxiety-and-state-inference-zika2023.

## What is replicated

- Shock-probability ratings for the two stable cues: effects of cue type, session (contingency) and trait anxiety, using linear mixed models
- Figures of stable-cue ratings by cue, session and trait anxiety
- Model comparison of the 1-state (gradual learning) and n-state (state inference) models using BIC, per session
- The association between trait anxiety and relative model fit in the 90/10 session

## STEP BY STEP GUIDE
```
0. 0_install_dependencies.R
1. R/1_data_labelling.R          ->  data/processed/labelled_data.csv
2. R/extract_subjects.R    ->  data/processed/S<study>_C<contingency>/<participant>.csv   (once per session)
Copy:
The subjectwise csv files into:
state-inference-models_matlab/data/processed/subjectwise_data/

Then:
open `Zika_latent_state_inference.prj` in matlab

Then:
run nstate_multifit.mlx and onestate_multifit.mlx

Before running 4_plotting_model_fit.R.
Copy `onestate_full_results.csv`, `nstate_full_results.csv` 
from:
state-inference-models_matlab/output   
To:
`data/input/` onestate_full_results.csv, nstate_full_results.csv

R/4_plotting_model_fit.R     ->  outputs/ta_vs_fit.png, outputs/bic_vs_contingency.png
```

## Results at a glance
| Analysis | Original paper | This replication |
|---|---|---|
| Mean rating, stable-high vs stable-low cue | 71.8% vs 30% | 71.8% vs 30.2% |
| Cue main effect | F(1, 308) = 435.8, p < 0.001 | F(1, 308.3) = 425.0, p < 0.001 |
| Cue × session interaction | F(1, 308) = 33.83, p < 0.001 | F(2, 308.3) = 32.63, p < 0.001 |
| High vs low cue within each session | all t > 4.9, p < 0.001 | t(242) = 4.93, 16.88, 16.73; all p < 0.001 |
| Trait anxiety × cue interaction | F(1, 308) = 6.91, p = 0.009 | F(1, 308.3) = 6.91, p = 0.009 |
| Trait anxiety slope, stable-high vs stable-low cue | β = 0.0024 vs −0.0024 | β = 0.00235 vs −0.00236 |
| Difference between those slopes | t(242) = 2.63, p = 0.009 | t(242) = 2.63, p = 0.009 |
| Mean BIC, 1-state vs n-state, 60/40 | −84 vs −91 | −83.5 vs −89.1 |
| Mean BIC, 1-state vs n-state, 75/25 | −133 vs −143 | −134 vs −141 |
| Mean BIC, 1-state vs n-state, 90/10 | −116 vs −132 | −116 vs −129 |
| Trait anxiety vs relative model fit, 90/10 | r(36) = 0.39, p = 0.017 | r(35) = 0.40, p = 0.014 |

## Repository structure

```

==============================================================================
├── 0_install_dependencies.R   # installs all required R packages
├── 1_data_labelling.R         # merges raw ratings with trait anxiety scores, rescales ratings to 0–1
├── extract_subjects.R       # writes one reversal-cue file per participant, for model fitting
├── 2_plotting_anxiety.R             # figures of stable-cue ratings
├── 3_statistical_tests.rmd       # linear mixed models for stable-cue ratings
├── 4_plotting_model_fit.R        # trait anxiety vs relative model fit; mean BIC per session
├── data/
│   ├── raw/                 # original data files (see Data)
│   ├── processed/           # created by the scripts
│   └── input/               # model-fitting results used by model_fit_plots.R
|__ outputs/                 # saved figures

==============================================================================
|__ state-inference-models_matlab # Model Fitting repo
    |__ data/subjectwise_data/ # put the subjectwise data extracted here
    |__ resources
    |__ scripts
    |__ utils
    |__ outputs
    |__ nstate_multigfit.mlx # script for nstate fitting
    |__ onestate_multifit.mlx # script for onestate fitting

==============================================================================
```

## Data

The data were collected and published by the original authors:

- Raw data: https://doi.org/10.5281/zenodo.7746105
- Processed data and code: https://doi.org/10.5281/zenodo.7746122

Place `full_behavioural_raw_data.csv` and `rawdata_metadata.csv` in `data/raw/`.

**TODO:** state whether the data files are included in this repository, and under which licence.

## How to run

**Requirements:** R (**TODO:** version – run `R.version.string`). Install all packages once:

```r
source("0_install_dependencies.R")
```

All file paths use the [`here`](https://here.r-lib.org/) package, which finds the project root automatically. Run the scripts from inside this repository, for example by opening it as an RStudio project.

Run the scripts in this order:

1. **`label_data.R`** – creates `data/processed/labelled_data.csv`
2. **`extract_subjects.R`** – creates `data/processed/S<study>_C<contingency>/`, one CSV per participant. Set `study_num` and `contingency_val` at the top and run once per session.
3. **Model fitting** – produces `data/input/nstate_full_results.csv` and `data/input/onestate_full_results.csv`. **TODO:** describe where the fitting code is and how to run it.
4. **`eda_plots.R`** – saves stable-cue figures to `outputs/`
5. **`stats_notebook.Rmd`** – linear mixed model results
6. **`model_fit_plots.R`** – saves `outputs/ta_vs_fit.png` and `outputs/bic_vs_contingency.png`

## Outputs and plots
**trait anxiety vs mean probability regression**

<img width="500" height="600" alt="ta_vs_mean_prob_regression" src="https://github.com/user-attachments/assets/c8c8a088-a690-4cd9-a834-f118a2d00cbb" />

**Trait anxiety scores vs Model fit regression**

<img width="600" height="450" alt="ta_vs_fit" src="https://github.com/user-attachments/assets/fa568feb-e00a-4700-98a6-9cd8caf11469" />

**Subjective probability Ratings vs Trait Anxiety groups (median split)**

<img width="450" height="600" alt="meanprob_vs_anxiety" src="https://github.com/user-attachments/assets/12130f06-3bdd-45bd-8012-b70ad857e143" />

**Above plot - But for different stochasticities(noise) conditions**

<img width="600" height="400" alt="fig2b_rating_by_session" src="https://github.com/user-attachments/assets/d894d192-5dbb-4360-bcff-797ea5d431e5" />

**Model fit values(all subjects) - for Onestate vs Nstate **

<img width="600" height="400" alt="bic_vs_contingency" src="https://github.com/user-attachments/assets/a2aea4b2-0854-4099-b052-35ee5a7a739d" />

## AI usage ethics
- The plotting aesthetics are entirely ai generated from reference plots. Not filling in the values/axes/variables and actually plotting.
- Debugging and integrity checks are done with ai assistance.
- The code is mine, aside from these.
  
## Specifications
R version 4.6.2 (2026-10-29)
Platform: x86_64-redhat-linux-gnu
Running under: Fedora Linux 44 (KDE Plasma Desktop Edition)
Package versions: lme4 2.0-6, lmerTest 3.2-1, emmeans 2.0.4, effectsize 1.0.3, ggplot2 4.0.3.

## Citation

If you use this repository, please cite the original paper (above) and the original data and code:

- Zika, O. et al. (2023). Data and code for: Trait anxiety is associated with hidden state inference during aversive reversal learning. https://doi.org/10.5281/zenodo.7746122
- Zika, O. et al. (2023). Raw data for: Trait anxiety is associated with hidden state inference during aversive reversal learning. https://doi.org/10.5281/zenodo.7746105

## Author

Aswin Pradeep ([@Aswin-neuro](https://github.com/Aswin-neuro)) – Integrated BS-MS (Biology major, Data Science minor), IISER Mohali; Student Research Associate, Decision Lab, IIT Kanpur

## Licence

The data remain under the original authors' licence.
