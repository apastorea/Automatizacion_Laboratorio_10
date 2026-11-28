function archivos = capturar_estados_rigol_lab10(etiqueta)
%CAPTURAR_ESTADOS_RIGOL_LAB10 Exporta J6=x1 y J7=y desde el DS1202Z-E.
%   El osciloscopio debe encontrarse detenido después del transitorio. Se
%   guardan los 1200 puntos visibles de ambos canales, la pantalla y el
%   preámbulo que permite auditar la conversión de cuentas a voltios.

arguments
    etiqueta (1,1) string = "estados"
end

recurso = "USB0::0x1AB1::0x0517::DS1ZE275014864::0::INSTR";
raiz = fileparts(fileparts(mfilename("fullpath")));
carpeta = fullfile(raiz,"04_Ensayos","capturas","scope");
if ~isfolder(carpeta), mkdir(carpeta); end

etiqueta = regexprep(lower(strip(etiqueta)),"[^a-z0-9_-]","_");
marca = string(datetime("now",Format="yyyyMMdd_HHmmss"));
base = fullfile(carpeta,etiqueta+"_"+marca);
archivos = struct("csv",base+".csv","png",base+".png", ...
    "metadatos",base+"_config.csv");

scope = visadev(recurso);
scope.Timeout = 20;
configureTerminator(scope,"LF");
limpieza = onCleanup(@() clear("scope")); %#ok<NASGU>
writeline(scope,":STOP");

[t1,x1,p1] = leerCanal(scope,"CHAN1");
[t2,y,p2] = leerCanal(scope,"CHAN2");
assert(numel(t1)==numel(t2) && max(abs(t1-t2))<1e-9, ...
    "Las bases temporales de CH1 y CH2 no coinciden.");
writetable(table(t1,x1,y,VariableNames=["t_s","x1_j6_V","y_j7_V"]), ...
    archivos.csv);

writeline(scope,":DISP:DATA? ON,OFF,PNG");
pixeles = readbinblock(scope,"uint8");
fid = fopen(archivos.png,"wb");
assert(fid>=0,"No se pudo crear %s",archivos.png);
limpiezaArchivo = onCleanup(@() fclose(fid));
fwrite(fid,pixeles,"uint8");
clear limpiezaArchivo

nombres = ["instrumento";"canal_1";"canal_2";"preambulo_ch1"; ...
    "preambulo_ch2";"muestras"];
valores = [strip(writeread(scope,"*IDN?"));"J6: x1, sonda 10X"; ...
    "J7: y=x2, sonda 1X";join(string(p1),",");join(string(p2),","); ...
    string(numel(t1))];
writetable(table(nombres,valores),archivos.metadatos);

fprintf("Estados RIGOL guardados:\n%s\n%s\n",archivos.csv,archivos.png);
end

function [tiempo,voltaje,preambulo] = leerCanal(scope,canal)
writeline(scope,":WAV:SOUR "+canal);
writeline(scope,":WAV:MODE NORM");
writeline(scope,":WAV:FORM BYTE");
writeline(scope,":WAV:STAR 1");
writeline(scope,":WAV:STOP 1200");
preambulo = str2double(split(strip(writeread(scope,":WAV:PRE?")),","));
assert(numel(preambulo)==10 && all(isfinite(preambulo)), ...
    "Preámbulo RIGOL inválido para %s.",canal);
writeline(scope,":WAV:DATA?");
cuentas = readbinblock(scope,"uint8");
indices = (0:numel(cuentas)-1)';
tiempo = (indices-preambulo(7))*preambulo(5)+preambulo(6);
voltaje = (double(cuentas(:))-preambulo(9)-preambulo(10))*preambulo(8);
end
