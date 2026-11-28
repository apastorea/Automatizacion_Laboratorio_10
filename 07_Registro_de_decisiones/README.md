# Registro de decisiones - Laboratorio 10

## 27/11/2026 - cierre experimental e informe final

- Se completaron doce capturas válidas en lazo cerrado: dos repeticiones para
  Kalman y para el observador 5x, sin ruido agregado, con inyección por 150 kOhm
  en la entrada y por 15 kOhm en el punto medio.
- La referencia definitiva fue 500 mV. No se observaron saturaciones ni fallas
  temporales; el mayor mando físico fue 527.5 mV.
- El seguimiento experimental difiere de MATLAB entre 1.4 y 1.8 %, y el mando
  RMS entre 2.9 y 3.3 %.
- La varianza centrada de la innovación de Kalman quedó entre 0.81 y 1.14 veces
  la predicción de Riccati. Se conserva como limitación un sesgo cercano a
  -4 mV y correlación temporal residual.
- Los seis requisitos del enunciado quedaron respaldados por evidencia. El
  proyecto se restauró finalmente en `MONITOR`, con ambos DAC en cero.

## 27/11/2026 - referencia de 0.5 V y antecedente Lab. 9 actualizado

- Se verifico la rama `main` del repositorio `Automatizacion_Laboratorio_9` en
  el commit `fdeac046d7498dd3cd2429f6d1759a24a49f21b3`.
- La version vigente usa referencia de 0.5 V, limites de mando de +/-1 V,
  codigos DAC maximos 65/94 y umbral de fallo de salida de +/-1.5 V.
- El barrido previo de 0.25, 0.50, 0.75 y 1.00 V selecciono 0.5 V: el peor
  mando entre los tres reguladores fue 0.687 V; 0.75 y 1.00 V saturaron.
- El Laboratorio 10 se sincronizo con ese rango. Para el caso 3 y los ruidos
  experimentales, ambos estimadores alcanzan 507.22 mV de mando maximo y no
  saturan en simulacion.
- La innovacion se implementa como salida medida menos salida estimada,
  `y_m-C*x_pred`, antes de corregir el estado.
- El firmware recompilado permanece en `MONITOR`; la correccion de amplitud no
  autoriza por si sola el cierre del lazo.

## 27/11/2026 - covarianzas experimentales definitivas

- Se descartaron las capturas iniciales porque 150 kOhm y 15 kOhm estaban
  conectadas en los puntos opuestos a los previstos.
- Se repitieron basal, entrada y punto medio dos veces con el cableado
  correcto y se excluyeron los primeros 100 ms.
- Se obtuvo `Rv = 3.42158196e-6 V^2`.
- La entrada produjo `q = 4.71145993e-5 V^2/muestra` y el punto medio
  `q = 4.74514786e-5 V^2/muestra`, con 0.71 % de diferencia.
- Se adopto `Rw = 4.72830390e-5 V^2/muestra`, promedio de ambas rutas.
- El Kalman se regenero sobre el modelo identificado con
  `Ke = [-1.747511128; 0.559781099]`.
- El firmware permanece en `MONITOR`; actualizar ganancias no autoriza el
  cierre del lazo.

## 25/11/2026 - alcance y antecedentes

- El enunciado vigente y el antecedente Idoyaga-Gamarra comparten la tematica
  Kalman/LQG, pero no son identicos.
- La consigna actual agrega Riccati recursiva con dos condiciones iniciales,
  accion integral explicita, compatibilidad de polos y estados por UART.
- Se conserva del antecedente de 2023 el punto fisico de inyeccion de ruido de
  proceso en `x1`, no su amplitud de +/-2.5 V.

## 25/11/2026 - modelo y muestreo

- Regulador y estimadores se sintetizan con el modelo identificado validado en
  el Laboratorio 9.
- El modelo nominal se usa solo para sensibilidad.
- Se mantiene `Ts = 2 ms` por continuidad con la validacion de hardware.
- Parametros identificados: `K = 1.002941`, `tau1 = 9.06915 ms`,
  `tau2 = 0.774399 ms`.

## 25/11/2026 - diseno preliminar

- Hasta recibir capturas se usan `sigma_v = 1.5 mV` y `sigma_w = 5 mV`,
  marcados como preliminares.
- Con esos valores: `Ke = [-1.608701996; 0.516752759]` y polos
  `[0.354377836, 0.082660695]`.
- Se selecciona preliminarmente el caso LQR 3:
  `Kx = [-0.608122502, 0.257675755]`, `Ki = -0.232969182`.
- El observador comparativo usa polos discretos `[0.632700058,
  0.023148465]`, equivalentes a elevar a la quinta potencia los dos polos
  dominantes del controlador seleccionado.
- El firmware queda en `MONITOR`, sin autorizacion de lazo y sin ruido de
  medida artificial.

## 25/11/2026 - verificacion de firmware

- El proyecto PSoC Creator 4.4 fue reconstruido en configuracion Release.
- La compilacion termino sin advertencias y genero `Lab9.hex` y `Lab9.elf`.
- Uso de memoria: 9640 bytes de Flash y 36289 bytes de SRAM.
- El nombre interno `Lab9` se conserva para mantener las referencias del
  workspace; la funcionalidad y los metadatos identifican el Laboratorio 10.

## 27/11/2026 - caracterizacion experimental de ruido

- Las capturas exploratorias a 50 mV RMS mostraron que los primeros 60 a
  70 ms corresponden al transitorio posterior al reinicio; las metricas de
  ruido se calculan desde 100 ms.
- En la zona estacionaria se midieron 1.268 mV RMS de ruido basal, 0.906 mV
  con la rama de entrada, 1.764 mV con la rama del punto medio y un promedio
  de 1.271 mV con ambas ramas conectadas.
- La rama del punto medio es la unica que produjo un incremento distinguible
  en el registro corto. La rama de entrada requiere un barrido de amplitud.
- Antes de capturas UART mas largas se incorporan mediciones de osciloscopio
  en `x1` y en la salida, con barrido de 50 a 200 mV RMS y criterios de parada.
- El ensayo simultaneo con un solo generador se clasifica como ruido comun
  correlacionado; la reduccion observada puede responder a cancelacion entre
  rutas y no demuestra independencia estadistica.

