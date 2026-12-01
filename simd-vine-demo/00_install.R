## =====================================================================
## 00_install.R -- run once before rendering simd_vine_demo.qmd
## =====================================================================
pkgs <- c(
  "copula",        # classic copula families, fitCopula(), gofCopula()
  "rvinecopulib",  # bicop(), vinecop(), plotting, simulation
  "ggplot2",       # needed by rvinecopulib tree plots
  "ggraph",        # needed by rvinecopulib tree plots
  "knitr",         # tables + rendering
  "rmarkdown"      # rendering engine used by Quarto
)
missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing) > 0) install.packages(missing)
print(sapply(pkgs, requireNamespace, quietly = TRUE))

## Quarto itself (>= 1.4) is a separate download: https://quarto.org
