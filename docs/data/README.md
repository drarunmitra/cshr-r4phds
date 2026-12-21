# Practice datasets

## Session 1: MCH births, Saraswati district (synthetic)

**Fully synthetic.** No real person, place or record is in these files. "Saraswati district" and its five blocks are fictional. Values were simulated (Python, `numpy`, seed 2612) to look like a district maternal and child health register, loosely shaped by NFHS-5 patterns. Safe to share publicly.

## Files

| File | Rows | Use |
|---|---|---|
| `mch_births_raw.csv` | 605 | Session 1: import, inspect and clean |
| `mch_births_clean.csv` | 600 | Fallback for anyone who doesn't finish cleaning, and the Day 2 homework |
| `data_dictionary.csv` | 17 | Variable names (raw and clean), descriptions, codes and units |
| `generate_mch_births.py` | | Script that regenerates both files |

One row = one mother and her most recent live birth in 2025.

## Built-in problems in the raw file (for the cleaning exercise)

1. Column names with spaces, brackets and capitals (`"Hb (g/dL)"`), fixed with `janitor::clean_names()`.
2. Five exact duplicate rows.
3. Inconsistent labels: `baby_sex` has `F`, `female`, `FEMALE`, `M`, `male`; `delivery_place` has `Govt hospital`, `PHC`, `public facility`; `block` has `giriwada`. (Trailing spaces in `home ` and `Vanagiri ` are removed by `read_csv()` itself.)
4. Missing values: blank `hb_g_dl` (30) and `anc_visits` (12), plus `-99` used as a missing code in `hb_g_dl` (6).
5. Impossible ages: 99 and 3.
6. Unit error: 8 birth weights entered in kilograms (for example `2.63`).
7. Dates stored as text in `dd-mm-yyyy`, parsed with `lubridate::dmy()`.

## Derived variables participants create

- `lbw` = birth weight below 2500 g (about 15%)
- `anaemia` = Hb below 11 g/dL (about 42%)
- `preterm` = gestational age below 37 weeks
- `anc4` = 4 or more ANC visits (about 57%)

Built-in associations (so the analysis "finds" something): low birth weight is more common among ST mothers (20% vs 12%), with anaemia, fewer ANC visits, shorter gestation, teenage mothers and lower wealth. Caesarean rates are higher in private facilities (about 43%) than public (about 13%).

## Session 2: district caesarean data (`district_caesarean.csv`)

713 NFHS-6 districts with caesarean rates (overall, public, private, with NFHS suppression notes), institutional and public-facility births, women overweight and thin, child stunting, and region. Two columns, `hotspot` and `hotspot_sector`, come from Arun Mitra's ongoing caesarean analysis: **unpublished, for teaching only**. Variables are described in `district_dictionary.csv`.
