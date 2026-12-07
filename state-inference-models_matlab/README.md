# Model fitting (MATLAB)

Fits the 1-state (gradual learning) and n-state (state inference) models of Zika et al. (2023)\
to each participant's reversal-cue shock-probability ratings, and saves the fit results (including BIC) 
used by the R analyses.

This folder is adapted from the original authors' model code:\
https://github.com/ozika/state-inference-models-zika2022.\
All credit for the models belongs to the original authors (see [Credits](#credits)).\ 
This is not an official release of their code.

## How to run:
```
1. Matlab: open project -> **state-inference-models_matlab/Zika_latent_state_inference.prj**

2. Run onestate_multifit.mlx first section -> save using the second section of notebook

3. Run nstate_multifit.mlx first & second section

Note: section-1 and section-2 of both notebooks should be ran one after another.
Note: Restart the session after running each notebook

You will get onestate_multifit.mlx and nstate_multifit.mlx in state_inference..../output/
```

**Added Feature: Pausing and resuming**

Press **Ctrl+C** to pause. Rerun the script to continue; finished subjects are skipped.\
But matlab shall not be closed until one notebook running is complete.

**Why resuming is safe:** fitted subjects are kept in `results` and skipped by file name.\
Before each subject, the random number generator is reset (`rng(77, 'twister')`), which
restarts the same fixed sequence of random numbers. Each fit therefore depends only on its
own data, and a resumed run gives the same results as an uninterrupted one.

**Limits:** progress is lost if MATLAB closes, and the subject files must not change between
pausing and resuming.
Full equations: Methods section of Zika et al. (2023).

## Known Issues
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

1. Completed the model-fitting pipeline for each subjects. Input is subjectwise csv files. eg `subject.csv`

2. Found that newer versions of BADS do not work with the original model code by default, and identified BADS v1.1.1 as a working version. Did not check the lower versions yet.

3. Wrote the input-preparation step (`R/extract_subjects.R`), which writes one reversal-cue file per participant and session, with data-integrity checks.

4. Connected the fit results to the R analyses (`R/4_plotting_model_fit`): trait anxiety vs relative model fit in the 90/10 session, and demeaned BIC per session.\
(output from Onestate and Nstate fitting are needed for the 4_plotting_model_fit)

5. Corrected the bounds from 1 to 1.01 for alpha_0 and beta_0 from the actual scripts. Because they capped alpha and beta with 1.01.\
If alpha_0 and beta_0 had 1 included. It would result in division by zero for mode calculation of beta distribution. When alpha = beta = 1.

Model comparison results are summarised in the [main README](../README.md).

### Errors in my code & Fixes:
1. The previously reproduced results did not replicate exactly to zika's values.
- Because I added a feature to continue the running where you left off. But there was no random seed value set per subject inside BADS. So continuing the fitting after distruption will result in a different random seed.

2. Bounds are under evaluation ...

## Credits

- **Original model code:** Ondrej Zika and Nicolas W. Schuck (software credit in the paper), https://github.com/ozika/state-inference-models-zika2022
- **Paper:** Zika, O., Wiech, K., Reinecke, A., Browning, M., & Schuck, N. W. (2023). Trait anxiety is associated with hidden state inference during aversive reversal learning. *Nature Communications*, 14, 4203. https://doi.org/10.1038/s41467-023-39825-3 (preprint: bioRxiv, 2022, https://doi.org/10.1101/2022.04.01.483303)
- **BADS:** Acerbi, L., & Ma, W. J. (2017). Practical Bayesian optimization for model fitting with Bayesian adaptive direct search. *Advances in Neural Information Processing Systems 30*, 1834–1844. https://github.com/acerbilab/bads

## Licence

- The original model code is © its authors. The original repository has no licence file (checked December 2026), so default copyright applies.
- BADS is licensed under GPL-3.0 and is not included in this repository.
