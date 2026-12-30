# Fish Weight Prediction with Linear Regression in R

How much does the prediction of a fish's weight improve when its length and width are used in addition to its height? This project compares both models on a dataset of 159 fish from 7 species.

## Results

10-fold cross-validation with 158 fish:

| Model | Variables | R² | RMSE (g) | MAE (g) |
|---|---|---|---|---|
| Simple | Height | 0.52 | 248.0 | 166.6 |
| Multiple | Length, height and width | **0.87** | **129.4** | **98.5** |

The multiple model reduces the error (RMSE) by about 48%. The advantage holds with 70/30 and 80/20 splits.

![Actual and predicted weight](real_vs_predicho.png)

## Limitations

- The multiple model predicts negative weights for 19 fish, all weighing 55 g or less: the relationship between size and weight is not linear.
- The residuals do not meet the assumptions of normality (Shapiro-Wilk) or constant variance (Breusch-Pagan).
- One fish with a recorded weight of 0 was excluded as a data entry error.

The next step is to try a logarithmic transformation.

## Files

- `comparacion_modelos.R`: compares both models and generates the plot.
- `codigo 1 regresion 100.R`, `codigo 1 regresion 70.R` and `codigo 1 regresion 80.R`: analysis of the simple model with all the data and with 70/30 and 80/20 splits, including tests of the model assumptions.
- `Fish.xlsx`: data.

## Usage

```r
install.packages(c("readxl", "lmtest"))
```

```bash
Rscript comparacion_modelos.R
```

The other scripts also use `psych`, `ggplot2`, `GGally`, `faraway` and `tseries`, and ask you to select `Fish.xlsx` when they start.
