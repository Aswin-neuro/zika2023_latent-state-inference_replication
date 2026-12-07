## SCRIPT: LABELING AND CALCULATING MEDIAN
#rm(list = ls())  # recommended to run this

library(ggplot2)
library(here)
library(dplyr)

df_real <- read.csv(here::here("data", "raw", "full_behavioural_raw_data.csv"))
df_meta <- read.csv(here::here("data", "raw", "rawdata_metadata.csv"))
eps <- .Machine$double.eps

#checks
head(df_real)
names(df_meta)

length(unique(df_real$id))
length(unique(df_meta$ids))

range(df_real$Subjective_Probability)
unique(df_real$Subjective_Probability)

#concatenation of ta and ta_grp
df_store <- df_real |> 
  dplyr::left_join(df_meta |> dplyr::select(specID, ta),
                   by = 'specID', relationship="many-to-one")

#doing subjective rating conversion.
stai_df <- df_store |>
  dplyr::mutate(subj_prob = ifelse(Subjective_Probability > 1,
                                   Subjective_Probability / 1000,
                                   Subjective_Probability)) |> 
  dplyr::mutate(subj_prob = pmin(pmax(subj_prob, 0+eps), 1-eps)
  )

#post checks
range(stai_df$subj_prob)
max(stai_df$subj_prob)
min(stai_df$subj_prob)

#export 
write.csv(stai_df,here::here("data","processed", "labelled_data.csv"))
