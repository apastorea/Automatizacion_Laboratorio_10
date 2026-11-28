# Validez de las mediciones del 27/11/2026

Las primeras mediciones se realizaron con las resistencias de inyeccion
intercambiadas. Se conservan como evidencia de diagnostico, pero son invalidas
para calcular `Rv`, `Rw`, ganancias de Kalman o conclusiones.

El analisis definitivo admite exclusivamente:

- `valida_basal_sin_ruido_20261127_205652.csv`
- `valida_basal_sin_ruido_rep2_20261127_211245.csv`
- `valida_entrada_150k_2p273vrms_20261127_210430.csv`
- `valida_entrada_150k_2p273vrms_rep2_20261127_210542.csv`
- `valida_punto_medio_15k_500mvrms_20261127_210954.csv`
- `valida_punto_medio_15k_500mvrms_rep2_20261127_211103.csv`

Condiciones: basal con ambas ramas desconectadas; entrada con 150 kOhm y
2.273 V RMS reales; punto medio con 15 kOhm y 500 mV RMS. En todos los casos
se excluyen los primeros 100 ms. El script de analisis contiene una lista
blanca y rechaza archivos sin prefijo `valida_`.
