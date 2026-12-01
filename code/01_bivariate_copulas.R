## =====================================================================
## 01_bivariate_copulas.R  --  Live demo 1 (approx. 20 minutes)
## Copulas & Vine Copulas in R: a practical introduction
## ---------------------------------------------------------------------
## 1. Same Kendall's tau, different copulas  -> different tails
## 2. From data to pseudo-observations (the "copula scale")
## 3. Fitting and selecting a bivariate copula
## 4. Checking the fit: simulation and a goodness-of-fit test
## =====================================================================

library(copula)        # families, iTau(), lambda(), gofCopula()
library(rvinecopulib)  # bicop(): automatic family selection

set.seed(2026)

## ---------------------------------------------------------------------
## 1. Same dependence strength, different shapes
## ---------------------------------------------------------------------
tau <- 0.5   # Kendall's tau we want for every family

## iTau() converts Kendall's tau into each family's own parameter
cops <- list(
  Gaussian = normalCopula(iTau(normalCopula(), tau)),
  `t (df=4)` = tCopula(iTau(tCopula(df = 4), tau), df = 4),
  Clayton  = claytonCopula(iTau(claytonCopula(), tau)),
  Gumbel   = gumbelCopula(iTau(gumbelCopula(), tau)),
  Frank    = frankCopula(iTau(frankCopula(), tau))
)

## Tail-dependence coefficients (lower, upper)
round(t(sapply(cops, lambda)), 3)

## Simulate 1000 points from each copula and plot with N(0,1) margins
op <- par(mfrow = c(2, 3), mar = c(4, 4, 2, 1))
for (nm in names(cops)) {
  U <- rCopula(1000, cops[[nm]])     # uniforms on [0,1]^2
  Z <- qnorm(U)                      # same normal margins for all
  plot(Z, pch = 16, cex = 0.4, col = "#2C7FB880",
       xlab = "z1", ylab = "z2", main = nm, xlim = c(-3.5, 3.5),
       ylim = c(-3.5, 3.5))
}
par(op)
## -> Same tau, but look at the corners: Clayton = lower tail,
##    Gumbel = upper tail, t = both tails, Gaussian/Frank = none.

## ---------------------------------------------------------------------
## 2. Real data: daily log-returns of Intel and Microsoft
## ---------------------------------------------------------------------
data(rdj)                     # ships with the copula package
x <- as.matrix(rdj[, c("INTC", "MSFT")])
head(x)

cor(x, method = "pearson")    # linear correlation
cor(x, method = "kendall")    # rank correlation (margin-free)

## Pseudo-observations: ranks / (n + 1)  ->  approx. Uniform(0,1)
u <- pseudo_obs(x)
op <- par(mfrow = c(1, 3), mar = c(4, 4, 2, 1))
plot(x, pch = 16, cex = 0.4, main = "Original returns")
plot(u, pch = 16, cex = 0.4, main = "Pseudo-observations (copula scale)")
plot(qnorm(u), pch = 16, cex = 0.4, main = "Normal scores")
par(op)

## ---------------------------------------------------------------------
## 3. Fit and select a copula
## ---------------------------------------------------------------------
## (a) One family by maximum pseudo-likelihood (copula package)
fit_clayton <- fitCopula(claytonCopula(), u, method = "mpl")
summary(fit_clayton)

## (b) Let rvinecopulib choose among many families (incl. rotations) by AIC
fit <- bicop(u,
             family_set = c("gaussian", "t", "clayton", "gumbel",
                            "frank", "joe"),
             selcrit = "aic")
summary(fit)     # family, rotation, parameters, tau, logLik, AIC, BIC
fit

## Compare a few candidates side by side
cands <- c("gaussian", "t", "clayton", "gumbel", "frank")
cmp <- t(sapply(cands, function(f) {
  m <- bicop(u, family_set = f)
  c(AIC = AIC(m), BIC = BIC(m), tau = par_to_ktau(m))
}))
round(cmp[order(cmp[, "AIC"]), ], 3)

## ---------------------------------------------------------------------
## 4. Does the fitted copula reproduce the data?
## ---------------------------------------------------------------------
u_sim <- rbicop(nrow(u), fit)
op <- par(mfrow = c(1, 2), mar = c(4, 4, 2, 1))
plot(qnorm(u), pch = 16, cex = 0.4, main = "Observed (normal scores)")
plot(qnorm(u_sim), pch = 16, cex = 0.4, main = paste("Simulated:", fit$family))
par(op)

## Contour plot of the fitted copula density with N(0,1) margins
contour(fit)

## Formal goodness-of-fit test (parametric bootstrap; N small for speed)
## Increase N (e.g. 500) for a real analysis. Here we test the t copula
## with df fixed at the (rounded) estimate from bicop().
df_hat <- round(fit$parameters[2])
gof_t <- gofCopula(tCopula(dim = 2, df = df_hat, df.fixed = TRUE), u, N = 50)
gof_t # small p-value -> t copula seems rejected

gof_clayton <- gofCopula(claytonCopula(), u, N = 50)
gof_clayton   # small p-value -> Clayton is rejected

## Note that: AIC picks the *best among the candidates*; a GOF test asks
## whether that best model is *adequate*. With large n and ties (many
## zero returns), even the AIC winner can show a small p-value.
