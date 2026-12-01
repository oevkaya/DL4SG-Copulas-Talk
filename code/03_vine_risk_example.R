## =====================================================================
## 03_vine_risk_example.R  --  Mini application (optional / take-home)
## Copulas & Vine Copulas in R: a practical introduction
## ---------------------------------------------------------------------
## Portfolio Value-at-Risk (VaR) and Expected Shortfall (ES) of an
## equally weighted portfolio (Intel, Microsoft, GE):
##   vine copula + empirical margins  vs  multivariate normal  vs  historical
##
## NOTE: this is a *static* toy version. In practice (e.g. the ISE100
## study), each margin is first filtered with an ARMA-GARCH model
## (package rugarch) and the vine is fitted to the standardised residuals
## inside a rolling window -- see the "Next steps" block at the end.
## =====================================================================

library(copula)        # rdj data
library(rvinecopulib)

set.seed(2026)

data(rdj)
x <- as.matrix(rdj[, c("INTC", "MSFT", "GE")])   # daily log-returns
w <- rep(1 / 3, 3)                               # equal weights portfolio setting
alpha <- c(0.95, 0.99)
n_sim <- 1e5

## Helper: VaR and ES of a LOSS sample (loss = - portfolio return)
risk <- function(loss, a) {
  v <- quantile(loss, a, names = FALSE)
  c(VaR = v, ES = mean(loss[loss >= v]))
}

## 1. Vine copula model -------------------------------------------------
u   <- pseudo_obs(x)
fit <- vinecop(u, family_set = "parametric")
summary(fit)

# Simulating based on fitted vine model
u_sim <- rvinecop(n_sim, fit)

## Back-transform to returns with the empirical quantile function
x_vine <- sapply(1:3, function(j) quantile(x[, j], u_sim[, j], type = 8))
loss_vine <- -(x_vine %*% w)

## 2. Multivariate normal benchmark --------------------------------------
mu <- colMeans(x); S <- cov(x)
x_norm <- MASS::mvrnorm(n_sim, mu, S)
loss_norm <- -(x_norm %*% w)

## 3. Historical simulation ----------------------------------------------
loss_hist <- -(x %*% w)

## Results (in % daily loss) ----------------------------------------------
tab <- sapply(alpha, function(a) {
  rbind(Historical = risk(loss_hist, a),
        `Vine copula` = risk(loss_vine, a),
        `Multivariate normal` = risk(loss_norm, a))
}, simplify = FALSE)
names(tab) <- paste0(alpha * 100, "%")
lapply(tab, function(t) round(100 * t, 2))

## Loss distribution plot
hist(100 * loss_hist, breaks = 80, freq = FALSE, col = "grey85",
     border = "white", xlim = c(-6, 8),
     main = "Portfolio daily loss (%)", xlab = "loss (%)")
lines(density(100 * loss_vine), col = "#D95F02", lwd = 2)
lines(density(100 * loss_norm), col = "#1B9E77", lwd = 2, lty = 2)
abline(v = 100 * c(risk(loss_vine, .99)["VaR"], risk(loss_norm, .99)["VaR"]),
       col = c("#D95F02", "#1B9E77"), lty = c(1, 2))
legend("topright", c("Historical", "Vine copula", "Multivariate normal"),
       fill = c("grey85", NA, NA), border = c("grey60", NA, NA),
       col = c(NA, "#D95F02", "#1B9E77"), lty = c(NA, 1, 2), lwd = 2,
       bty = "n")

## ---------------------------------------------------------------------
## What we did differently (as in Evkaya et al., 2024, Computational Economics):
##   1. rugarch::ugarchfit() an ARMA(1,1)-GARCH(1,1) with skewed-t errors
##      to each series; take standardised residuals -> PIT -> u.
##   2. Fit the vine to u in a rolling window (e.g. 250 or 100 days).
##   3. Simulate, invert the residual distribution, add one-day-ahead
##      GARCH mean/volatility forecasts -> portfolio return scenarios.
##   4. VaR/ES forecasts + backtests (e.g. rugarch::VaRTest, ESTest).
## ---------------------------------------------------------------------
