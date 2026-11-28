# Protocolo de osciloscopio y barrido de ruido - Laboratorio 10

Este protocolo complementa la captura UART. Su objetivo es medir la
perturbacion realmente presente en la planta, detectar saturaciones analogicas
y conservar evidencia visual reproducible para el informe.

## Configuracion comun

- PSoC programado en `MONITOR`; ambos DAC deben permanecer en cero.
- Agilent 33220A en `Noise`, offset 0 V y carga configurada `High Z`.
- Salida del generador apagada durante cualquier cambio de cableado.
- Sondas del osciloscopio en `10X`, acoplamiento DC y masas conectadas
  exclusivamente al GND comun del circuito.
- CH1: salida de la primera etapa de la planta, nodo intermedio `x1`.
- CH2: salida final de la planta, antes del acondicionamiento del ADC.
- No usar promediado para caracterizar ruido. Usar adquisicion normal para RMS
  y, cuando sea posible, `Peak Detect` para comprobar picos.
- Registrar RMS AC, media, minimo, maximo y pico a pico de ambos canales.

No se debe usar como CH1 el nodo inversor del operacional: su condicion de
masa virtual puede ocultar la perturbacion aunque la etapa este respondiendo.

## Captura basal

1. Generador con `OUTPUT` apagado.
2. Esperar al menos 5 s sin tocar cables.
3. Ajustar escalas para observar milivoltios sin recorte.
4. Capturar una pantalla con ambos canales y sus mediciones.
5. Guardar como `scope_basal_ruido_lab10.png` y anotar los metadatos.

## Barrido por rama

Cada rama se ensaya por separado. Comenzar siempre con 50 mV RMS y avanzar
solo despues de verificar forma de onda y margenes:

| Paso | Amplitud del 33220A |
|---:|---:|
| 1 | 50 mV RMS |
| 2 | 100 mV RMS |
| 3 | 150 mV RMS |
| 4 | 200 mV RMS |

Para cada paso:

1. Encender `OUTPUT` y observar durante al menos 5 s.
2. Comprobar ausencia de recorte, asimetria o desplazamiento DC.
3. Registrar RMS, minimo y maximo de `x1` y de la salida.
4. Apagar `OUTPUT` antes de cambiar amplitud o rama.

La amplitud final se fija buscando una perturbacion claramente superior al
ruido basal, idealmente entre 5 y 10 mV RMS en la variable relevante, sin que
la perturbacion domine la referencia de 500 mV. Los niveles finales validados
fueron 2.273 V RMS en la entrada con 150 kOhm y 500 mV RMS en el punto medio
con 15 kOhm.

## Criterios de parada

Detener el barrido y apagar inmediatamente `OUTPUT` si ocurre cualquiera de
estas condiciones:

- salida de la planta con picos de magnitud mayor que 150 mV durante la
  caracterizacion en `MONITOR`;
- recorte o asimetria en cualquier salida de operacional;
- pin del ADC fuera del intervalo conservador de 0.5 a 4.5 V;
- aparicion de banderas `ADC`, `Y` o cualquier bandera fatal en UART;
- cambio anormal de la media o comportamiento no estacionario;
- picos repetidos incompatibles con el margen de alimentacion de la planta.

El limite de +/-1 V del firmware corresponde al mando del DAC y no debe
interpretarse como limite directo de la salida del generador externo.

## Evidencia minima

- `scope_basal_ruido_lab10.png`;
- `scope_entrada_150k_<nivel>mvrms_lab10.png`;
- `scope_punto_medio_15k_<nivel>mvrms_lab10.png`;
- `scope_ambos_correlacionado_<nivel>mvrms_lab10.png`, solo como ensayo de
  ruido comun correlacionado.

Cada imagen debe acompañarse de un archivo de metadatos basado en
`plantilla_metadatos_scope_ruido_lab10.csv`.

## Interpretacion

La funcion `Noise` del 33220A tiene ancho de banda fijo de 10 MHz; el ajuste de
frecuencia no modifica el ruido. La red RC de la planta y su dinamica filtran
esa señal. Por ello, la amplitud mostrada por el generador no reemplaza la
medicion de la perturbacion realmente presente en `x1` y en la salida.

Las dos ramas alimentadas por el mismo generador reciben ruido correlacionado.
Ese ensayo puede exhibir suma o cancelacion segun los signos de las rutas, pero
no representa dos fuentes independientes y no se usa por si solo para estimar
`Rw` y `Rv`.
