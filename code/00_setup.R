## =====================================================================
## 00_setup.R  --  Run this BEFORE the session
## Copulas & Vine Copulas in R: a practical introduction
## ---------------------------------------------------------------------
## Installs the packages used in the live demos and checks they load.
## Takes 1-3 minutes on a typical laptop.
## =====================================================================

pkgs <- c(
  "copula",        # classic copula families, fitting, GOF tests
  "VineCopula",    # vine copulas (older, very widely used API)
  "rvinecopulib",  # modern, fast vine copulas (C++ backend)
  "ggplot2"        # plotting (used by rvinecopulib tree plots)
)

missing <- setdiff(pkgs, rownames(installed.packages()))
if (length(missing) > 0) install.packages(missing)

## Quick check: every package should print TRUE
ok <- sapply(pkgs, requireNamespace, quietly = TRUE)
print(ok)

if (all(ok)) {
  library(rvinecopulib)
  set.seed(1)
  u <- rbicop(200, family = "clayton", rotation = 0, parameters = 2)
  cat("\nAll good! Simulated", nrow(u), "points from a Clayton copula.\n")
  cat("R version:", R.version.string, "\n")
  cat("rvinecopulib version:", as.character(packageVersion("rvinecopulib")), "\n")
} else {
  cat("\nSome packages failed to install:", names(ok)[!ok], "\n",
      "Please contact the organiser before the session.\n")
}
