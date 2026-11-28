# Matriz de cumplimiento de la Práctica 10

Revisión final del 27 de noviembre de 2026 contra el enunciado vigente. La
evidencia se encuentra en el informe, los scripts, las capturas y los archivos
de resultados; no se considera cumplido un requisito solo por existir código.

| Requisito | Evidencia incorporada | Estado |
|---|---|---|
| 1. Seleccionar y justificar el tiempo de muestreo | Modelo identificado, `Ts = 2 ms`, relación 28.5 con la frecuencia de corte dominante, ISR máxima de `116 us` y limitación explícita de `tau2 < Ts` | Cumplido |
| 2. Determinar `Rv` y `Rw` | Seis capturas válidas; `Rv = 3.4216e-6 V²`, dos estimaciones de proceso con diferencia de `0.71 %` y `Rw = 4.7283e-5 V²` | Cumplido |
| 3. Obtener `M_inf`, `Ke_inf` y mostrar Riccati recursiva con dos `M(0)` | Matrices numéricas, residuo `8.64e-20`, figura de convergencia y condiciones `M(0)=M_inf` y `M(0)=100 M_inf + Rv I` | Cumplido |
| 4. Definir ponderaciones del LQG integral compatibles con el filtro | Tres pares `Q/R`, elección justificada del caso 3, polos de control y estimación, referencia de `500 mV` y verificación de márgenes | Cumplido |
| 5. Implementar en PSoC y comparar Kalman con un observador 5x por UART | Doce capturas físicas, estados estimados, innovación, integrador, mando solicitado/aplicado, tiempos y banderas; dos repeticiones por estimador y condición | Cumplido |
| 6. Comparar experimento con MATLAB y discutir dinámica, estimación y esfuerzo | Métricas físicas y simuladas, contraste de `xhat1` con J6 y diagnóstico estadístico de la innovación | Cumplido |

## Alcance de las conclusiones

- `Ts = 2 ms` representa bien la dinámica dominante y deja amplio margen de
  cómputo. El modo de `0.774 ms` queda condensado en un polo discreto próximo a
  cero y no se afirma que sus detalles estén resueltos por las muestras.
- `Rv` caracteriza la cadena completa de medida en reposo, no exclusivamente el
  ADC. `Rw` es una intensidad discreta equivalente para las perturbaciones
  ensayadas, no una propiedad invariable de cualquier perturbación posible.
- La coincidencia de `0.71 %` entre las dos rutas respalda la conversión al mismo
  modelo de proceso, pero no prueba independencia estadística entre fuentes.
- Kalman reduce en simulación el RMSE de `x1` y `x2` en `12.3 %` y `8.7 %`.
  En el banco, el seguimiento y el mando son prácticamente iguales a los del
  observador 5x; por eso no se afirma superioridad global.
- La varianza centrada de la innovación de Kalman queda entre 0.81 y 1.14 veces
  la predicción. El sesgo cercano a `-4 mV` y las correlaciones residuales
  indican un offset o una dinámica pequeña no modelada.
- La referencia de `500 mV` evita que la cuantización y el ruido instrumental
  dominen el ensayo. El máximo mando físico fue `527.5 mV`, sin saturación dentro
  del rango de `±1 V`.
- La configuración final cargada es `MONITOR`; ambos DAC quedan en cero. Las
  configuraciones LQG y toda la telemetría se conservan para repetir el ensayo.
