## =====================================================================
## helpers.R -- small plotting / tabulation helpers for the SIMD demo
## (kept separate so the main document only shows copula functions)
## =====================================================================

## Colour-coded Kendall's tau heatmap (base graphics)
plot_tau_heatmap <- function(tau, main = "Kendall's tau", digits = 2,
                             zlim = c(-1, 1), cex = 0.8) {
  d <- ncol(tau)
  pal <- colorRampPalette(c("#2C6E9B", "white", "#D9822B"))(101)
  op <- par(mar = c(7.5, 7.5, 2, 1), las = 2)
  on.exit(par(op))
  image(1:d, 1:d, t(tau[d:1, ]), zlim = zlim, col = pal,
        axes = FALSE, xlab = "", ylab = "", main = main)
  axis(1, at = 1:d, labels = colnames(tau), cex.axis = cex)
  axis(2, at = 1:d, labels = rev(rownames(tau)), cex.axis = cex)
  txt <- formatC(t(tau[d:1, ]), format = "f", digits = digits)
  text(rep(1:d, d), rep(1:d, each = d), txt, cex = cex * 0.9)
  box()
}

## Summary row for a copula::fitCopula() object
fitcopula_row <- function(fit, name) {
  ll <- as.numeric(logLik(fit))
  k  <- length(coef(fit))
  data.frame(model = name,
             parameter = paste(signif(coef(fit), 3), collapse = ", "),
             logLik = ll, npar = k,
             AIC = -2 * ll + 2 * k,
             tau = copula::tau(fit@copula),
             row.names = NULL)
}

## Summary row for an rvinecopulib::vinecop() object
vine_row <- function(fit, name) {
  data.frame(model = name,
             logLik = as.numeric(logLik(fit)),
             npars  = fit$npars,
             AIC    = AIC(fit),
             BIC    = BIC(fit),
             row.names = NULL)
}
