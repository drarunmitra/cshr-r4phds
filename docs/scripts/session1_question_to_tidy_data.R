# =============================================================================
# R for Public Health Data Science · CSHR Foundation webinar
# Session 1 · From a public health question to tidy data
# Dr. Arun Mitra Peddireddy · AIIMS Bibinagar · 26 December 2026
#
# Data: data/who_tb_hiv.csv (WHO TB burden estimates, 2000 to 2017)
# Keep this script in your RStudio Project. Run it one line at a time
# (Ctrl + Enter) as we go.
# =============================================================================

# ---- 0. Packages -------------------------------------------------------------
library(tidyverse)   # readr, dplyr, tidyr, ggplot2 and friends

# ---- 1. R in eight minutes ---------------------------------------------------
2 + 3
inc <- c(204, 221, NA, 152)   # TB incidence per 100,000: India, Bangladesh, ?, Nepal
inc
mean(inc)                     # predict first: what will this give?
mean(inc, na.rm = TRUE)       # 192.3: na.rm is a decision, not a formality
inc > 200

# ---- 2. The question ---------------------------------------------------------
# India carries about a quarter of the world's TB.
# Is TB falling in India and its neighbours, and how does HIV change the
# picture across WHO regions?

# ---- 3. Meet the data --------------------------------------------------------
tb <- read_csv("data/who_tb_hiv.csv")
glimpse(tb)
dim(tb)          # 3850 rows, 18 columns
names(tb)

# ---- 4. Exercise 1: audit before any rate (3 min) ---------------------------
tb |> count(who_region)                       # 6 WHO regions
tb |> count(country) |> filter(n < 18)        # 9 countries lack some years. Why?
tb |> summarise(across(everything(), ~ sum(is.na(.x))))
# case_fatality_ratio is missing in 3643 of 3850 rows: do not use it

# ---- 5. Tidy data ------------------------------------------------------------
# TB deaths sit in two columns: mort_hiv_100k and mort_nohiv_100k.
# "HIV status" is a variable hiding in the column names.
tb_deaths <- tb |>
  select(country, who_region, year, mort_hiv_100k, mort_nohiv_100k) |>
  pivot_longer(
    cols         = c(mort_hiv_100k, mort_nohiv_100k),
    names_to     = "hiv_status",
    values_to    = "deaths_100k"
  ) |>
  mutate(hiv_status = if_else(hiv_status == "mort_hiv_100k",
                              "HIV-positive", "HIV-negative"))
tb_deaths

# ---- 6. Wrangle and build indicators -----------------------------------------
indian_subcont <- c("India", "Nepal", "Pakistan", "Bangladesh",
                    "Afghanistan", "Sri Lanka")

tb <- tb |>
  mutate(
    rate_check   = incidence_number / pop * 1e5,          # does the rate add up?
    missed_100k  = incidence_100k - new_incidence_100k,   # estimated minus notified
    subcontinent = if_else(country %in% indian_subcont, "Indian subcontinent", "Others"),
    burden       = case_when(
      incidence_100k < 10  ~ "Low (<10)",
      incidence_100k < 100 ~ "Moderate (10-99)",
      incidence_100k < 300 ~ "High (100-299)",
      .default             = "Very high (300+)"
    ),
    burden = fct_relevel(burden, "Low (<10)", "Moderate (10-99)",
                         "High (100-299)", "Very high (300+)")
  )

# Spot the error: the mean of country rates is not the region's rate
tb |>
  filter(year == 2017) |>
  group_by(who_region) |>
  summarise(
    countries   = n(),
    mean_of_rates = round(mean(incidence_100k), 1),
    pooled_rate   = round(sum(incidence_number) / sum(pop) * 1e5, 1)
  ) |>
  arrange(desc(pooled_rate))
# EMR: 67 by averaging, 113 pooled. Pakistan is large and has a high rate.

# ---- 7. Exercise 2: your turn (6 min) ----------------------------------------
# a) How many countries fall in each burden band in 2017?
tb |> filter(year == 2017) |> count(burden)     # 55, 97, 38, 26
# b) India's missed cases per 100,000 in 2000 and 2017
tb |> filter(country == "India", year %in% c(2000, 2017)) |>
  select(year, incidence_100k, new_incidence_100k, missed_100k)

# ---- 8. Explore: place, person, time -----------------------------------------
# Poll: guess India's 2017 incidence per 100,000
tb |> filter(country == "India", year == 2017) |> select(incidence_100k)   # 204

# Time: India and its neighbours
tb |>
  filter(country %in% indian_subcont) |>
  ggplot(aes(x = year, y = incidence_100k, colour = country)) +
  geom_line(linewidth = 1) +
  labs(x = NULL, y = "TB incidence per 100,000", colour = NULL,
       title = "TB incidence, Indian subcontinent, 2000 to 2017",
       caption = "Source: WHO TB burden estimates") +
  theme_minimal(base_size = 14)

# Place: HIV share of TB cases by WHO region, 2017
tb |>
  filter(year == 2017, !is.na(hiv_percent)) |>
  ggplot(aes(x = fct_reorder(who_region, hiv_percent), y = hiv_percent)) +
  geom_boxplot(fill = "#cfe3e4") +
  labs(x = "WHO region", y = "% of TB cases who are HIV-positive") +
  theme_minimal(base_size = 14)

# ---- 9. Exercise 3: which region fell most? (6 min) --------------------------
tb |>
  filter(year %in% c(2000, 2017)) |>
  group_by(who_region, year) |>
  summarise(rate = sum(incidence_number) / sum(pop) * 1e5, .groups = "drop") |>
  pivot_wider(names_from = year, values_from = rate, names_prefix = "y") |>
  mutate(change_pct = round(100 * (y2017 - y2000) / y2000, 1)) |>
  arrange(change_pct)
# EUR -42.8%, AFR -28.6%, WPR -27.8%, SEA -23.3%, AMR -22.2%, EMR -10.9%

# ---- Homework ----------------------------------------------------------------
# 1. Plot India's incidence and notification rates on one chart, 2000 to 2017.
#    Where is the gap widest? (Hint: pivot_longer, then colour = measure)
# 2. Using tb_deaths, compare TB deaths by HIV status in AFR and SEA in 2017.
