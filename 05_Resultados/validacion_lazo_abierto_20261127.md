# Revalidación física en lazo abierto

Fecha: 27 de noviembre de 2026.

Se aplicó un pulso solicitado de +500 mV entre `k=32` y `k=127`, con una
duración de 192 ms. La actuación cuantizada fue constante en 507 mV mediante
33 cuentas del DAC positivo. La salida relativa de la planta alcanzó 503 mV,
conservó el signo esperado y, una vez retirado el pulso, terminó con una media
de -0,594 mV en las últimas 32 muestras.

La captura contiene 600 muestras consecutivas. No se registraron banderas ni
saturaciones; el mando aplicado fue nulo después de `k=127`. Los intervalos
estuvieron entre 1999 y 2001 us y el máximo tiempo de ejecución fue 59 us.

Archivo de evidencia: `04_Ensayos/capturas/abierto_500mV_20261127_2152.csv`.

El signo, la escala, la cuantización y el retorno seguro quedaron revalidados,
por lo que se habilita el ensayo LQG integral bajo los límites de ±1 V.
