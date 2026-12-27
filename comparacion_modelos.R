# Compara dos modelos para predecir el peso de un pez:
#   simple:   Weight ~ Height
#   multiple: Weight ~ Length1 + Height + Width
# Uso: Rscript comparacion_modelos.R   (con Fish.xlsx en la misma carpeta)

library(readxl)
library(lmtest)

peces <- data.frame(read_excel("Fish.xlsx", sheet = 1))

# Un pez (Roach) tiene peso 0, que es un error de captura
peces <- peces[peces$Weight > 0, ]
cat("Peces analizados:", nrow(peces), "\n\n")

formulas <- list(
  simple   = Weight ~ Height,
  multiple = Weight ~ Length1 + Height + Width
)

metricas <- function(real, pred) {
  c(R2   = 1 - sum((real - pred)^2) / sum((real - mean(real))^2),
    RMSE = sqrt(mean((real - pred)^2)),
    MAE  = mean(abs(real - pred)))
}

# Una sola particion, con la misma semilla que los otros scripts
evaluar <- function(formula, proporcion) {
  set.seed(123)
  i <- sample(nrow(peces), floor(proporcion * nrow(peces)))
  modelo <- lm(formula, data = peces[i, ])
  metricas(peces$Weight[-i], predict(modelo, peces[-i, ]))
}

for (p in c(0.70, 0.80)) {
  cat(sprintf("Datos de prueba, particion %.0f/%.0f\n", 100 * p, 100 * (1 - p)))
  print(round(t(sapply(formulas, evaluar, proporcion = p)), 2))
  cat("\n")
}

# Validacion cruzada de 10 grupos: no depende de una sola particion
set.seed(123)
grupo <- sample(rep(1:10, length.out = nrow(peces)))
validar <- function(formula) {
  pred <- numeric(nrow(peces))
  for (k in 1:10) {
    modelo <- lm(formula, data = peces[grupo != k, ])
    pred[grupo == k] <- predict(modelo, peces[grupo == k, ])
  }
  metricas(peces$Weight, pred)
}
cat("Validacion cruzada (10 grupos)\n")
print(round(t(sapply(formulas, validar)), 2))

# Supuestos del modelo multiple
modelo <- lm(formulas$multiple, data = peces)
cat("\nSupuestos del modelo multiple (valores p)\n")
cat("Normalidad (Shapiro-Wilk):       ", format.pval(shapiro.test(resid(modelo))$p.value, 3), "\n")
cat("Varianza constante (Breusch-Pagan):", format.pval(bptest(modelo)$p.value, 3), "\n")
cat("Predicciones de peso negativas:  ", sum(fitted(modelo) < 0), "\n")

png("real_vs_predicho.png", width = 1200, height = 900, res = 150)
plot(peces$Weight, fitted(modelo), pch = 19, col = "steelblue",
     xlab = "Peso real (g)", ylab = "Peso predicho (g)",
     main = "Modelo multiple: peso real y predicho")
abline(0, 1, col = "red", lwd = 2)
invisible(dev.off())
