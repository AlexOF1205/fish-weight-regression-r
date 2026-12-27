
library(psych)
library(ggplot2)
library(GGally)
library(faraway)
library(tseries)
library(readxl)

##---------- carga de mi base datos

xlsx<-read_excel(file.choose(),sheet=1)#carga una base de datos
base=data.frame(xlsx)#guarda la base de datos en una dataframe
names(base)#obtiene los nombres de la base
df=base[,c(2,3,6,7)]

View(df)

summary(df)


##---------- correlacion


cor(df)
View(cor(df))
round(cor(df),dig=2)
x11()
pairs(df)

##---------- grafica si es una regresion simple
x11()
plot(df[,3], df[,1], #x = altura, y = peso
     xlab='Altura (cm)',
     ylab='Peso (g)')

##---------- el modelo de regresion

regresion <- lm(Weight ~ Height, data = df)
summary(regresion)
anova(regresion)
confint(regresion)###intervalos de confianza para los B0


##---------- comparacion de modelos
rmse <- function(real, pred) {
  sqrt(mean((real - pred)^2))
}

mae <- function(real, pred) {
  mean(abs(real - pred))
}

r2 <- function(real, pred) {
  cor(real, pred)^2
}


pred1 <- predict(regresion)

rmse1 <- rmse(df$Weight, pred1)
mae1 <- mae(df$Weight, pred1)
r2_1 <- summary(regresion)$r.squared

cat("Modelo 1\n")
cat("R2:", r2_1, "\n")
cat("RMSE:", rmse1, "\n")
cat("MAE:", mae1, "\n\n")

##---------- grafica si es una regresion simple
x11()
plot(df[,3], df[,1], xlab='Altura (cm)', ylab='Peso (g)')
abline(regresion,col="red")

x11()
par(mfrow = c(2, 2))
plot(regresion)

#Supuestos de los errores
#1 Los errores deben ser aleatorios con media 0 y varianza constante
#2 Normalidad en los errores
#3 Homogeneidad de Varianzas
#4 La distancia de cook
er=resid(regresion)

####Nomalidad###
#Ho: Los errores se distribuyen de manera normal
#Ha: Los errores no se distribuyen de manera normal
alfa=.05
shapiro.test(er)
#p-value = 0.000659 < alfa=.05
#Si Valor P<=  alfa rechazar Ho al nivel alfa
#Si Valor P >  alfa No rechazar Ho al nivel alfa
#los errores no se distribuyen de manera normal al 95% 
#de confiabilidad

library(lmtest)
####Homocedasticidad###
#Ho: Los errores tienen varianza constante
#Ha: Los errores no tienen varianza constante
alfa=.05
bptest(regresion)
#p-value = 0.08252 > alfa=.05
#Si Valor P<=  alfa rechazar Ho al nivel alfa
#Si Valor P >  alfa No rechazar Ho al nivel alfa
#los errores tienen una varianza constante al 95% de confiabilidad

####independencia###
#Ho: Los errores son independientes
#Ha: Los errores no son independientes
alfa=.05
dwtest(regresion,alternative = "two.sided")
#p-value = 0.05371 > alfa=.05
#Si Valor P<=  alfa rechazar Ho al nivel alfa
#Si Valor P >  alfa No rechazar Ho al nivel alfa
#los errores son independientes al 95% de confiabilidad
