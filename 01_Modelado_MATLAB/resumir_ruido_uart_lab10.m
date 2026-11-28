function resumen = resumir_ruido_uart_lab10(patron)
%RESUMIR_RUIDO_UART_LAB10 Resume capturas crudas sin eliminar atipicos.

arguments
    patron (1,1) string = "*.csv"
end

carpetaScript = fileparts(mfilename("fullpath"));
carpeta = fullfile(carpetaScript, "..", "04_Ensayos", "capturas");
archivos = dir(fullfile(carpeta, patron));
assert(~isempty(archivos), "No hay capturas que coincidan con %s.", patron);

n = numel(archivos);
nombre = strings(n,1);
muestras = zeros(n,1);
media_mV = zeros(n,1);
sigma_mV = zeros(n,1);
varianza_mV2 = zeros(n,1);
pico_mV = zeros(n,1);
Ts_medio_us = zeros(n,1);

for i = 1:n
    ruta = fullfile(archivos(i).folder, archivos(i).name);
    T = readtable(ruta, CommentStyle="#", VariableNamingRule="preserve");
    requeridas = ["k","y_rel_mV","intervalo_us","flags"];
    assert(all(ismember(requeridas, string(T.Properties.VariableNames))), ...
        "Faltan variables en %s.", archivos(i).name);
    assert(~anymissing(T(:,requeridas)), "Hay datos faltantes en %s.", archivos(i).name);
    assert(all(diff(T.k) == 1), "Indice no consecutivo en %s.", archivos(i).name);
    assert(~any(bitand(uint8(T.flags),uint8(63)) ~= 0), ...
        "Bandera fatal en %s.", archivos(i).name);

    nombre(i) = archivos(i).name;
    muestras(i) = height(T);
    media_mV(i) = mean(T.y_rel_mV,"omitmissing");
    sigma_mV(i) = std(T.y_rel_mV,0,"omitmissing");
    varianza_mV2(i) = var(T.y_rel_mV,0,"omitmissing");
    pico_mV(i) = max(abs(T.y_rel_mV),[],"omitmissing");
    Ts_medio_us(i) = mean(T.intervalo_us(2:end),"omitmissing");
end

resumen = table(nombre,muestras,media_mV,sigma_mV,varianza_mV2, ...
    pico_mV,Ts_medio_us);
disp(resumen);
fprintf("Sigma combinada aproximada: %.3f mV\n", ...
    sqrt(mean(resumen.varianza_mV2,"omitmissing")));
end
