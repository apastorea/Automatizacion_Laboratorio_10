# Firmware PSoC 5LP - Laboratorio 10

Se parte del proyecto compilado del Laboratorio 9 para conservar la
calibracion ADC/DAC, el periodo de 2 ms, la telemetria y los enclavamientos de
seguridad. Los nombres internos `lab9_*` se mantienen para no romper las
referencias del proyecto PSoC Creator; los comentarios y la funcionalidad
corresponden al Laboratorio 10.

## Cambios funcionales

- El estimador puede seleccionarse en compilacion entre Kalman estacionario y
  observador actual cinco veces mas rapido.
- El caso LQR integral predeterminado pasa a ser el caso 3.
- La telemetria incluye `xhat1`, `xhat2`, innovacion y la salida efectivamente
  usada por el controlador.
- El ruido de medida opcional es seudogaussiano, determinista y reproducible.
  Se suma despues de calibrar y referir a cero la lectura ADC.
- El ruido de proceso **no se genera por software**: se aplica con un
  generador externo al nodo de `x1`, como en Idoyaga-Gamarra. La amplitud debe
  revalidarse en MONITOR y lazo abierto antes de cerrar el lazo.

## Seguridad

La copia entregada permanece en `MONITOR`, con los DAC en cero, el ruido de
medida deshabilitado y todos los enclavamientos de actuacion en cero. Los
valores preliminares de `Rv` y `Rw` no autorizan un ensayo fisico.

## Integracion

1. Abrir `PSoC_Creator_Lab10_Base/Lab9.cywrk` en PSoC Creator 4.4.
2. Copiar los archivos de `src/` sobre `Lab9.cydsn/`.
3. Compilar primero en MONITOR.
4. Repetir la calibracion y completar `03_Calibracion/datos/`.
5. Regenerar las ganancias en MATLAB y actualizar las constantes si cambian
   `Rv` o `Rw`.
6. Habilitar cada enclavamiento por separado, nunca todos a la vez.

