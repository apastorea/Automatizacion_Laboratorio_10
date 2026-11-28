# Calibracion de las covarianzas `Rv` y `Rw`

Las covarianzas no deben copiarse del informe de 2023. Deben estimarse sobre
el montaje actual, con el mismo periodo de muestreo de 2 ms y las mismas
escalas ADC que se usaran en el ensayo.

## 1. Ruido de medida `Rv`

1. Programar `MONITOR`: ambos DAC en cero y generador externo apagado.
2. Esperar la estabilizacion termica del acondicionamiento.
3. Registrar por UART al menos 2000 muestras de la salida calibrada y referida
   a cero, sin tocar cables ni escala.
4. Guardar un CSV en `datos/ruido_medida_reposo.csv` con una columna `y_V`.
5. El script elimina la media y calcula la varianza poblacional
   `Rv = var(y_V,1)`.

Si existe deriva visible, no debe confundirse con ruido blanco: primero se
debe corregir la causa o documentar y remover una tendencia lenta.

## 2. Ruido de proceso `Rw`

Se conserva el mecanismo de Idoyaga-Gamarra: generador gaussiano externo
conectado al estado intermedio `x1` de la planta. El rango de actuacion vigente,
revalidado en la revision final del Laboratorio 9, es de +/-1 V y la referencia
de los ensayos de control es 0.5 V.

Secuencia segura:

1. Mantener el PSoC en `MONITOR` y verificar ambos DAC en cero.
2. Conectar el generador a `x1` mediante la misma red de inyeccion/suma del
   antecedente, con masa comun y sin unir directamente dos salidas activas.
3. Comenzar con `sigma_w = 5 mV` y offset cero. Verificar con osciloscopio que
   `x1`, la salida y el ADC permanecen dentro de sus rangos.
4. Registrar simultaneamente el ruido realmente presente en `x1`.
5. Guardar `datos/ruido_proceso_x1.csv` con una columna `x1_V` y al menos 2000
   muestras.
6. El script calcula `Rw = var(x1_V,1)` y usa `B1 = [1;0]`.

La amplitud final se fija por medicion, no por el valor configurado en el
generador. Si se usa una red resistiva de inyeccion, la atenuacion medida queda
incorporada automaticamente en `x1_V`.

La verificacion se realiza conforme a
`../04_Ensayos/protocolo_osciloscopio_ruido_lab10.md`. El barrido inicial del
33220A usa 50, 100, 150 y 200 mV RMS, una rama por vez. Luego de comprobar los
margenes se alcanzaron 2.273 V RMS en la entrada mediante 150 kOhm y 0.500 V
RMS en el punto medio mediante 15 kOhm, sin recorte. No se usa promediado del
osciloscopio para calcular RMS de ruido.

La funcion `Noise` del 33220A tiene ancho de banda fijo de 10 MHz. Su parametro
de frecuencia no modifica la señal; la perturbacion relevante es la medida en
la planta despues de la red resistiva y de la dinamica analogica.

## 3. Ruido de medida artificial

Para repetir la comparacion de 2023, el firmware puede sumar una secuencia
seudogaussiana a la lectura calibrada del ADC. La semilla es fija para que las
dos variantes de estimador reciban la misma realizacion. Esta opcion esta
deshabilitada por defecto y su desviacion debe coincidir con el ensayo que se
quiera documentar.

## Esquemas de CSV

`ruido_medida_reposo.csv`:

```text
t_s,y_V
0.000,0.0012
0.002,0.0008
```

`ruido_proceso_x1.csv`:

```text
t_s,x1_V
0.000,-0.0031
0.002,0.0044
```

