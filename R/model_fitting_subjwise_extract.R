# Warning: NEED to run 1_data_labelling first before running this script

# CATEGORICAL EXTRACTION OF SUBJECTS into respective csvs
######################################
## Define SUBJECT EXTRACT specs here##
######################################

#rm(list = ls()) # recommended to run this
data <- read.csv(here("data", "processed", "labelled_data.csv"))

# which experiment to extract from:
# experiments 1 and 2 only have 75/25 contingency
# only experiment 3 has all {90/10, 75/25, 60/40}
unique(data$study)
study_num <- "3" # SET STUDY NUMBER HERE

# which contingencies are available
data |>
  dplyr::filter(study == study_num) |>
  dplyr::distinct(contingency) |>
  print()

contingency_val <- "90/10" #SET CONTINGENCY HERE

overwrite <- FALSE # OVERWRITE EXISTING FOLDER
prob_range <- c(0,1)

library(dplyr)
library(readr)
library(here)

##################################
## 1. Load with col type stated ##
##################################

names(data)
range(data$subj_prob, na.rm = TRUE)
sum(is.na(data$subj_prob))
overwrite <- TRUE # overwrite already created folder

# folder name is built from the inputs
# e.g. study 3, 90/10 -> "S3_C90"
last_folder <- sprintf("S%s_C%s", study_num, sub("/.*", "", contingency_val))

######################
## 2. Sanity Checks ##
######################

# sanity check the inputs before filtering
available <- unique(data$contingency[as.character(data$study) == study_num])
if (!contingency_val %in% available) {
  stop(sprintf("contingency '%s' not found in study %s. Available: %s",
               contingency_val, study_num, paste(available, collapse = ", ")))
}

# keep reversal trials, drop session 0, one study + contingency
df <- data |>
  filter(trial_type_str == "rev",
         Session != 0,
         as.character(study) == study_num,
         contingency == contingency_val) |>
  select(specID, study, Session, Trial, Outcome_Type, Learning_Phase,
         subj_prob, trial_type_str, contingency) |>
  rename(Subjective_Probability = subj_prob)

if (nrow(df) == 0) {
  stop("filter returned 0 rows - check study_num / contingency_val")
}
cat(sprintf("%d subjects, %d rows\n", n_distinct(df$specID), nrow(df)))

# NAs in the columns the model actually uses
na_counts <- colSums(is.na(df[, c("Trial", "Outcome_Type", "Subjective_Probability")]))
print(na_counts)
if (any(na_counts > 0)) {
  warning("NAs present in model columns - decide how to handle them")
}

# trial ranges per subject and session (pseudorandom lengths)
trial_per_id <- df |>
  group_by(specID, Session) |>
  summarise(min_trial = min(Trial), max_trial = max(Trial), n = n(),
            .groups = "drop")

# to see the number of random trials 
unique(trial_per_id$min_trial)
unique(trial_per_id$max_trial)


# output folder - refuse to wipe an existing one unless told to
out_dir <- here("data", "processed", last_folder)
if (dir.exists(out_dir)) {
  if (!overwrite) {
    stop(sprintf("%s already exists. Set overwrite <- TRUE to replace it.", out_dir))
  }
  unlink(out_dir, recursive = TRUE)
}
dir.create(out_dir, recursive = TRUE)

###########################
## 3. subjectwise export###
###########################

for (pid in unique(df$specID)) {
  df1 <- df |>
    filter(specID == pid) |>
    select(Session, Trial, Outcome_Type, Learning_Phase,
           Subjective_Probability, trial_type_str, contingency) |>
    arrange(Session, Trial)
  
  # same trial number twice in one session = something upstream is wrong
  dups <- df1 |> count(Session, Trial) |> filter(n > 1)
  if (nrow(dups) > 0) {
    stop(sprintf("ID %s: duplicate Trial numbers within a session", pid))
  }
  
  out_path <- file.path(out_dir, sprintf("%s.csv", pid))
  write_csv(df1, out_path)
  cat(sprintf("Extracted %d trials for ID %s -> %s\n", nrow(df1), pid, out_path))
}
