# ===========================================================================
# R for Public Health Data Science | CSHR Foundation | Session 1, 26 Dec 2026
# From a public health question to tidy data
#
# Question: Are babies of Scheduled Tribe (ST) mothers in Saraswati district
# more likely to be born with low birth weight, and what explains it?
# Data: data/mch_births_raw.csv (synthetic district MCH register)
# ===========================================================================

# 0. Packages (install once) -------------------------------------------------
# install.packages(c("tidyverse", "janitor", "skimr", "gtsummary"))
library(tidyverse)
library(janitor)

# 1. R in eight minutes -------------------------------------------------------
2 + 3
bw <- c(2400, 3100, NA, 2850)     # birth weights in grams; one is missing
bw

# Predict first, then run: what will these give?
mean(bw)                          # NA: one missing value spoils the mean
mean(bw, na.rm = TRUE)            # 2783.3
bw < 2500                         # TRUE FALSE NA FALSE

# 2. Meet the data ------------------------------------------------------------
raw <- read_csv("data/mch_births_raw.csv")
glimpse(raw)

# Data quality audit before any rate. Type your counts in chat.
raw |> count(`Baby Sex`)          # how many ways is sex written?
raw |> count(Block)               # 5 blocks, how many labels?
summary(raw$`Mother Age`)         # any impossible ages?

# Optional: one-line overview of every column
# skimr::skim(raw)

# 3. Clean and build indicators ----------------------------------------------
births <- raw |>
  clean_names() |>                               # "Mother Age" -> mother_age
  # clean_names() makes names consistent, not always the names you want
  rename(any_of(c(tribal = "tribal_st", hb_g_dl = "hb_g_d_l"))) |>
  distinct() |>                                  # drop exact duplicate rows
  mutate(
    block    = str_to_title(str_trim(block)),
    baby_sex = case_when(
      str_to_lower(baby_sex) %in% c("f", "female") ~ "Female",
      str_to_lower(baby_sex) %in% c("m", "male")   ~ "Male"),
    delivery_place = case_when(
      str_to_lower(str_trim(delivery_place)) %in%
        c("public facility", "govt hospital", "phc") ~ "Public facility",
      str_to_lower(str_trim(delivery_place)) == "home" ~ "Home",
      TRUE ~ delivery_place),
    hb_g_dl    = na_if(hb_g_dl, -99),            # -99 was a missing code
    mother_age = if_else(mother_age < 15 | mother_age > 49, NA, mother_age),
    # Spot the error: what goes wrong if lbw is made BEFORE this line?
    birth_weight_g = if_else(birth_weight_g < 10,
                             birth_weight_g * 1000, birth_weight_g),
    delivery_date = dmy(delivery_date)
  ) |>
  mutate(
    lbw     = birth_weight_g < 2500,             # low birth weight
    anaemia = hb_g_dl < 11,                      # anaemia in pregnancy
    anc4    = anc_visits >= 4,                   # 4+ ANC visits
    preterm = gest_age_weeks < 37
  )

# Check the fixes worked
births |> count(baby_sex)
births |> count(delivery_place)

# Exercise (6 min): fix delivery_place yourself, then create anc4

# Save the clean copy; the raw file is never edited
write_csv(births, "data/mch_births_mine.csv")

# 4. Explore: place, person, time ---------------------------------------------
# Poll first: guess the district LBW %  (answer: 14.7%)
births |> summarise(lbw_pct = round(100 * mean(lbw), 1))

births |>
  group_by(tribal) |>
  summarise(n = n(), lbw_pct = round(100 * mean(lbw), 1))

births |>
  group_by(block) |>
  summarise(n = n(), lbw_pct = round(100 * mean(lbw), 1)) |>
  arrange(desc(lbw_pct))

ggplot(births, aes(x = birth_weight_g)) +
  geom_histogram(binwidth = 100, fill = "steelblue", colour = "white") +
  geom_vline(xintercept = 2500, linetype = "dashed") +
  labs(x = "Birth weight (g)", y = "Births",
       title = "Birth weight, Saraswati district, 2025") +
  theme_minimal()

births |>
  group_by(block, tribal) |>
  summarise(lbw_pct = 100 * mean(lbw), .groups = "drop") |>
  ggplot(aes(x = block, y = lbw_pct, fill = tribal)) +
  geom_col(position = "dodge") +
  labs(x = NULL, y = "Low birth weight (%)", fill = "ST mother") +
  theme_minimal()

# Exercise (6 min), step 1: LBW % by anaemia
births |>
  filter(!is.na(anaemia)) |>
  group_by(anaemia) |>
  summarise(n = n(), lbw_pct = round(100 * mean(lbw), 1))

# Step 2 (stretch): anaemia AND tribal status together
births |>
  filter(!is.na(anaemia)) |>
  group_by(anaemia, tribal) |>
  summarise(n = n(), lbw_pct = round(100 * mean(lbw), 1), .groups = "drop")
# In chat: where does the ST gap sit? What might explain it?

# Homework --------------------------------------------------------------------
# 1. LBW % for teenage mothers (under 20) vs mothers aged 20 or more
# 2. LBW % by anc4 and tribal status together
# Post one sentence on what you found.
