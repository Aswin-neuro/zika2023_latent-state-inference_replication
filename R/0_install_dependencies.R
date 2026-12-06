# Install all R packages used by the project (run once)
pkgs <- c("dplyr", "readr", "here", "ggplot2", "ggsignif", "ggrain", "gghalves",
          "lme4", "lmerTest", "emmeans", "effectsize", "broom",
          "knitr", "kableExtra", "rmarkdown")

missing <- pkgs[!pkgs %in% rownames(installed.packages())]
install.packages(missing, repos = "https://cloud.r-project.org")

# report anything that still isn't installed
failed <- pkgs[!pkgs %in% rownames(installed.packages())]
if (length(failed) > 0) cat("Could not install:", failed, "\n") else cat("All packages installed.\n")

source("install_dependencies.R")                          # defines pkgs
invisible(lapply(pkgs, library, character.only = TRUE))   # load them all so they're listed
writeLines(capture.output(sessionInfo()), "session_info.txt")