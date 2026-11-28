# Validación previa en modo MONITOR

Fecha: 27 de noviembre de 2026.

Se programó el firmware `LAB10-2026-11-25` y se recibió por COM9, a
57 600 bit/s, una trama completa de 600 muestras. La cabecera identificó el
modelo `IDENTIFICADO`, el estimador `KALMAN_ESTACIONARIO`, el caso 3, un
período nominal de 2000 us y una referencia configurada de 500 mV.

La secuencia fue consecutiva, desde `k=0` hasta `k=599`. Los intervalos
medidos estuvieron entre 1999 y 2001 us y el tiempo de ejecución de la ISR
entre 46 y 50 us. Todas las muestras presentaron `flags=0`,
`u_solicitada_mV=0`, `u_nominal_mV=0`, `dac_pos=0` y `dac_neg=0`. La trama
finalizó con `DAC=0`.

Este resultado habilita únicamente la revalidación acotada en lazo abierto;
no constituye todavía autorización para cerrar el lazo.
