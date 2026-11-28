# Protocolo para completar los incisos 5 y 6

Este protocolo comienza con el firmware en `MONITOR`, el generador apagado y
las dos resistencias de inyeccion desconectadas. La referencia de todos los
ensayos de control es 0.5 V.

## A. Revalidacion previa al cierre

1. Programar el HEX actualizado en `MONITOR` y comprobar por UART la cabecera,
   `Ts = 2 ms`, 600 muestras, ausencia de banderas fatales y ambos DAC en cero.
2. Medir el cero de J5 (mando) y J7 (salida). No continuar si existe una
   tension inesperada o una deriva visible.
3. Compilar temporalmente `LAZO_ABIERTO`, autorizar solo ese modo y aplicar el
   pulso de 0.5 V. Verificar polaridad y escala. Como antecedente, el Lab. 9
   actualizado midio aproximadamente 0.480 V en J5 y 0.496 V en J7.
4. Volver a `MONITOR`. Si el signo, amplitud o retorno a cero no son correctos,
   detener la campana y corregir el montaje.

## B. Matriz experimental minima

Realizar dos repeticiones independientes de cada celda:

| Estimador | Sin ruido agregado | Entrada, 150 kOhm y 2.273 V RMS | Punto medio, 15 kOhm y 0.500 V RMS |
|---|---:|---:|---:|
| Kalman estacionario | 2 | 2 | 2 |
| Observador 5x | 2 | 2 | 2 |

Total: 12 capturas UART y 12 capturas sincronizadas del osciloscopio.

La prueba opcional de ruido de medida por software agrega cuatro capturas mas
(dos por estimador). Debe declararse como ensayo de robustez y documentar la
varianza total; no se mezcla con la estimacion basal de `Rv`.

## C. Cableado y captura

- CH1 del Rigol: estado intermedio `x1`.
- CH2 del Rigol: salida final `y`.
- Disparo: flanco ascendente de CH2, alrededor de 0.25 V.
- Escala inicial de CH2: 0.2 V/div; tiempo: 100 o 200 ms/div.
- El mando se obtiene por UART; si se desea corroborarlo fisicamente, realizar
  una captura adicional con CH1 en J5.
- Guardar CSV y pantalla del Rigol. La medicion de `x1` permite comparar
  `xhat1`; sin ella no se puede afirmar experimentalmente la precision del
  primer estado.

Antes de cambiar una resistencia o un punto de inyeccion:

1. apagar `OUTPUT` del Agilent;
2. volver a `MONITOR`;
3. verificar DAC=0;
4. cambiar el cableado;
5. comprobar la perturbacion en el Rigol;
6. recien entonces habilitar nuevamente el lazo.

## D. Variables que debe contener UART

`k`, `t_us`, `r_mV`, `y_rel_mV`, `xhat1_mV`, `xhat2_mV`, `xi_mV`,
`innovacion_mV`, `u_solicitada_mV`, `u_nominal_mV`, `dac_pos`, `dac_neg`,
`cpu_us`, `intervalo_us` y `flags`.

Rechazar una captura si hay muestras perdidas, banderas fatales, periodo fuera
de tolerancia, recorte ADC, saturacion no prevista o una configuracion del
generador distinta de la registrada.

## E. Metricas para el inciso 6

Para cada repeticion y para el promedio de las dos repeticiones:

- salida: tiempo de subida 10--90 %, establecimiento al 2 % y robusto al 5 %,
  sobrepasamiento y error estacionario;
- estimacion: RMSE de `xhat1-x1_Rigol`, RMSE de `xhat2-y_Rigol`, media y RMS de
  la innovacion;
- mando: RMS, pico positivo y negativo, energia `sum(u^2)*Ts`, saturaciones y
  bloqueos de anti-windup;
- ejecucion: media, maximo y jitter de `intervalo_us`, y maximo de `cpu_us`.

La simulacion debe usar la misma referencia, el mismo estimador, los mismos
limites y, cuando sea posible, la perturbacion registrada en CH1. Presentar una
tabla simulacion--experimento y graficos superpuestos de `y`, `x1/xhat1`,
`y/xhat2` y `u`.

## F. Criterio de cierre

El inciso 5 queda respaldado cuando existen las capturas de ambos estimadores,
la cabecera UART demuestra que se ejecuto la ganancia correcta y las banderas
confirman un ensayo valido. El inciso 6 queda respaldado cuando las 12 capturas
se procesan con las metricas anteriores y el informe discute las diferencias
sin atribuir al modelo resultados que solo fueron observados en simulacion.

Al terminar, programar nuevamente `MONITOR`, comprobar ambos DAC en cero y
dejar el `OUTPUT` del Agilent apagado.
