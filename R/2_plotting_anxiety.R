# PLOTTING EDA
#rm(list = ls())

library(dplyr)
library(ggplot2)
library(ggsignif)
library(ggrain)
library(lme4)
library(lmerTest)
library(emmeans)
library(gghalves)
library(here)

# 1: Full anxwise split - stable cue rating - High,low cue
df <- read.csv(here::here ("data","processed", "labelled_data.csv"))

## Result 1: HTA vs LTA - mean subj prob/participant
df_plot <- df |>
  dplyr::filter(trtype_str %in% c("hi-prob", "low-prob")) |>
  dplyr::group_by(id, trtype_str) |>
  # for each id for all trials of one stable cue
  dplyr::summarize(mean_prob = mean(subj_prob, na.rm = TRUE), .groups = "drop") |>
  dplyr::left_join(df |> dplyr::distinct(id, ta), by = "id")

nrow(df_plot)

# plot
cols <- c("hi-prob" = "red", "low-prob" = "dodgerblue4")
plot_A <- ggplot2::ggplot(df_plot, ggplot2::aes(x = trtype_str, y = mean_prob, fill = trtype_str, colour = trtype_str)) +
  ggplot2::geom_hline(yintercept = 0.75, colour = cols[1], linetype = "longdash") +
  ggplot2::geom_hline(yintercept = 0.25, colour = cols[2], linetype = "longdash") +
  ggrain::geom_rain(
    rain.side = "r",
    point.args      = list(size = 2, alpha = .5),
    point.args.pos  = list(position = ggplot2::position_jitter(width = .1, seed = 1)),
    boxplot.args    = list(colour = "black", outlier.shape = NA, alpha = .7, linewidth = 1),
    boxplot.args.pos = list(width = .15, position = ggplot2::position_nudge(x = 0)),
    violin.args     = list(colour = "black", alpha = .8, linewidth = 1),
    violin.args.pos = list(side = "r", width = .7, position = ggplot2::position_nudge(x = .15))
  ) +
  ggplot2::stat_summary(fun = mean, geom = "point", shape = 23, size = 4,
                        stroke = 1.5, fill = "white", colour = "black") +
  ggsignif::geom_signif(comparisons = list(c("hi-prob", "low-prob")),
                        annotations = "*", y_position = 0.98, tip_length = 0,
                        colour = "black") +
  ggplot2::guides(fill = ggplot2::guide_legend(override.aes = list(colour = NA, linetype = 0,
                                                                   shape = NA, alpha = 1)))+
  ggplot2::scale_fill_manual(values = cols, name = "Stable cue",
                             labels = c("High-prob Cue", "Low-prob Cue")) +
  ggplot2::scale_colour_manual(values = cols, guide = "none") +
  ggplot2::scale_x_discrete(labels = c("hi-prob" = "HC", "low-prob" = "LC")) +
  ggplot2::scale_y_continuous(limits = c(0, 1)) +
  ggplot2::labs(x = "Cue", y = "Shock probability rating") +
  ggplot2::theme_classic()

plot_A
# save anxiety group vs shock probability rating.
ggplot2::ggsave(here::here("outputs", "meanprob_vs_anxiety.png"), plot = plot_A, width = 5, height = 6, dpi = 300)

#plot LMM
names(df_plot)
df_plot$trtype_str
trait_anxiety= c(0,100)

# plotting
cols <- c("hi-prob" = "red", "low-prob" = "dodgerblue4")
names(df_plot)


plot_B =ggplot2::ggplot(df_plot, ggplot2::aes(x = ta, y = mean_prob, colour = trtype_str, fill = trtype_str)) +
  ggplot2::geom_hline(yintercept = 0.75, colour = cols[1], linetype = "longdash") +
  ggplot2::geom_hline(yintercept = 0.25,  colour = cols[2],  linetype = "longdash") +
  ggplot2::geom_point(position = ggplot2::position_jitter(width = 0.3 , height = 0),
                      size = 2, alpha = .5) +
  ggplot2::geom_smooth(method = "lm", formula = y ~ x, alpha = .3) +
  ggplot2::annotate("text", x = 65, y = 0.52 , label = '') +
  ggplot2::scale_colour_manual(values = cols) +
  ggplot2::scale_fill_manual(values = cols) +
  ggplot2::scale_x_continuous(limits = c(20, 70)) +
  ggplot2::scale_y_continuous(limits = c(0, 1)) +
  ggplot2::labs(x = "Trait anxiety", y = "Mean probability") +
  ggplot2::theme_classic() +
  ggplot2::theme(legend.position = "none")

