%% Analisis definitivo de ruido experimental del Laboratorio 10
% Solo procesa capturas con prefijo valida_. Cada condicion tiene dos
% repeticiones y se excluyen los primeros 100 ms posteriores al reinicio.

clearvars
close all
clc

carpetaScript = fileparts(mfilename("fullpath"));
carpetaRaiz = fileparts(carpetaScript);
carpetaCapturas = fullfile(carpetaRaiz,"04_Ensayos","capturas");
carpetaResultados = fullfile(carpetaRaiz,"05_Resultados");
carpetaFiguras = fullfile(carpetaResultados,"figuras");
if ~isfolder(carpetaFiguras), mkdir(carpetaFiguras); end

archivos = [
    "valida_basal_sin_ruido_20261127_205652.csv"
    "valida_basal_sin_ruido_rep2_20261127_211245.csv"
    "valida_entrada_150k_2p273vrms_20261127_210430.csv"
    "valida_entrada_150k_2p273vrms_rep2_20261127_210542.csv"
    "valida_punto_medio_15k_500mvrms_20261127_210954.csv"
    "valida_punto_medio_15k_500mvrms_rep2_20261127_211103.csv"];
condicion = ["basal";"basal";"entrada_150k";"entrada_150k"; ...
    "punto_medio_15k";"punto_medio_15k"];
repeticion = [1;2;1;2;1;2];
amplitud_generador_Vrms = [0;0;2.273;2.273;0.500;0.500];
assert(all(startsWith(archivos,"valida_")), ...
    "El analisis definitivo solo admite archivos con prefijo valida_.");

inicioEstacionario_s = 0.10;
nEnsayos = numel(archivos);
datosCentrados = cell(nEnsayos,1);
tiempoAnalisis_s = cell(nEnsayos,1);
psd = cell(nEnsayos,1);
frecuencia_Hz = cell(nEnsayos,1);
N = zeros(nEnsayos,1); N_analisis = N; Fs_Hz = N; jitter_pct = N;
media_mV = N; sigma_mV = N; pico_a_pico_mV = N; flatness = N;
frecuencia_dominante_Hz = N; error_parseval_pct = N;

for i = 1:nEnsayos
    ruta = fullfile(carpetaCapturas,archivos(i));
    assert(isfile(ruta),"No se encontro la captura valida: %s",ruta);
    T = readtable(ruta,CommentStyle="#",VariableNamingRule="preserve");
    requeridas = ["k","t_us","y_rel_mV","intervalo_us","flags"];
    assert(all(ismember(requeridas,string(T.Properties.VariableNames))), ...
        "Faltan columnas requeridas en %s.",archivos(i));
    assert(all(diff(T.k) == 1),"k no es consecutivo en %s.",archivos(i));
    assert(~any(bitand(uint16(T.flags),uint16(63)) ~= 0), ...
        "Hay banderas fatales en %s.",archivos(i));

    t = double(T.t_us(:))*1e-6;
    y = double(T.y_rel_mV(:));
    dt = diff(t);
    idx = t >= inicioEstacionario_s;
    assert(nnz(idx) >= 128,"Registro estacionario demasiado corto.");
    yEst = y(idx);
    yC = yEst-mean(yEst);
    N(i) = numel(y); N_analisis(i) = numel(yEst);
    Fs_Hz(i) = 1/mean(dt); jitter_pct(i) = 100*std(dt)/mean(dt);
    media_mV(i) = mean(yEst); sigma_mV(i) = std(yEst,0);
    pico_a_pico_mV(i) = range(yEst);

    [pDiag,fDiag] = periodogram(yC,hann(numel(yC)),numel(yC),Fs_Hz(i),"psd");
    pSeguro = max(pDiag,realmin(class(pDiag)));
    flatness(i) = exp(mean(log(pSeguro)))/mean(pSeguro);
    [~,idxDom] = max(pDiag(2:end));
    frecuencia_dominante_Hz(i) = fDiag(idxDom+1);
    [psd{i},frecuencia_Hz{i}] = pmtm(yC,4,numel(yC),Fs_Hz(i));
    [pRect,fRect] = periodogram(yC,rectwin(numel(yC)),numel(yC),Fs_Hz(i),"psd");
    pTiempo = mean(yC.^2);
    pFrecuencia = sum(pRect)*(fRect(2)-fRect(1));
    error_parseval_pct(i) = 100*abs(pFrecuencia-pTiempo)/max(pTiempo,eps);
    datosCentrados{i} = yC;
    tiempoAnalisis_s{i} = t(idx)-inicioEstacionario_s;
end

resumenRepeticiones = table(condicion,repeticion,amplitud_generador_Vrms, ...
    archivos,N,N_analisis,Fs_Hz,jitter_pct,media_mV,sigma_mV, ...
    pico_a_pico_mV,flatness,frecuencia_dominante_Hz,error_parseval_pct);
writetable(resumenRepeticiones,fullfile(carpetaResultados, ...
    "resumen_ruido_experimental_lab10.csv"));

