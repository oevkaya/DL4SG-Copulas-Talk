# From Dependence to Vines: Copulas & Vine Copulas in R

2-hour online training: LaTeX/Beamer slides, R demo scripts and figures.

## Training Details 

**Title:** Is it multivariate normal or not, that is the question: A Practical Introduction to Vine Copulas in R

**Instructor:** Dr Ozan Evkaya, University of Edinburgh

**Date and time:** Thursday 3 December 2026, 12:00 to 14:00 (UK time)

**Duration:** 1h 50min, with a short break

**Mode:** [Room (TBD)] + Teams (link below). Ozan will join online.

**Who this is for:** Postgraduate students, early-career researchers and analysts in statistics, finance, actuarial science, environmental science or data science. It suits anyone who models more than one variable and wants to go beyond correlation and the multivariate normal. No prior knowledge of copulas is needed.

Learning outcomes: Participants will learn:
- the basics of copulas and vine copulas
- their application areas in different fields
- how to fit copula models in R

**Agenda:** Background and application areas, a short break, then an R demo fitting copula models to a real dataset (possibly the Scottish Index of Multiple Deprivation).
Prerequisites:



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

