## =====================================================================
## make_figures.R  --  Regenerates every figure in figures/generated/
## Run from the project root:  Rscript code/make_figures.R
## =====================================================================

suppressPackageStartupMessages({
  library(copula); library(rvinecopulib); library(VineCopula); library(ggplot2)
})
set.seed(2026)
out <- "figures/generated"
dir.create(out, showWarnings = FALSE, recursive = TRUE)

pal  <- c(blue = "#2C6E9B", orange = "#D9822B", green = "#3A8F6E",
          grey = "grey40")
pt   <- adjustcolor(pal["blue"], alpha.f = 0.45)
par_base <- function(...) par(mar = c(3.2, 3.2, 2, 0.8), mgp = c(2, 0.6, 0),
                              cex.main = 1.1, las = 1, ...)

## ---- 1. Same tau, six families (scatter, N(0,1) margins) -------------
tau <- 0.5
fams <- list(
  list("Gaussian",  "gaussian", 0),
  list("Student-t (df = 4)", "t", 0),
  list("Clayton",   "clayton", 0),
  list("Gumbel",    "gumbel", 0),
  list("Frank",     "frank", 0),
  list("Joe",       "joe", 0)
)
mk <- function(f) {
  if (f[[2]] == "t") {
    bicop_dist("t", 0, c(sin(pi * tau / 2), 4))  # rho = sin(pi*tau/2)
  } else bicop_dist(f[[2]], f[[3]], ktau_to_par(f[[2]], tau))
}

pdf(file.path(out, "fig_same_tau_scatter.pdf"), width = 9, height = 5.2)
par(mfrow = c(2, 3)); par_base()
for (f in fams) {
  z <- qnorm(rbicop(1500, mk(f)))
  plot(z, pch = 16, cex = 0.35, col = pt, xlim = c(-3.6, 3.6),
       ylim = c(-3.6, 3.6), xlab = expression(z[1]), ylab = expression(z[2]),
       main = f[[1]])
}
dev.off()

## ---- 2. Same tau, six families (contours, N(0,1) margins) ------------
g <- seq(-3, 3, length.out = 121)
pdf(file.path(out, "fig_same_tau_contours.pdf"), width = 9, height = 5.2)
par(mfrow = c(2, 3)); par_base()
for (f in fams) {
  cd <- mk(f)
  zz <- outer(g, g, function(a, b)
    dbicop(cbind(pnorm(a), pnorm(b)), cd) * dnorm(a) * dnorm(b))
  contour(g, g, zz, levels = c(0.01, 0.025, 0.05, 0.1, 0.15, 0.2),
          drawlabels = FALSE, col = pal["blue"], lwd = 1.4,
          xlab = expression(z[1]), ylab = expression(z[2]), main = f[[1]])
}
dev.off()

## ---- 3. From returns to the copula scale (Intel vs Microsoft) ---------
data(rdj)
x <- as.matrix(rdj[, c("INTC", "MSFT")])
u <- pseudo_obs(x)
pdf(file.path(out, "fig_pseudo_obs.pdf"), width = 9, height = 3.3)
par(mfrow = c(1, 3)); par_base()
plot(x, pch = 16, cex = 0.35, col = pt, main = "Daily log-returns",
     xlab = "Intel", ylab = "Microsoft")
plot(u, pch = 16, cex = 0.35, col = pt, main = "Pseudo-observations",
     xlab = expression(hat(u)[1]), ylab = expression(hat(u)[2]))
plot(qnorm(u), pch = 16, cex = 0.35, col = pt, main = "Normal scores",
     xlab = expression(Phi^{-1}*(hat(u)[1])), ylab = expression(Phi^{-1}*(hat(u)[2])))
dev.off()

## ---- 4. Observed vs simulated from the selected copula ---------------
fit <- bicop(u, family_set = c("gaussian", "t", "clayton", "gumbel",
                               "frank", "joe"), selcrit = "aic")
