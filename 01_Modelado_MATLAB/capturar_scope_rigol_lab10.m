function resultado = capturar_scope_rigol_lab10(etiqueta)
%CAPTURAR_SCOPE_RIGOL_LAB10 Guarda pantalla y configuracion del DS1202Z-E.
%   RESULTADO = CAPTURAR_SCOPE_RIGOL_LAB10(ETIQUETA) consulta el
%   osciloscopio mediante VISA sin modificar su configuracion y guarda una
%   imagen PNG y un archivo de metadatos CSV en 04_Ensayos/capturas/scope.

arguments
    etiqueta (1, 1) string = "captura"
end

recurso = "USB0::0x1AB1::0x0517::DS1ZE275014864::0::INSTR";
raiz = fileparts(fileparts(mfilename("fullpath")));
carpetaSalida = fullfile(raiz, "04_Ensayos", "capturas", "scope");
if ~isfolder(carpetaSalida)
    mkdir(carpetaSalida);
end

etiqueta = regexprep(lower(strtrim(etiqueta)), "[^a-z0-9_-]", "_");
marcaTiempo = string(datetime("now", "Format", "yyyyMMdd_HHmmss"));
base = etiqueta + "_" + marcaTiempo;
rutaPng = fullfile(carpetaSalida, base + ".png");
rutaCsv = fullfile(carpetaSalida, base + "_config.csv");

scope = visadev(recurso);
scope.Timeout = 20;
configureTerminator(scope, "LF");
limpieza = onCleanup(@() clear("scope"));

identidad = strip(writeread(scope, "*IDN?"));

% Consultas de solo lectura. No se cambian escalas, canales ni disparo.
comandos = [
    ":CHAN1:DISP?", ":CHAN1:COUP?", ":CHAN1:BWL?", ...
    ":CHAN1:PROB?", ":CHAN1:SCAL?", ":CHAN1:OFFS?", ...
    ":CHAN2:DISP?", ":CHAN2:COUP?", ":CHAN2:BWL?", ...
    ":CHAN2:PROB?", ":CHAN2:SCAL?", ":CHAN2:OFFS?", ...
    ":TIM:SCAL?", ":ACQ:TYPE?", ":TRIG:SWE?", ...
    ":TRIG:EDGE:SOUR?", ":TRIG:EDGE:LEV?"
    ];
nombres = [
    "ch1_visible", "ch1_acoplamiento", "ch1_limite_bw", ...
    "ch1_sonda", "ch1_v_div", "ch1_offset_v", ...
    "ch2_visible", "ch2_acoplamiento", "ch2_limite_bw", ...
    "ch2_sonda", "ch2_v_div", "ch2_offset_v", ...
    "tiempo_s_div", "adquisicion", "barrido_trigger", ...
    "fuente_trigger", "nivel_trigger_v"
    ];
valores = strings(size(comandos));
for k = 1:numel(comandos)
    try
        valores(k) = strip(writeread(scope, comandos(k)));
    catch errorConsulta
        valores(k) = "ERROR: " + string(errorConsulta.message);
    end
end

% El DS1000Z-E entrega la pantalla como bloque binario PNG.
writeline(scope, ":DISP:DATA? ON,OFF,PNG");
pixeles = readbinblock(scope, "uint8");
archivo = fopen(rutaPng, "wb");
assert(archivo >= 0, "No se pudo crear %s", rutaPng);
limpiezaArchivo = onCleanup(@() fclose(archivo));
fwrite(archivo, pixeles, "uint8");
clear limpiezaArchivo

resultado = table(nombres(:), valores(:), ...
    'VariableNames', ["parametro", "valor"]);
resultado = [table("identidad", identidad, ...
    'VariableNames', ["parametro", "valor"]); resultado];
writetable(resultado, rutaCsv);

fprintf("Rigol: %s\n", identidad);
fprintf("Pantalla: %s\n", rutaPng);
fprintf("Configuracion: %s\n", rutaCsv);
end
