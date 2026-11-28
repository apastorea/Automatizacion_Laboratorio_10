function archivo = capturar_ruido_uart_lab10(etiqueta, puerto, baudios)
%CAPTURAR_RUIDO_UART_LAB10 Captura un bloque MONITOR de 600 muestras.
%   Abra el puerto antes de reiniciar el PSoC. El firmware espera 3 s,
%   adquiere 600 muestras a 2 ms y luego transmite el bloque completo.

arguments
    etiqueta (1,1) string
    puerto (1,1) string = "COM9"
    baudios (1,1) double {mustBePositive, mustBeInteger} = 57600
end

etiqueta = lower(regexprep(strip(etiqueta), "[^a-zA-Z0-9_-]", "_"));
assert(strlength(etiqueta) > 0, "La etiqueta no puede quedar vacia.");

carpetaScript = fileparts(mfilename("fullpath"));
carpetaCapturas = fullfile(carpetaScript, "..", "04_Ensayos", "capturas");
if ~isfolder(carpetaCapturas)
    mkdir(carpetaCapturas);
end
marca = string(datetime("now", Format="yyyyMMdd_HHmmss"));
archivo = fullfile(carpetaCapturas, etiqueta+"_"+marca+".csv");

% Evita que una instancia anterior de MATLAB conserve el puerto bloqueado.
conexiones = serialportfind(Port=puerto, Status="connected");
if ~isempty(conexiones)
    delete(conexiones);
end
s = serialport(puerto, baudios, Timeout=2);
limpieza = onCleanup(@() delete(s)); %#ok<NASGU>
configureTerminator(s, "LF");
flush(s);

fprintf("Puerto %s abierto a %d bit/s. Reinicie AHORA el PSoC.\n", ...
    puerto, baudios);
% Ventana amplia para permitir coordinacion con el operador en el laboratorio.
tiempoEspera_s = 180;
fprintf("Esperando trama MONITOR durante %d s...\n", tiempoEspera_s);

lineas = strings(0,1);
iniciada = false;
filas = 0;
reloj = tic;
while toc(reloj) < tiempoEspera_s && filas < 600
    if s.NumBytesAvailable == 0
        pause(0.02);
        continue
    end
    lectura = readline(s);
    if isempty(lectura)
        continue
    end
    linea = strip(string(lectura));
    if startsWith(linea, "# LAB9 version=")
        assert(contains(linea, "modo=MONITOR"), ...
            "El firmware recibido no esta en modo MONITOR.");
        iniciada = true;
    end
    if iniciada
        lineas(end+1,1) = linea; %#ok<AGROW>
        if ~isempty(regexp(linea, '^\d+,', 'once'))
            filas = filas+1;
        end
    end
end

assert(iniciada, ...
    "No se encontro la cabecera MONITOR. Revise %s, %d bit/s y reinicie el PSoC.", ...
    puerto, baudios);
assert(filas == 600, "Solo se recibieron %d de 600 muestras.", filas);
writelines(lineas, archivo, Encoding="UTF-8");

T = readtable(archivo, CommentStyle="#", VariableNamingRule="preserve");
assert(height(T) == 600 && isequal(T.k, (0:599)'), ...
    "La secuencia UART no es completa o consecutiva.");
assert(~any(bitand(uint8(T.flags), uint8(63)) ~= 0), ...
    "La captura contiene una bandera fatal.");
assert(all(abs(T.intervalo_us(2:end)-2000) <= 200), ...
    "El periodo se aparta de 2 ms +/-10%%.");

fprintf("Captura valida guardada en:\n%s\n", archivo);
fprintf("y_rel: media = %.3f mV, sigma = %.3f mV, pico = %.1f mV\n", ...
    mean(T.y_rel_mV,"omitmissing"), std(T.y_rel_mV,0,"omitmissing"), ...
    max(abs(T.y_rel_mV),[],"omitmissing"));
end
