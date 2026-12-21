# ===========================================================================
# R for Public Health Data Science | CSHR Foundation | Session 2, 27 Dec 2026
# From evidence to communication: how do caesarean hotspot districts differ?
# Data: data/district_caesarean.csv (one row per NFHS-6 district)
# ===========================================================================

# 1. Packages ----------------------------------------------------------------
library(tidyverse)
library(gtsummary)

# 2. Meet the district table -------------------------------------------------
districts <- read_csv("data/district_caesarean.csv")
glimpse(districts)

# One row = one district. Conclusions are about districts, not women
# (the ecological fallacy).

# Keep the districts that were tested for hotspots (drops 3 island districts)
districts <- districts |>
  filter(hotspot != "Not tested")
districts |> count(hotspot)
districts |> count(hotspot_sector)

# Missing private-sector rates are not random: NFHS suppresses rates based on
# fewer than 25 births. Where are they missing?
districts |>
  group_by(region) |>
  summarise(n = n(),
            missing = sum(is.na(cs_private)),
            pct_missing = round(100 * missing / n))

# 3. Describe ----------------------------------------------------------------
# Too many or too few caesareans? WHO reference bands
districts <- districts |>
  mutate(cs_band = case_when(cs_all < 10 ~ "Below 10%",
                             cs_all < 15 ~ "10 to 15%",
                             TRUE        ~ "15% or more"),
         cs_band = fct_relevel(cs_band, "Below 10%", "10 to 15%"))
districts |> count(cs_band)
districts |> count(region, cs_band) |>
  pivot_wider(names_from = cs_band, values_from = n, values_fill = 0)

districts |>
  group_by(hotspot) |>
  summarise(
    n               = n(),
    mean_cs         = mean(cs_all),
    median_cs       = median(cs_all),
    mean_public_fac = mean(public_facility_births)
  )

ggplot(districts, aes(x = region, y = cs_all)) +
  geom_boxplot(outlier.shape = NA) +
  geom_jitter(width = 0.15, alpha = 0.3) +
  geom_hline(yintercept = c(10, 15), linetype = "dashed") +
  labs(x = NULL, y = "Caesarean births (%)",
       title = "District caesarean rates by region, NFHS-6") +
  theme_minimal()

# Table 1 by hotspot status
tbl1 <- districts |>
  select(hotspot, region, cs_public, cs_private, inst_births,
         public_facility_births, women_overweight, women_thin, child_stunting) |>
  tbl_summary(
    by = hotspot,
    statistic = all_continuous() ~ "{mean} ({sd})",
    label = list(cs_public ~ "Caesarean, public facilities (%)",
                 cs_private ~ "Caesarean, private facilities (%)",
                 inst_births ~ "Institutional births (%)",
                 public_facility_births ~ "Births in public facilities (%)",
                 women_overweight ~ "Women overweight or obese (%)",
                 women_thin ~ "Women thin (%)",
                 child_stunting ~ "Children stunted (%)"),
    missing_text = "Missing (suppressed)"
  ) |>
  add_overall()
tbl1

# 4. Inferential example 1: compare means (t-test) --------------------------
# Poll: should we t-test cs_all by hotspot? (No: hotspots were defined from
# cs_all, so the test would be circular.)

# Do hotspot districts have a lower share of births in public facilities?
# Predict first: will the difference be positive or negative?
t.test(public_facility_births ~ hotspot, data = districts)
# R reports No minus Yes: about +5.7 points (95% CI 2.3 to 9.0)
# Read: difference in means, its 95% CI, then the p-value.
# Neighbouring districts are not independent, so treat p-values as optimistic.

# Compare like with like: the same question within one region
districts |>
  group_by(region, hotspot) |>
  summarise(n = n(),
            overweight = mean(women_overweight),
            stunting   = mean(child_stunting), .groups = "drop")

t.test(women_overweight ~ hotspot, data = districts)   # all India: large gap
south <- districts |> filter(region == "South")
t.test(women_overweight ~ hotspot, data = south)       # South only: no gap
# In chat: why did the gap disappear? (Region confounds the comparison.)

# 5. Inferential example 2: compare proportions (chi-square) ----------------
# Are hotspot districts spread evenly across regions?
tab <- table(districts$region, districts$hotspot)
tab
chisq.test(tab)
chisq.test(tab)$expected   # all 5 or more? if not, use fisher.test()

# Exercise (4 min): is high child stunting (30% or more) associated with
# hotspot status?
districts <- districts |>
  mutate(stunting_high = if_else(child_stunting >= 30, "Yes", "No"))
chisq.test(table(districts$stunting_high, districts$hotspot))
# Spot the problem: why can't we cross cs_band with hotspot?

# Add t-test p-values to Table 1, so they match the tests above
tbl1 |> add_p(test = all_continuous() ~ "t.test")

# Optional stretch --------------------------------------------------------------
# Correlation (about districts, not individual women)
ggplot(districts, aes(x = women_overweight, y = cs_all)) +
  geom_point(alpha = 0.4) + theme_minimal()
cor.test(~ cs_all + women_overweight, data = districts)
# Paired t-test: private vs public caesarean rate in the same district
t.test(districts$cs_private, districts$cs_public, paired = TRUE)

# Homework: answer Day 1's question with Day 2's tools --------------------------
# births <- read_csv("data/mch_births_clean.csv") |>
#   mutate(lbw = birth_weight_g < 2500, anaemia = hb_g_dl < 11, anc4 = anc_visits >= 4)
# births |> select(tribal, lbw, birth_weight_g, anaemia, anc4) |>
#   tbl_summary(by = tribal) |> add_p()
# chisq.test(table(births$tribal, births$lbw))
# t.test(birth_weight_g ~ tribal, data = births)
