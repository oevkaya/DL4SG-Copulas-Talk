## =====================================================================
## 02_vine_copulas.R  --  Live demo 2 (approx. 20 minutes)
## Copulas & Vine Copulas in R: a practical introduction
## ---------------------------------------------------------------------
## 1. Data on the copula scale: six DAX stocks
## 2. Fit an R-vine (automatic structure + family selection)
## 3. Visualise the trees and pair-copulas
## 4. C-vine vs D-vine vs R-vine, and truncation
## 5. Simulate from the fitted vine
## 6. (Methodological extra) nonparametric pair-copulas
## =====================================================================

library(rvinecopulib)
library(VineCopula)    # only for the daxreturns data set
library(ggplot2)

set.seed(2026)

## ---------------------------------------------------------------------
## 1. Data: GARCH-filtered DAX returns, already transformed to [0,1]
## ---------------------------------------------------------------------
data(daxreturns)
stocks <- c("ALV.DE", "MUV2.DE", "DBK.DE", "BAS.DE", "BMW.DE", "DAI.DE")
u <- as.matrix(daxreturns[, stocks])
colnames(u) <- c("Allianz", "MunichRe", "DeutscheBank", "BASF", "BMW", "Daimler")
dim(u)

round(cor(u, method = "kendall"), 2)   # pairwise Kendall's tau
pairs_copula_data(u)                  # scatter + normal-score contours

## ---------------------------------------------------------------------
## 2. Fit an R-vine: structure (Dissmann et al. 2013) + families by AIC
## ---------------------------------------------------------------------
fit_r <- vinecop(u, family_set = "parametric", selcrit = "aic")
fit_r                      # one-line overview
summary(fit_r)             # every edge: tree, conditioning set, family, tau

## ---------------------------------------------------------------------
## 3. Visualise
## ---------------------------------------------------------------------
plot(fit_r, tree = 1, var_names = "use", edge_labels = "family_tau")
plot(fit_r, tree = 1:2, var_names = "use", edge_labels = "family")
contour(fit_r)             # pair-copula contours, tree by tree

## ---------------------------------------------------------------------
## 4. Compare vine classes
## ---------------------------------------------------------------------
## C-vine: put the most "central" variable (largest sum |tau|) at the root
## D-vine: a path; here we simply order by the same centrality
tau_mat <- cor(u, method = "kendall")
ord <- order(colSums(abs(tau_mat)), decreasing = TRUE)

# Fitting the Cvine based on created order of variables, 1 is the central note
fit_c <- vinecop(u, structure = cvine_structure(rev(ord)),
                 family_set = "parametric")

# Fitting the Dvine based on created order of variables,
fit_d <- vinecop(u, structure = dvine_structure(ord),
                 family_set = "parametric")
# Fitting regular one with truncation 
fit_t2 <- vinecop(u, family_set = "parametric", trunc_lvl = 2)  # truncated Rvine

res <- data.frame(
  model  = c("R-vine", "C-vine", "D-vine", "R-vine (trunc. at 2)"),
  logLik = sapply(list(fit_r, fit_c, fit_d, fit_t2), logLik),
  npars  = sapply(list(fit_r, fit_c, fit_d, fit_t2), function(m) m$npars),
  AIC    = sapply(list(fit_r, fit_c, fit_d, fit_t2), AIC),
  BIC    = sapply(list(fit_r, fit_c, fit_d, fit_t2), BIC)
)
res[, -1] <- round(res[, -1], 1)
res

## ---------------------------------------------------------------------
## 5. Simulate and check that dependence is reproduced
## ---------------------------------------------------------------------
u_sim <- rvinecop(2000, fit_r)
tau_sim <- cor(u_sim, method = "kendall")
round(tau_mat - tau_sim, 2)          # should be close to 0

## ---------------------------------------------------------------------
## 6. Extra: nonparametric (transformation local-likelihood) pair-copulas
## ---------------------------------------------------------------------
fit_np <- vinecop(u, family_set = "tll")
summary(fit_np)
# Comparing the vine with nonparametric setting - Not a fair comparison for sure
c(parametric = AIC(fit_r), nonparametric = AIC(fit_np))
