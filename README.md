# Replication: Zika et al. (2023) – trait anxiety and hidden-state inference

Independent replication of the behavioural analyses and model comparison reported in:

> Zika, O., Wiech, K., Reinecke, A., Browning, M., & Schuck, N. W. (2023). Trait anxiety is associated with hidden state inference during aversive reversal learning. *Nature Communications*, 14, 4203. https://doi.org/10.1038/s41467-023-39825-3

This repository is **not affiliated with the original authors**. Their code and data are at https://github.com/ozika/trait-anxiety-and-state-inference-zika2023.

## What is replicated & added
Exploratory Data Analysis\
Statistics and linear mixed model (LMM)\
Finished the incomplete pipeline for Model fitting to subjects from base models and optimizers from the author's repository\
Created the entire data analysis and statistics replication pipeline from their raw data instead of their pipeline which uses plot-ready(many small) csv files instead of rawdata directly.\
(It is convenient, but some conversions or data organising were not obvious.)

## Outputs and plots

**Difference between high and low stable cue increased with Trait Anxiety**

<img width="300" height="400" alt="ta_vs_mean_prob_regression" src="https://github.com/user-attachments/assets/c8c8a088-a690-4cd9-a834-f118a2d00cbb" />

TA x cue : F(1, 308.3) = 6.91, p-value = 0.009 (there is a significant interaction between them)

**Probability ratings were higher for the high-prob cue than the low-prob cue**

<img width="350" height="400" alt="meanprob_vs_anxiety" src="https://github.com/user-attachments/assets/12130f06-3bdd-45bd-8012-b70ad857e143" />

71.8% vs 30.2% (all subjects mean for each cue); cue main effect F(1, 308.3) = 425.0, p < 0.001

**Above plot - But for different stochasticity(noise) conditions**

<img width="500" height="350" alt="fig2b_rating_by_session" src="https://github.com/user-attachments/assets/eefd31e1-e1e4-4c27-959f-902a810adbd4" />

The high–low cue gap widens from 60/40 to 90/10 (cue × session F(2, 308.3) = 32.63, p < 0.001)\
and is significant in every session (all p < 0.001), as in the paper.\
Dashed lines: true probabilities.

**Model Fit Values(all subjects) - for Onestate vs Nstate**

<img width="400" height="250" alt="bic_vs_contingency" src="https://github.com/user-attachments/assets/a2aea4b2-0854-4099-b052-35ee5a7a739d" />

Lower BIC = better fit. The n-state model wins in every session, with its advantage growing
from 60/40 to 90/10, as in the paper (by smaller margins).

**Trait Anxiety Scores vs Model Fit Regression**

<img width="450" height="350" alt="ta_vs_fit" src="https://github.com/user-attachments/assets/fa568feb-e00a-4700-98a6-9cd8caf11469" />

Trait anxiety correlates with nstate model's relative BIC fit in 90/10\
(r(35) = 0.40, p = 0.014), matching the paper (r = 0.39).\

 **Main Result for replication**

## AI usage ethics
- The plotting aesthetics are ai generated from reference plots. (Not filling in the values/axes/
variables and actually plotting.)
- Debugging and integrity checks are done with ai assistance.
- Used some assistance in converting/looking up syntax parallel of python for matlab. Which I verified afterwards (Since I am more fluent in python and R)
- The code is mine, aside from these minor assistance from ai.

