# Predicción del peso de peces con regresión lineal en R

¿Cuánto mejora la predicción del peso de un pez si se usan su longitud y ancho, además de su altura? Este proyecto compara ambos modelos con un conjunto de 159 peces de 7 especies.

## Resultados

Validación cruzada de 10 grupos, con 158 peces:

| Modelo | Variables | R² | RMSE (g) | MAE (g) |
|---|---|---|---|---|
| Simple | Altura | 0.52 | 248.0 | 166.6 |
| Múltiple | Longitud, altura y ancho | **0.87** | **129.4** | **98.5** |

El modelo múltiple reduce el error (RMSE) cerca de 48 %. La ventaja se mantiene con particiones 70/30 y 80/20.

![Peso real y predicho](real_vs_predicho.png)

## Limitaciones

- El modelo múltiple predice pesos negativos para 19 peces, todos de 55 g o menos: la relación entre tamaño y peso no es lineal.
- Los errores no cumplen normalidad (Shapiro-Wilk) ni varianza constante (Breusch-Pagan).
- Se excluyó un pez con peso 0, por ser un error de captura.

El siguiente paso es probar una transformación logarítmica.

## Archivos

- `comparacion_modelos.R`: compara los dos modelos y genera la gráfica.
- `codigo 1 regresion 100.R`, `70.R` y `80.R`: análisis del modelo simple con todos los datos y con particiones 70/30 y 80/20. Incluyen las pruebas de supuestos.
- `Fish.xlsx`: datos.

## Cómo ejecutarlo

```r
install.packages(c("readxl", "lmtest"))
```

```bash
Rscript comparacion_modelos.R
```

Los otros scripts también usan `psych`, `ggplot2`, `GGally`, `faraway` y `tseries`, y piden elegir `Fish.xlsx` al abrirse.
