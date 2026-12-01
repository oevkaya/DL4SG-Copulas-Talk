# From Dependence to Vines: Copulas & Vine Copulas in R

2-hour online training: LaTeX/Beamer slides, R demo scripts and figures.

## Folder structure

```
copulas_training/
├── main.tex                  Beamer slides (metropolis theme, 16:9)
├── main.pdf                  Compiled draft
├── references.bib            BibTeX references (natbib, apalike)
├── Makefile                  `make` builds the slides, `make figures` the plots
├── course_info.md            Title, bio, audience, outcomes, agenda, prerequisites
├── code/
│   ├── 00_setup.R            Participants run this BEFORE the session
│   ├── 01_bivariate_copulas.R    Live demo 1 (30-50 min)
│   ├── 02_vine_copulas.R         Live demo 2 (75-95 min)
│   ├── 03_vine_risk_example.R    Mini VaR/ES application (demo 2d / take-home)
│   └── make_figures.R        Regenerates figures/generated/*.pdf
└── figures/
    ├── generated/            All produced by code/make_figures.R
    └── from_previous_talks/  Figures reused from the ISE100 (Risk 2026) and
                              drought (CfS 2026) talks
```

## Compile the slides

```bash
latexmk -pdf main.tex
# or
pdflatex main && bibtex main && pdflatex main && pdflatex main
```

Required LaTeX packages (all in TeX Live / MiKTeX): `beamer`, `beamertheme-metropolis`,
`appendixnumberbeamer`, `tikz`, `listings`, `booktabs`, `natbib`, `amsmath`, `bm`.

*Tip:* metropolis looks best with the Fira Sans font. If it's installed, compile with
`xelatex` (or `latexmk -xelatex`) and remove the two `inputenc`/`fontenc` lines.
With pdflatex the slides fall back to Computer Modern Sans, which is fine.

## Regenerate the figures

```bash
Rscript code/make_figures.R      # run from this folder
```

Tested with R 4.x, copula 1.1-7, VineCopula 2.6.1, rvinecopulib 0.7.x/1.0.
All data sets ship with the packages (`copula::rdj`, `VineCopula::daxreturns`),
so no downloads are needed.

## Numbers quoted on the slides

They come from running the scripts with `set.seed(2026)`:

- Demo 1: the t copula wins on AIC for Intel–Microsoft (rho = 0.59, df = 7.55);
  the Clayton GOF p-value is about 0.01.
- Demo 2: R-vine AIC = -4138.4, C-vine = -4166.7, D-vine = -4105.0,
  truncated at 2 = -4009.5.
- Risk example: 99% VaR / ES of 5.10 / 6.47 (historical), 5.22 / 7.22 (vine)
  and 4.45 / 5.09 (normal).

Monte Carlo numbers (VaR/ES, GOF p-values) can shift slightly across package versions.
