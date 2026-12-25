# Practice datasets

## Session 1: WHO TB burden estimates (`who_tb_hiv.csv`)

WHO Global Tuberculosis Programme estimates for 218 countries and territories,
2000 to 2017: 3,850 rows (one per country per year), 18 columns. The same file
is used in Dr. Arun Mitra's other R courses (there named
`who_tubercolosis_data.csv`). Column meanings are in `who_tb_dictionary.csv`.

Points participants find in the audit:

- 9 countries have fewer than 18 years because countries split or formed
  (Serbia and Montenegro, Sudan and South Sudan, the Netherlands Antilles).
- `case_fatality_ratio` is missing in 3,643 rows; HIV columns in 319.
- TB deaths by HIV status sit in two columns, a reason to use `pivot_longer()`.

## Session 2: district caesarean data (`district_caesarean.csv`)

713 NFHS-6 districts with caesarean rates (overall, public, private, with NFHS suppression notes), institutional and public-facility births, women overweight and thin, child stunting, and region. Two columns, `hotspot` and `hotspot_sector`, come from Arun Mitra's ongoing caesarean analysis: **unpublished, for teaching only**. Variables are described in `district_dictionary.csv`.
