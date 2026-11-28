# Laboratorio 10 — Filtro de Kalman y regulador LQG con acción integral

Desarrollo completo de la práctica de Automatización. El diseño parte del
modelo identificado y validado en el laboratorio anterior, no del modelo
nominal de componentes. Incluye caracterización experimental del ruido, diseño
en MATLAB, firmware para PSoC 5LP, doce ensayos físicos en lazo cerrado y la
comparación con un observador cinco veces más rápido.

## Resultado principal

- Período de muestreo: `Ts = 2 ms` (`fs = 500 Hz`).
- Referencia de ensayo: `500 mV`.
- Ruido de medida: `Rv = 3.4216e-6 V²`.
- Ruido de proceso equivalente: `Rw = 4.7283e-5 V²` por muestra.
- Ganancia estacionaria: `Ke = [-1.747511; 0.559781]`.
- Regulador elegido: caso 3, con acción integral.
- Doce capturas válidas: dos repeticiones por estimador y condición.
- Tiempo de subida físico: `46–50 ms`.
- Error estacionario medio máximo: `0.275 mV`.
- Diferencia frente a MATLAB: menos de `1.8 %` en RMSE de seguimiento y
  menos de `3.3 %` en mando RMS.
- Saturaciones y fallas temporales registradas: ninguna.

La varianza centrada de la innovación de Kalman quedó entre 0.81 y 1.14 veces
la predicción estacionaria. El sesgo residual de aproximadamente `-4 mV` y la
correlación temporal moderada se documentan como limitaciones del modelo, sin
afectar el seguimiento gracias a la acción integral.

## Estructura

- `00_Enunciado/`: enunciado vigente.
- `01_Modelado_MATLAB/`: diseño, simulación y procesamiento de capturas.
- `02_Firmware_PSoC_5LP/`: proyecto y fuentes del PSoC 5LP.
- `03_Calibracion/`: criterio para obtener `Rv` y `Rw`.
- `04_Ensayos/`: protocolos, lista de validez y capturas UART/osciloscopio.
- `05_Resultados/`: tablas, parámetros y figuras reproducibles.
- `06_Informe_IEEE/`: fuente LaTeX e informe final.
- `07_Registro_de_decisiones/`: trazabilidad y matriz de cumplimiento.
- `output/pdf/`: copia directa del informe para entrega.

## Reproducción

En MATLAB, ejecutar en este orden:

```matlab
run('01_Modelado_MATLAB/diseno_lqg_integral_lab10.m')
run('01_Modelado_MATLAB/analizar_lqg_experimental_lab10.m')
```

El primer script reconstruye el diseño LQR/Kalman y la simulación. El segundo
procesa las doce capturas físicas, genera la comparación experimental y evalúa
la consistencia de la innovación.

## Informe

[Informe_Lab10_Automatizacion_Aldo_Pastore_v1.pdf](output/pdf/Informe_Lab10_Automatizacion_Aldo_Pastore_v1.pdf)

El firmware se dejó finalmente en configuración `MONITOR`, con ambos DAC en
cero. Las configuraciones LQG ensayadas y la telemetría permanecen en el
proyecto para repetir la campaña.