## STEP BY STEP GUIDE
```
0. 0_install_dependencies.R

1. R/1_data_labelling.R
->  creates: data/processed/ labelled_data.csv

2. R/2_plotting_anxiety.R
-> plots: outputs/ meanprob_vs_anxiety.png, ta_vs_mean_prob_regression.png & fig2b_rating_by_session.png

3. R/3_statistical_tests.rmd
-> notebook for the LMM results and statistics.
_step 2 and 3 can be run anytime after step 1 is done, not part of the workflow_

4. R/extract_subjects.R
-> creates:  data/processed/folder(named eg: S3_C90)/*subject.csv
(for all subjects in that criterion)

5. Copy:
The subjectwise csv files into:
state-inference-models_matlab/data/subjectwise_data/

6. Then:
open `Zika_latent_state_inference.prj` in matlab # automatically sets the path and data 
_small tinkering might be needed at times_

7. Then:
run nstate_multifit.mlx and onestate_multifit.mlx
-> creates: outputs/onestate_full_results.csv and outputs/nstate_full_results.csv
warning!: restart sessions in between the scripts

8. Copy `onestate_full_results.csv`, `nstate_full_results.csv` 
from:
state-inference-models_matlab/outputs/   
To:
`data/input/` onestate_full_results.csv and nstate_full_results.csv

9. R/4_plotting_model_fit.R     ->  outputs/ta_vs_fit.png, outputs/bic_vs_contingency.png


All file paths use the [`here`](https://here.r-lib.org/) package, which finds the project root automatically. Run the scripts from inside this repository, for example by opening it as an RStudio project.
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
├── 0_install_dependencies.R   
├── 1_data_labelling.R         
├── extract_subjects.R       
├── 2_plotting_anxiety.R   
├── 3_statistical_tests.rmd
├── 4_plotting_model_fit.R      
├── data/
│   ├── raw/  # put the rawdata_metadata.csv and full_behavioural_raw_data.csv here
│   ├── processed/ # labelled_data.csv
│   └── input/  # put the nstate_full_results.csv & onestate_full_results.csv here  
|__ outputs/               

==============================================================================
|__ state-inference-models_matlab # Model Fitting repo
    |__ data/subjectwise_data/ # put the subjectwise data extracted here
    |__ resources
    |__ scripts
    |__ utils
    |__ outputs
    |__ nstate_multifit.mlx # script for nstate fitting
    |__ onestate_multifit.mlx # script for onestate fitting

==============================================================================
```

## Data Ownership
The data were collected and published by the original authors:
Credits:
```
Zika, Ondrej, Wiech, Katja, Reinecke, Andrea, Browning, Michael, & Schuck, Nicolas. (2023). Raw data for: Trait anxiety is associated with hidden state inference during aversive reversal learning (v1.1.0). Zenodo. https://doi.org/10.5281/zenodo.7746105
```

**Links**
Raw data: https://doi.org/10.5281/zenodo.7746105\
Processed data and code: https://doi.org/10.5281/zenodo.7746122

## Specifications
R version 4.6.2 (2026-10-29)\
Platform: x86_64-redhat-linux-gnu\
Running under: Fedora Linux 44 (KDE Plasma Desktop Edition)\
Package versions: lme4 2.0-6, lmerTest 3.2-1, emmeans 2.0.4, effectsize 1.0.3, ggplot2 4.0.3.

## Citation

If you use this repository, please cite the original paper (above) and the original data and code:

- Zika, O. et al. (2023). Data and code for: Trait anxiety is associated with hidden state inference during aversive reversal learning. https://doi.org/10.5281/zenodo.7746122
- Zika, O. et al. (2023). Raw data for: Trait anxiety is associated with hidden state inference during aversive reversal learning. https://doi.org/10.5281/zenodo.7746105

## Author

Aswin Pradeep ([@Aswin-neuro](https://github.com/Aswin-neuro)) – Integrated BS-MS (Biology major, Data Science minor), IISER Mohali; Student Research Associate, Decision Lab, IIT Kanpur

## Licence
Same as the original authors. Code: GNU GPLv3 (see `LICENSE.md`).
Data: [CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/); files in `data/processed/` are modified from it.\
Exception: the model functions in `state-inference-models_matlab/scripts/models/` and `scripts/config/` come from the
[authors' model repository](https://github.com/ozika/state-inference-models-zika2022), which has no licence.

