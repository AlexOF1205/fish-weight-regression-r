############## Regresion simple - Split 80/20
library(psych)
library(ggplot2)
library(GGally)
library(faraway)
library(tseries)
library(readxl)
library(lmtest)

##---------- Carga de base de datos
xlsx <- read_excel(file.choose(), sheet = 1)
base <- data.frame(xlsx)
names(base)

df <- base[, c(2, 3, 6, 7)]
View(df)
summary(df)

##---------- Correlacion
cor(df)
round(cor(df), dig = 2)

x11()
pairs(df)

##---------- Division 80/20
set.seed(123)  # Para reproducibilidad
n <- nrow(df)
indices <- sample(1:n, size = floor(0.80 * n), replace = FALSE)

train <- df[indices, ]   # 80% entrenamiento
test  <- df[-indices, ]  # 20% prueba

cat("Observaciones en entrenamiento:", nrow(train), "\n")
cat("Observaciones en prueba:       ", nrow(test), "\n")

##---------- Grafica exploracion (train)
x11()
plot(train[, 3], train[, 1],
     xlab = 'Altura (cm)',
     ylab = 'Peso (g)')

##---------- Modelo de regresion (entrenado con 80%)
regresion <- lm(Weight ~ Height, data = train)
summary(regresion)
anova(regresion)
confint(regresion)

##---------- comparacion de modelos 
predicciones <- predict(regresion, newdata = test)

rmse1 <- sqrt(mean((test$Weight - predicciones)^2))
mae1 <- mean(abs(test$Weight - predicciones))
r2_1 <- cor(test$Weight, predicciones)^2

cat("Modelo 3 (80/20)\n")
cat("R2:", r2_1, "\n")
cat("RMSE:", rmse1, "\n")
cat("MAE:", mae1, "\n\n")

##---------- Grafica con recta ajustada (train)
x11()
plot(train[, 3], train[, 1],
     xlab = 'Altura (cm)',
     ylab = 'Peso (g)')
abline(regresion, col = "red")

##---------- Diagnosticos del modelo
x11()
par(mfrow = c(2, 2))
plot(regresion)

##---------- Supuestos sobre los errores (train)
er <- resid(regresion)

# Normalidad
shapiro.test(er)

# Homocedasticidad
bptest(regresion)

# Independencia
dwtest(regresion, alternative = "two.sided")