pdf(file.path(out, "fig_obs_vs_sim.pdf"), width = 7.5, height = 3.6)
par(mfrow = c(1, 2)); par_base()
plot(qnorm(u), pch = 16, cex = 0.35, col = pt, main = "Observed (normal scores)",
     xlab = expression(z[1]), ylab = expression(z[2]), xlim = c(-3.5, 3.5),
     ylim = c(-3.5, 3.5))
plot(qnorm(rbicop(nrow(u), fit)), pch = 16, cex = 0.35,
     col = adjustcolor(pal["orange"], 0.5),
     main = sprintf("Simulated: t copula (df = %.1f)", fit$parameters[2]),
     xlab = expression(z[1]), ylab = expression(z[2]), xlim = c(-3.5, 3.5),
     ylim = c(-3.5, 3.5))
dev.off()

## ---- 5. Vine fit on six DAX stocks: tree 1 and pairs plot ------------
data(daxreturns)
stocks <- c("ALV.DE", "MUV2.DE", "DBK.DE", "BAS.DE", "BMW.DE", "DAI.DE")
ud <- as.matrix(daxreturns[, stocks])
colnames(ud) <- c("Allianz", "MunichRe", "DeutscheBank", "BASF", "BMW", "Daimler")
fit_r <- vinecop(ud, family_set = "parametric", selcrit = "aic")

p1 <- plot(fit_r, tree = 1, var_names = "use", edge_labels = "family_tau")
ggsave(file.path(out, "fig_dax_vine_tree1.pdf"), p1, width = 6.5, height = 4.2)
p2 <- plot(fit_r, tree = 2, var_names = "use", edge_labels = "family_tau")
ggsave(file.path(out, "fig_dax_vine_tree2.pdf"), p2, width = 6.5, height = 4.2)

pdf(file.path(out, "fig_dax_contours.pdf"), width = 7, height = 7)
contour(fit_r, margins = "norm", cex.nums = 0.8)
dev.off()

## ---- 6. Portfolio loss distribution: vine vs normal ------------------
xr <- as.matrix(rdj[, c("INTC", "MSFT", "GE")]); w <- rep(1/3, 3)
fv <- vinecop(pseudo_obs(xr), family_set = "parametric")
us <- rvinecop(1e5, fv)
xs <- sapply(1:3, function(j) quantile(xr[, j], us[, j], type = 8))
lv <- -100 * (xs %*% w)
ln <- -100 * (MASS::mvrnorm(1e5, colMeans(xr), cov(xr)) %*% w)
lh <- -100 * (xr %*% w)
q99 <- c(quantile(lv, .99), quantile(ln, .99))
pdf(file.path(out, "fig_portfolio_loss.pdf"), width = 7.5, height = 3.8)
par_base()
hist(lh, breaks = 90, freq = FALSE, col = "grey85", border = "white",
     xlim = c(-6, 8), main = "Equally weighted portfolio: daily loss (%)",
     xlab = "loss (%)", ylab = "density")
lines(density(lv, adjust = 1.2), col = pal["orange"], lwd = 2.2)
lines(density(ln), col = pal["green"], lwd = 2.2, lty = 2)
abline(v = q99, col = c(pal["orange"], pal["green"]), lty = c(1, 2), lwd = 1.5)
text(q99, c(0.20, 0.16), sprintf("VaR99 = %.2f", q99), pos = 4,
     col = c(pal["orange"], pal["green"]), cex = 0.85)
legend("topleft", c("Historical", "Vine copula + empirical margins",
                    "Multivariate normal"),
       fill = c("grey85", NA, NA), border = c("grey60", NA, NA),
       col = c(NA, pal["orange"], pal["green"]), lty = c(NA, 1, 2),
       lwd = 2, bty = "n", cex = 0.85)
dev.off()

cat("Figures written to", normalizePath(out), "\n")
