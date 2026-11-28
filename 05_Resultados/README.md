# Resultados

Los archivos `resumen_lqr_integral_lab10.csv`,
`comparacion_estimadores_lab10.csv`, `simulacion_lqg_lab10.csv`, las figuras y
`parametros_diseno_lab10.mat` se generan ejecutando
`01_Modelado_MATLAB/diseno_lqg_integral_lab10.m`.

Las covarianzas ya son experimentales y se obtuvieron de seis capturas
incluidas en la lista blanca de
`04_Ensayos/capturas/VALIDEZ_MEDICIONES_20261127.md`.

- `resumen_ruido_experimental_lab10.csv`: metricas por repeticion.
- `covarianzas_ruido_validas_lab10.csv`: agrupacion, `Rv` y dos estimaciones
  independientes de la intensidad de proceso.
- `parametros_diseno_lab10.mat`: Kalman y LQG regenerados.
- `comparacion_estimadores_lab10.csv`: simulacion actualizada.
- `comparacion_lqg_experimental_lab10.csv`: métricas de las doce capturas de
  lazo cerrado.
- `validacion_x1_scope_lab10.csv`: contraste sincronizado de `xhat1` con J6.
- `diagnostico_innovacion_lab10.csv`: media, varianza, NIS y autocorrelación de
  la innovación por captura.
- `resumen_diagnostico_innovacion_lab10.csv`: promedio de las dos repeticiones
  por estimador y condición.