nombresCondicion = ["basal";"entrada_150k";"punto_medio_15k"];
sigmaAgrupada_mV = zeros(3,1); varianzaAgrupada_mV2 = zeros(3,1);
N_agrupado = zeros(3,1);
for j = 1:3
    idxCond = condicion == nombresCondicion(j);
    yAgrupada = vertcat(datosCentrados{idxCond});
    N_agrupado(j) = numel(yAgrupada);
    sigmaAgrupada_mV(j) = std(yAgrupada,0);
    varianzaAgrupada_mV2(j) = var(yAgrupada,0);
end
varianzaExceso_mV2 = max(varianzaAgrupada_mV2-varianzaAgrupada_mV2(1),0);
sigmaExceso_mV = sqrt(varianzaExceso_mV2);

% Intensidad discreta equivalente inferida mediante el modelo identificado.
A = [0.802095314 0; -0.249628290 0.075573623];
B = [-0.631610701; 0.130459085]; C = [0 1]; Bmedio = [1;0];
Sentrada = dlyap(A,B*B'); Smedio = dlyap(A,Bmedio*Bmedio');
gananciaVarEntrada = C*Sentrada*C'; gananciaVarMedio = C*Smedio*C';
Rv_V2 = varianzaAgrupada_mV2(1)*1e-6;
qEquivalente_V2 = [0; varianzaExceso_mV2(2)*1e-6/gananciaVarEntrada; ...
    varianzaExceso_mV2(3)*1e-6/gananciaVarMedio];
resumenCondiciones = table(nombresCondicion,N_agrupado,sigmaAgrupada_mV, ...
    varianzaAgrupada_mV2,sigmaExceso_mV,varianzaExceso_mV2,qEquivalente_V2);
resumenCondiciones.Rv_V2 = repmat(Rv_V2,3,1);
writetable(resumenCondiciones,fullfile(carpetaResultados, ...
    "covarianzas_ruido_validas_lab10.csv"));

figura = figure(Name="Ruido valido - Laboratorio 10",Color="w", ...
    Position=[80 80 1180 820]);
tl = tiledlayout(figura,2,2,TileSpacing="compact",Padding="compact");
colores = [0.20 0.20 0.20; 0.00 0.45 0.74; 0.85 0.33 0.10];
estilos = ["-","--","-","--","-","--"];
ax1 = nexttile(tl,[1 2]); hold(ax1,"on")
for i = 1:nEnsayos
    j = find(nombresCondicion == condicion(i));
    plot(ax1,tiempoAnalisis_s{i},datosCentrados{i},Color=colores(j,:), ...
        LineStyle=estilos(i),LineWidth=1);
end
hold(ax1,"off"); grid(ax1,"on")
xlabel(ax1,"Tiempo desde 100 ms (s)"); ylabel(ax1,"Salida centrada (mV)")
title(ax1,"Registros estacionarios validos")
legend(ax1,condicion+" rep "+repeticion,Location="eastoutside")
ax2 = nexttile(tl); hold(ax2,"on")
for i = 1:nEnsayos
    j = find(nombresCondicion == condicion(i));
    plot(ax2,frecuencia_Hz{i},pow2db(psd{i}),Color=colores(j,:), ...
        LineStyle=estilos(i),LineWidth=1);
end
hold(ax2,"off"); grid(ax2,"on"); xlim(ax2,[0 min(Fs_Hz)/2])
xlabel(ax2,"Frecuencia (Hz)"); ylabel(ax2,"PSD (dB mV^2/Hz)")
title(ax2,"PSD multitaper (NW = 4)")
ax3 = nexttile(tl); b = bar(ax3,sigmaAgrupada_mV,FaceColor="flat");
b.CData = colores; grid(ax3,"on"); xticks(ax3,1:3)
xticklabels(ax3,["Basal","Entrada 150 kOhm","Medio 15 kOhm"])
xtickangle(ax3,18); ylabel(ax3,"Desviacion estandar (mV)")
title(ax3,"Dispersion agrupada")
title(tl,"Caracterizacion valida de ruido - Laboratorio 10")
exportgraphics(figura,fullfile(carpetaFiguras, ...
    "comparacion_ruido_experimental_lab10.png"),Resolution=180);

fprintf("\nANALISIS DEFINITIVO DE RUIDO - LABORATORIO 10\n")
disp(resumenRepeticiones(:,["condicion","repeticion","media_mV", ...
    "sigma_mV","pico_a_pico_mV","jitter_pct"]));
disp(resumenCondiciones);
fprintf("Rv experimental agrupada = %.6e V^2\n",Rv_V2);
fprintf("q equivalente por entrada = %.6e V^2/muestra\n",qEquivalente_V2(2));
fprintf("q equivalente en punto medio = %.6e V^2/muestra\n",qEquivalente_V2(3));
fprintf("Maximo error de Parseval = %.6f %%\n",max(error_parseval_pct));
