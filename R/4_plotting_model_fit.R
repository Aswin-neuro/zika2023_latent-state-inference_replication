# WARNING: Need model fitting output for one state and nstate
# in the input for using this script
#rm(list = ls()) # Recommended to run this
library(dplyr)
library(here)
library(ggplot2)

### 1. load data

refdf <-read.csv(here::here("data", "processed", "labelled_data.csv"))
nstate_bic <-read.csv(here::here("data", "input", "nstate_full_results.csv")) |>
  dplyr::mutate(specID = tools::file_path_sans_ext(Subject))
onestate_bic <- read.csv(here::here("data", "input", "onestate_full_results.csv")) |>
  # replace with the 1-state refit file once it exists
  dplyr::mutate(specID = tools::file_path_sans_ext(Subject))

# warn if the two model files don't contain the same participants
only_n <-setdiff(nstate_bic$specID, onestate_bic$specID)
only_1 <-setdiff(onestate_bic$specID, nstate_bic$specID)
if (length(only_n) + length(only_1) > 0) {
  warning("Participants in only one model file: ", paste(c(only_n, only_1), collapse = ", "))
}

### 1. plot: ta vs model fit (only for 90/10 condition)
# check:one TA value per session, 90/10, Experiment III
ta_df <- refdf |>
  dplyr::filter(contingency == "90/10", study == 3) |>
  dplyr::distinct(specID, ta)
# checking if one value per participant
stopifnot(nrow(ta_df) == dplyr::n_distinct(ta_df$specID))

# relative fit: > 0 favours the n-state model
fit_df <- dplyr::inner_join(
  nstate_bic  |> dplyr::select(specID, BIC_nstate   = BIC),
  onestate_bic |> dplyr::select(specID, BIC_onestate = BIC),
  by = "specID"
) |>
  dplyr::mutate(rel_fit = BIC_onestate - BIC_nstate) |>
  dplyr::inner_join(ta_df, by = "specID")

# check that no 90/10 participant was dropped by the joins (paper: N = 37)
missing_ids <- setdiff(ta_df$specID, fit_df$specID)
if (length(missing_ids) > 0) warning("Dropped ", paste(missing_ids, collapse = ", "))
nrow(fit_df)

# Pearson correlation
ct  <- cor.test(fit_df$rel_fit, fit_df$ta)
r_obs  <- unname(ct$estimate)

lab <- sprintf("italic(r) == %.3f*','~~italic(p) == %.4f", r_obs, ct$p.value)
ta_vs_fit <- ggplot2::ggplot(fit_df, ggplot2::aes(x = rel_fit, y = ta)) +
  ggplot2::geom_vline(xintercept = 0, linetype = "dashed") +
  ggplot2::geom_smooth(method = "lm", formula = y ~ x, se = TRUE,
                       colour = "black", fill = "grey85", linewidth = 0.8) +
  ggplot2::geom_point(ggplot2::aes(colour = rel_fit), size = 3) +
  ggplot2::scale_colour_gradient(low = "deeppink4", high = "dodgerblue") +
  ggplot2::annotate("text", x = Inf,  y = Inf,  label = lab, parse = TRUE, hjust = 1.1, vjust = 1.5) +
  ggplot2::annotate("text", x = -Inf, y = -Inf, label = "1-state", hjust = -0.1, vjust = -0.5, size = 3.5) +
  ggplot2::annotate("text", x = Inf,  y = -Inf, label = "n-state", hjust = 1.1,  vjust = -0.5, size = 3.5) +
  ggplot2::theme_classic(base_size = 12) +
  ggplot2::theme(legend.position = "none") +
  ggplot2::labs(x = "Relative fit in 90/10", y = "Trait anxiety", title = "Replicated")

ggplot2::ggsave(here::here("outputs", "ta_vs_fit.png"), plot = ta_vs_fit, width = 7, height = 5, dpi = 300)


### Plot 2: mean BIC per model and session(demeaned)
cont_df <- refdf |> dplyr::distinct(specID, contingency)

bic_long <- dplyr::bind_rows(
  onestate_bic |> dplyr::select(specID, BIC) |> dplyr::mutate(model = "1-state"),
  nstate_bic |> dplyr::select(specID, BIC) |> dplyr::mutate(model = "n-state")
) |>
  dplyr::inner_join(cont_df, by = "specID") |>
  dplyr::group_by(contingency, specID) |>
  dplyr::filter(dplyr::n_distinct(model) == 2) |> # keep only participants fitted by both models
  dplyr::ungroup()

bic_long |> dplyr::count(contingency, model) # expect 36, 88, 37 per model

bic_sum <- bic_long |>
  dplyr::group_by(contingency, model) |>
  dplyr::summarise(BIC = mean(BIC), .groups = "drop") |>
  dplyr::group_by(contingency) |>
  dplyr::mutate(BIC_dm = BIC - mean(BIC)) |>
  dplyr::ungroup()

print(bic_sum)

bic_vs_contingency <- ggplot2::ggplot(bic_sum, ggplot2::aes(x = model, y = BIC_dm, fill = model)) +
  ggplot2::geom_col(colour = "black", linewidth = 0.8, width = 0.7) +
  ggplot2::geom_hline(yintercept = 0) +
  ggplot2::scale_y_continuous(breaks = seq(-10, 10, by = 5)) +
  ggplot2::facet_wrap(~contingency) +
  ggplot2::scale_fill_manual(values = c("1-state" = "deeppink4", "n-state" = "dodgerblue")) +
  ggplot2::scale_x_discrete(labels = c("1_s", "n_s")) +
  ggplot2::theme_classic(base_size = 13) +
  ggplot2::theme(legend.position = "bottom",
                 legend.title = ggplot2::element_blank(),
                 strip.background = ggplot2::element_rect(fill = "grey")) +
  ggplot2::labs(x = NULL, y = "BIC (demeaned)", title = "Replicated")

ggplot2::ggsave(here::here("outputs", "bic_vs_contingency.png"), plot = bic_vs_contingency, width = 7, height = 5, dpi = 300)