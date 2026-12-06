# Model fitting (MATLAB)

Fits the 1-state (gradual learning) and n-state (state inference) models of Zika et al. (2023) 
to each participant's reversal-cue shock-probability ratings, and saves the fit results (including BIC) 
used by the R analyses.

This folder is adapted from the original authors' model code: https://github.com/ozika/state-inference-models-zika2022. 
All credit for the models belongs to the original authors (see [Credits](#credits)). 
This is not an official release of their code.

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

## Requirements

- MATLAB (**R2026a** the version you used; the original repository states MATLAB 2018 or later)
- Statistics and Machine Learning Toolbox (the model code uses `betapdf` and `normpdf`)
**BADS v1.1.1** is included in `state-inference-models/utils/bads` and is added to the MATLAB path
  automatically when you open the project. Newer BADS versions do not work with this
  code by default (see [Known issues](#known-issues)).
  ```bash
  git clone --branch v1.1.1 https://github.com/acerbilab/bads.git
  ```
  ```matlab
  addpath(genpath('path/to/bads'))
  ```

## Some Steps in Detail

1. Open `Zika_latent_state_inference.prj` in MATLAB (this sets up the paths).
2. Run `nstate_multifit.mlx`(for fitting to Nstate model) & `onestate_multifit.mlx`(for fitting to Onestate model)
- to get a csv file containing subjectwise fitted parameter values, NLL and BIC in the `/output` directory.

**Input:** one CSV per participant, written by `R/extract_subjects.R`. The model code expects:
- outcomes coded `0` = no shock, `1` = shock
- ratings on a 0–1 scale (ratings of exactly 0 are set to 0.001 before the likelihood is computed)

**Output** (written to `/output`):
- `onestate_full_results.csv` and `nstate_full_results.csv`: one row per participant file. 
- `R/4_plotting_model_fit.R` reads the `Subject` (input file name) and `BIC` columns.

## Models

Both models represent the belief about shock probability as a beta distribution, Beta(α, β). 
The predicted rating is the mode of that distribution, (α − 1) / (α + β − 2), and its standard deviation is the uncertainty of the state.

**1-state model (gradual learning).** After a shock, α ← λ(α + τ<sub>sh</sub>) and β ← λβ. After no shock, β ← λ(β + τ<sub>nosh</sub>) and α ← λα. λ acts as decay (forgetting). α and β are kept above 1, and α + β is capped at 30.
Free parameters, with bounds from the original config file: τ<sub>sh</sub>, τ<sub>nosh</sub> ∈ [0, 2]; α<sub>0</sub>, β<sub>0</sub> ∈ [1, 10]; λ ∈ [0.001, 0.999], fitted in log space.

**n-state model (state inference).** Each state is a beta distribution updated as in the 1-state model; inactive states decay by λ. The model tracks a running surprise, S<sub>t</sub> = (1 − π) S<sub>t−1</sub> + π |O<sub>t</sub> − P̂<sub>t</sub>|. When S exceeds σ·η (σ = uncertainty of the current state), the model compares the existing states and switches to the most likely one or keeps the current one. When S also exceeds σ·η·q, it switches to a suitable existing state or, if none exists, creates a new one. q grows with the number of states following a Chinese Restaurant Process, so each new state is harder to create.
Free parameters: the five above plus the threshold η ∈ [1, 10]; in the original config, λ ∈ [0.0001, 0.9999].

**Fitting and comparison.** Parameters are estimated by minimising the negative log-likelihood of the ratings with BADS (Acerbi & Ma, 2017), restarting from several starting points (`noruns` in the config files). The likelihood of each rating is the density of the active state's beta distribution at that rating: −log(0.0001 + BetaPDF(rating | α<sub>t</sub>, β<sub>t</sub>)). The models are compared with BIC. In the R analyses, relative fit = BIC<sub>1-state</sub> − BIC<sub>n-state</sub>, so positive values favour the n-state model.

Full equations: Methods section of Zika et al. (2023).

## Notes on the original implementation

Differences between the public model code and the paper's Methods, found in the original repository's files (**TODO:** check these against the settings you used):

- **Number of fitting runs:** `config_1state_model.m` sets 45 runs; `config_nstate_model.m` sets 5. The paper states 45 runs for every model.
- **Bounds on λ** differ between the two configs (see [Models](#models)).
- **Surprise weight π** is fixed at 0.3 in `nstate_model.m`; the paper's main text does not report this value.

## Known issues

- **BADS version.** The models run with BADS v1.1.1. 
Newer BADS versions do not work with this code by default and gave this error:
```
bads.m 597
line 596
acqoptoptions = optimset('Display','off','GradObj','off',...
'TolX',optimState.TolMesh,'TolFun',options.TolFun);
removed 'DerivativeCheck','off',
```

In the following scripts this exact error was popping up

```
search/searchOptim.m
search/searchMax.m
utils/gpHyperOptimize.m
```

## My contributions

1. Completed the model-fitting pipeline for each subjects. Input is subjectwise csv files
2. Found that newer versions of BADS do not work with the original model code by default, and identified BADS v1.1.1 as a working version. Did not check the lower versions yet.
3. Wrote the input-preparation step (`R/extract_subjects.R`), which writes one reversal-cue file per participant and session, with data-integrity checks.
4. Connected the fit results to the R analyses (`R/4_plotting_model_fit`): trait anxiety vs relative model fit in the 90/10 session, and demeaned BIC per session.
(output from Onestate and Nstate fitting are needed for the 4_plotting_model_fit)
5. Corrected the bounds from 1 to 1.01 for alpha_0 and beta_0 from the actual scripts. Because they capped alpha and beta with 1.01.
While alpha_0 and beta_0 had 1 included. (division by zero issue if they got 1 during random initiations)

Model comparison results are summarised in the [main README](../README.md).

## Credits

- **Original model code:** Ondrej Zika and Nicolas W. Schuck (software credit in the paper), https://github.com/ozika/state-inference-models-zika2022
- **Paper:** Zika, O., Wiech, K., Reinecke, A., Browning, M., & Schuck, N. W. (2023). Trait anxiety is associated with hidden state inference during aversive reversal learning. *Nature Communications*, 14, 4203. https://doi.org/10.1038/s41467-023-39825-3 (preprint: bioRxiv, 2022, https://doi.org/10.1101/2022.04.01.483303)
- **BADS:** Acerbi, L., & Ma, W. J. (2017). Practical Bayesian optimization for model fitting with Bayesian adaptive direct search. *Advances in Neural Information Processing Systems 30*, 1834–1844. https://github.com/acerbilab/bads

## Licence

- The original model code is © its authors. The original repository has no licence file (checked December 2026), so default copyright applies. **TODO:** confirm reuse with the original authors and state the agreed terms here.
- BADS is licensed under GPL-3.0 and is not included in this repository.