plot_B
ggplot2::ggsave(here::here("outputs", "ta_vs_mean_prob_regression.png"), plot = plot_B, width = 5, height = 6, dpi = 300)

# plot session-wise probability ratings
# contingency wise - trait anxiety plotting
# one row per participant × cue, averaged over sessions

df_lmm <- df |>
  dplyr::filter(trtype_str %in% c("hi-prob", "low-prob")) |>
  dplyr::group_by(id, ta, contingency, trtype_str) |>
  dplyr::summarize(prob = mean(subj_prob, na.rm = TRUE), .groups = "drop")

# placeholder model - replace with your own spec
m_full <- lmerTest::lmer(prob ~ trtype_str * contingency + (1 | id), data = df_lmm)


cols <-c("hi-prob" = "red", "low-prob" = "dodgerblue4")
dodge <-ggplot2::position_dodge(width = 0.4)

# true probabilities per session
truth <- data.frame(
  contingency = rep(c("60/40", "75/25", "90/10"), each = 2),
  trtype_str  = rep(c("hi-prob", "low-prob"), 3),
  p           = c(0.60, 0.40, 0.75, 0.25, 0.90, 0.10)
) |>
  dplyr::mutate(x = as.numeric(factor(contingency)))

##  mean for each hta and lta in each contingency
em_b <-emmeans::emmeans(m_full, pairwise ~ trtype_str | contingency)
means_b <- summary(em_b$emmeans) |> as.data.frame() # mean per cue per sesh

# HC vs LC test within each session, from the LMM
stars <-summary(emmeans::emmeans(m_full, pairwise ~ trtype_str | contingency)$contrasts) |>
  as.data.frame() |> # this gives the estimated means for each trtype_str level.
  dplyr::mutate(x = as.numeric(factor(contingency)),
                lab = ifelse(p.value < .05, "*", ""))

plot_C <-ggplot2::ggplot(df_lmm, ggplot2::aes(x = contingency, y = prob, fill = trtype_str)) +
  ggplot2::scale_x_discrete() +
  ggplot2::geom_segment(data = truth,
                        ggplot2::aes(x = x - 0.45, xend = x + 0.1, y = p, yend = p, colour = trtype_str),
                        linetype = "dashed", inherit.aes = FALSE) +
  gghalves::geom_half_violin(side = "r", position = ggplot2::position_nudge(x = 0.25),
                             alpha = .7, linewidth = 1) +
  ggplot2::geom_boxplot(position = dodge, width = 0.3, outlier.shape = NA,
                        alpha = .7, linewidth = 1) +
  ggplot2::geom_point(ggplot2::aes(colour = trtype_str),
                      position = ggplot2::position_jitterdodge(jitter.width = 0.1, dodge.width = 0.4, seed = 1),
                      size = 1.8, alpha = .5) +
  ggplot2::geom_segment(data = stars, ggplot2::aes(x = x - 0.1, xend = x + 0.1, y = 1.02, yend = 1.02),
                        inherit.aes = FALSE) +
  ggplot2::geom_text(data = stars, ggplot2::aes(x = x, y = 1.05, label = lab),
                     inherit.aes = FALSE, size = 6) +
  ggplot2::guides(fill = ggplot2::guide_legend(override.aes = list(colour = NA, linetype = 0,
                                                                   shape = NA, alpha = 1))) +
  ggplot2::geom_point(data = means_b, ggplot2::aes(x = contingency, y = emmean, group = trtype_str),
                      position = dodge, shape = 23, stroke = 1.3,
                      fill = 'white', color='black',inherit.aes = FALSE )+
  ggplot2::scale_fill_manual(values = cols, name = "Stable cue",
                             labels = c("High-prob Cue", "Low-prob Cue")) +
  ggplot2::scale_colour_manual(values = cols, guide = "none") +
  ggplot2::scale_y_continuous(limits = c(0, 1.08), breaks = seq(0, 1, .25)) +
  ggplot2::labs(x = "Session", y = "Shock probability rating") +
  ggplot2::theme_classic()

plot_C
# save
ggplot2::ggsave(here::here("outputs", "fig2b_rating_by_session.png"), plot = plot_C, width = 7, height = 5, dpi = 300)