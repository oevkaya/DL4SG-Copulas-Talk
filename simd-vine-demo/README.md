# Vine copulas for SIMD 2020 domain indicators (Lothian)

A step-by-step demo, of how bivariate and vine copulas can be applied to 
Scottish Index of Multiple Deprivation (SIMD) 2020
indicators. It uses only the main functions of **`copula`** 
and **`rvinecopulib`**.

## Folder structure

```
simd_vine_demo/
├── simd_vine_demo.qmd        Quarto source (the demo)
├── simd_vine_demo.html       Rendered, self-contained output
├── references.bib            References cited in the document
├── README.md
├── R/
│   ├── 00_install.R          Installs the required R packages
│   └── helpers.R             Plot/table helpers (no modelling code)
├── data/
│   ├── raw/
│   │   └── lothian_data.csv  966 Lothian data zones x 26 standardised SIMD
│   │                         indicators (+ an unused cluster label column)
│   └── processed/
│       └── lothian_u7_pseudo_obs.csv   Pseudo-observations used for the vine
└── outputs/
    ├── figures/              PNGs for slides (tau heatmap, ties, trees, pairs)
    └── tables/               CSVs: bivariate fits, pair-copulas, vine
                              comparison, joint deprivation probabilities
```

## How to run

1. Install R (≥ 4.1) and Quarto (≥ 1.4, https://quarto.org).
2. In R, run `source("R/00_install.R")`.
3. From this folder, run:

   ```bash
   quarto render simd_vine_demo.qmd
   ```

Rendering takes about 1–2 minutes (the 26-indicator vine and the GOF bootstrap
are the slowest steps). Everything in `data/processed/` and `outputs/` is
regenerated on each render.

## Content

| Part | Steps | Main functions |
|------|-------|----------------|
| Data | 7 indicators, one per SIMD domain; ties; Kendall's tau | `cor(method = "kendall")` |
| A: bivariate | Income vs Attainment: pseudo-observations, rotated families, selection, tail dependence, GOF, simulation | `pobs`, `fitCopula`, `rotCopula`, `bicop`, `lambda`, `gofCopula`, `rbicop`, `contour` |
| B: vine | R-vine fit, tree plots, C/D-vine, truncation, threshold, Gaussian/TLL comparison, simulation check, joint deprivation probabilities, 26-indicator vine, tie sensitivity | `vinecop`, `summary`, `plot`, `contour`, `cvine_structure`, `dvine_structure`, `rvinecop`, `pairs_copula_data` |

## Notes

* **Data source:** `lothian_data.csv` is taken from
  https://github.com/guanyu-chen-gy/vines4simd20 (Guanyu Chen). It is derived
  from SIMD 2020v2, Scottish Government. The indicators are z-scores, which
  leaves ranks, and therefore copulas, unchanged.
* **Ties:** several rates are whole percentages. The demo breaks ties at random
  with `copula::pobs(ties.method = "random")`, which respects `set.seed()`.
  `rvinecopulib::pseudo_obs(ties_method = "random")` uses its own C++ random
  generator and is **not** reproducible across runs.
* **Offline rendering:** the HTML embeds all figures and scripts. Only the
  theme's web font is loaded from Google Fonts; offline it falls back to a
  system font.
