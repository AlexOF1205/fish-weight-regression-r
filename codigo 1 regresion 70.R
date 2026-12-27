##############Regresion simple - Split 70/30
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
View(cor(df))
round(cor(df), dig = 2)
x11()
pairs(df)

##---------- Division 70/30
set.seed(123)  # Para reproducibilidad
n <- nrow(df)
indices <- sample(1:n, size = floor(0.70 * n), replace = FALSE)

train <- df[indices, ]   # 70% entrenamiento
test  <- df[-indices, ]  # 30% prueba

cat("Observaciones en entrenamiento:", nrow(train), "\n")
cat("Observaciones en prueba:       ", nrow(test), "\n")

##---------- Grafica exploracion (train)
x11()
plot(train[, 3], train[, 1],
     xlab = 'Altura (cm)',
     ylab = 'Peso (g)')

##---------- Modelo de regresion (entrenado con 70%)
regresion <- lm(Weight ~ Height, data = train)
summary(regresion)
anova(regresion)
confint(regresion)


##---------- comparacion de modelos 
predicciones <- predict(regresion, newdata = test)

rmse1 <- sqrt(mean((test$Weight - predicciones)^2))
mae1 <- mean(abs(test$Weight - predicciones))
r2_1 <- cor(test$Weight, predicciones)^2

cat("Modelo 2 (70/30)\n")
cat("R2:", r2_1, "\n")
cat("RMSE:", rmse1, "\n")
cat("MAE:", mae1, "\n\n")

##---------- Grafica con recta ajustada (train)
x11()
plot(train[, 3], train[, 1], xlab = 'Altura (cm)', ylab = 'Peso (g)')
abline(regresion, col = "red")

x11()
par(mfrow = c(2, 2))
plot(regresion)

##---------- Supuestos sobre los errores (train)
er <- resid(regresion)

# Normalidad
# Ho: Los errores se distribuyen de manera normal
# Ha: Los errores no se distribuyen de manera normal
alfa <- 0.05
shapiro.test(er)

# Homocedasticidad
# Ho: Los errores tienen varianza constante
# Ha: Los errores no tienen varianza constante
bptest(regresion)

# Independencia
# Ho: Los errores son independientes
# Ha: Los errores no son independientes
dwtest(regresion, alternative = "two.sided")

##---------- Predicciones sobre el 30% (test)
predicciones <- predict(regresion, newdata = test)