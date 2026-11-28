# Plan de ensayos - Laboratorio 10

Todos los ensayos usan `Ts = 2 ms`, referencia de 500 mV y 600 muestras. Cada
captura UART debe conservar la cabecera de metadatos del firmware.

## Capturas validas del 27/11/2026

La lista blanca se documenta en `capturas/VALIDEZ_MEDICIONES_20261127.md`.
Los archivos anteriores sin prefijo `valida_` no se usan porque las
resistencias de inyeccion estaban intercambiadas. Resultados agrupados:

- basal: sigma = 1.850 mV;
- entrada, 150 kOhm y 2.273 V RMS: sigma = 2.849 mV;
- punto medio, 15 kOhm y 500 mV RMS: sigma = 3.583 mV.

Las dos rutas estimaron `Rw` con 0.71 % de diferencia. El Agilent quedo en
`OUTPUT OFF` al finalizar.

## Secuencia obligatoria

1. `MONITOR`, generador apagado: verificar ADC, cero, temporizacion y DAC=0.
2. Lazo abierto con pulsos de +/-500 mV: revalidar signo y escalas.
3. Calibracion de `Rv` con la planta en reposo.
4. Calibracion de `Rw` con ruido externo en `x1` y lazo abierto/monitor.
   Antes de la captura UART larga, ejecutar el barrido y las capturas definidos
   en `protocolo_osciloscopio_ruido_lab10.md`.
5. Regenerar `M_inf`, `Ke_inf` y las constantes de firmware.
6. LQG-Kalman sin ruido artificial.
7. Observador 5x sin ruido artificial.
8. LQG-Kalman con ruido de proceso externo.
9. Observador 5x con la misma configuracion del generador.
10. Repetir ambos con ruido de medida artificial si la consigna experimental
    lo requiere.
11. Reprogramar `MONITOR` al finalizar.

## Capturas esperadas

Guardar en `capturas/`:

- `monitor.csv`
- `lazo_abierto_pos.csv` y `lazo_abierto_neg.csv`
- `lqg_kalman_sin_ruido.csv`
- `observador_5x_sin_ruido.csv`
- `lqg_kalman_ruido_proceso.csv`
- `observador_5x_ruido_proceso.csv`
- `lqg_kalman_ruido_medida.csv`
- `observador_5x_ruido_medida.csv`

## Variables UART minimas

`k,t_us,y_rel_mV,y_control_mV,r_mV,u_nominal_mV,xhat1_mV,xhat2_mV,xi_mV,innovacion_mV,cpu_us,intervalo_us,flags`

No incorporar una captura al informe si tiene muestras perdidas, banderas
fatales, saturacion ADC o periodo fuera de tolerancia.

Las capturas de ambas ramas alimentadas por un unico generador deben rotularse
como ruido comun correlacionado. No deben presentarse como dos realizaciones
independientes ni utilizarse solas para estimar covarianzas.

