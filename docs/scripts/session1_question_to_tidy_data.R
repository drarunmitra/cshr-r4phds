# =============================================================================
# R for Public Health Data Science · CSHR Foundation webinar
# Session 1 · From a public health question to tidy data
# Dr. Arun Mitra Peddireddy · AIIMS Bibinagar · 26 December 2026
#
# Data: data/who_tb_hiv.csv (WHO TB burden estimates, 2000 to 2017)
# Keep this script in your RStudio Project. Run it one line at a time
# (Ctrl + Enter) as we go.
# =============================================================================

library(tidyverse)
library(here)
library(gtsummary)

# ---- 1. Load and look --------------------------------------------------------
filepath <- here("data", "who_tb_hiv.csv")
tb <- read_csv(filepath)
tb
tb |> glimpse()          # 3850 rows, 18 columns

# ---- 2. Tidy data: a variable hiding in the column names ---------------------
tb |>
  filter(country == "India", year %in% c(2000, 2017)) |>
  select(country, year, mort_nohiv_number, mort_hiv_number) |>
  pivot_longer(
    cols = starts_with("mort_"),
    names_to = "hiv_status",
    names_pattern = "mort_(.*)_number",
    values_to = "deaths"
  )

# ---- 3. Explore with dplyr ---------------------------------------------------
tb |> distinct(who_region)
tb |> count(who_region)
tb |> count(who_region) |> arrange(-n)
tb |> filter(country == "India")

indian_subcont <- c("India", "Nepal", "Pakistan", "Bangladesh",
                    "Afghanistan", "Sri Lanka")
tb |>
  filter(country %in% indian_subcont) |>
  count(country)

tb |>
  summarize(n = n(),
            n_countries = n_distinct(country),
            n_years = n_distinct(year),
            mean_hiv_percent = mean(hiv_percent, na.rm = TRUE),
            sd_hiv_percent = sd(hiv_percent, na.rm = TRUE))

tb |>
  group_by(who_region) |>
  summarize(n_countries = n_distinct(country),
            mean_inc = mean(incidence_100k, na.rm = TRUE),
            sd_inc = sd(incidence_100k, na.rm = TRUE)) |>
  ungroup()

tb |>
  mutate(ind_sub = if_else(country %in% indian_subcont,
                           "Indian Subcontinent", "Others")) |>
  group_by(ind_sub) |>
  summarize(n_countries = n_distinct(country),
            mean_inc = mean(incidence_100k, na.rm = TRUE),
            sd_inc = sd(incidence_100k, na.rm = TRUE)) |>
  ungroup()

# One year, so each country appears once

# The typical country, or the whole region?
tb |>
  filter(year == 2017) |>
  group_by(who_region) |>
  summarise(
    countries   = n(),
    median_rate = median(incidence_100k),
    weighted_rate = 100000 * sum(incidence_number) / sum(pop)
  ) |>
  arrange(desc(weighted_rate))

# ---- Exercise 1 (3 min) ------------------------------------------------------
# Question: number of countries and median mort_100k in each region, 2017.
# Bonus: add the population-weighted death rate and explain the largest gap.


# ---- 4. Draw with ggplot2 ----------------------------------------------------
# Build one plot, step by step.

# Step 1: name the data (a blank canvas)
tb |>
  filter(year == 2017) |>
  ggplot()

# Step 2: map columns to axes
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = incidence_100k,
             y = mort_100k))

# Step 3: add a geometry
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = incidence_100k,
             y = mort_100k)) +
  geom_point()

# Step 4: colour by region (from a column, so inside aes)
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = incidence_100k,
             y = mort_100k,
             colour = who_region)) +
  geom_point()

# Step 5: add a trend line
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = incidence_100k,
             y = mort_100k)) +
  geom_point(aes(colour = who_region)) +
  geom_smooth(method = "lm", colour = "black")

# Step 6: say what it shows
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = incidence_100k,
             y = mort_100k)) +
  geom_point(aes(colour = who_region)) +
  geom_smooth(method = "lm", colour = "black") +
  labs(title = "More TB, more TB deaths",
       x = "Incidence per 100,000",
       y = "Deaths per 100,000",
       colour = "WHO region",
       caption = "Source: WHO, 2017")

# Step 7: clean the look
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = incidence_100k,
             y = mort_100k)) +
  geom_point(aes(colour = who_region)) +
  geom_smooth(method = "lm", colour = "black") +
  labs(title = "More TB, more TB deaths",
       x = "Incidence per 100,000",
       y = "Deaths per 100,000",
       colour = "WHO region",
       caption = "Source: WHO, 2017") +
  scale_colour_viridis_d() +
  theme_minimal(base_size = 13)

# One variable
tb |>
  filter(year == 2017) |>
  ggplot() +
  geom_histogram(aes(x = incidence_100k), binwidth = 50,
                 fill = "#0f5257", colour = "white")

# Two variables
tb |>
  filter(year == 2017) |>
  ggplot(aes(x = who_region, y = incidence_100k, fill = who_region)) +
  geom_boxplot(alpha = .75, outlier.shape = NA) +
  geom_jitter(width = .12, alpha = .35, size = 1.2) +
  theme(legend.position = "none")

# The plot from the first slide
tb |>
  filter(country %in% indian_subcont) |>
  ggplot(aes(x = year, y = mort_100k, colour = country)) +
  geom_line(linewidth = 1) +
  geom_point(size = 1.5) +
  facet_wrap(~ country, nrow = 2) +
  scale_colour_brewer(palette = "Dark2") +
  labs(title = "TB deaths by country, 2000 to 2017",
       x = NULL, y = "Estimated TB deaths per 100,000",
       caption = "Source: WHO TB burden estimates") +
  theme(legend.position = "none")

# Save it with code, not with a screenshot
dir.create("output", showWarnings = FALSE)
ggsave("output/fig1_tb_deaths.png",
       width = 9, height = 4.5, dpi = 300, bg = "white")

# ---- Exercise 2 (5 min) ------------------------------------------------------
# Question: write a title that states the finding, not the variables.
# Bonus: plot incidence_100k instead, and explain Bangladesh.


# ---- 5. Summary tables with gtsummary (we do this in Session 2) ----
tb_3 <- tb |> filter(year == 2017, who_region %in% c("AFR", "EUR", "SEA"))

tb |>
  filter(year == 2017) |>
  select(incidence_100k, hiv_percent, mort_100k, case_detection_percent) |>
  tbl_summary()

tb_3 |>
  select(who_region, incidence_100k, hiv_percent,
         mort_100k, case_detection_percent) |>
  tbl_summary(by = who_region, missing_text = "Missing") |>
  add_p() |>
  add_overall() |>
  bold_labels()

tb_3 |>
  select(who_region, incidence_100k, hiv_percent,
         mort_100k, case_detection_percent) |>
  tbl_summary(
    by = who_region,
    label = list(
      incidence_100k         ~ "TB incidence per 100,000",
      hiv_percent            ~ "HIV-positive among TB cases (%)",
      mort_100k              ~ "TB deaths per 100,000",
      case_detection_percent ~ "Case detection (%)"
    )
  ) |>
  add_overall() |>
  bold_labels()

# ---- Exercise 3 (3 min) ------------------------------------------------------
# Question: make incidence_group (100 or more, or under 100) and add it to the table.
# Bonus: export the table to Word.
tb |>
  filter(year == 2017) |>
  mutate(incidence_group = if_else(incidence_100k >= 100,
                                   "100 or more", "Under 100"))

# ---- Take home ---------------------------------------------------------------
# Choose six other countries. Make one figure and one table.
# Bring both to Session 2.
