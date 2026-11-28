# Compilacion verificada del firmware base del Laboratorio 10

Fecha: 27/11/2026  
Herramienta: PSoC Creator 4.4, ARM GCC 5.4-2016-q2-update  
Configuración: Release

```text
cyprjmgr -wrk Lab9.cywrk -clean -build -c Release -warn High
```

Resultado: compilacion exitosa del firmware LQG modificado, sin advertencias.

La compilacion vigente incorpora referencia de 0.5 V, limites de mando de
+/-1 V, codigos DAC maximos 65/94, Kalman experimental y observador 5x.

- Dispositivo: `CY8C5888LTQ-LP097`.
- Flash: 9640 de 262144 bytes (3,7 %).
- SRAM: 36289 de 65536 bytes (55,4 %).
- Salidas: `Lab9.hex` y `Lab9.elf`.
- Modo predeterminado: `LAB9_MODO_MONITOR`.
- Enclavamientos de actuación: cuatro valores en cero.

El nombre interno del workspace se conserva como `Lab9` para no romper las
referencias de PSoC Creator. La compilacion no programa el dispositivo ni
autoriza el lazo fisico.
