%% Comparacion experimental del LQG con ambos estimadores
% Procesa exclusivamente las doce capturas validas de la campana final.
% La captura marcada como doble reinicio queda deliberadamente excluida.

clearvars;
close all;
clc;

scriptDir = fileparts(mfilename("fullpath"));
projectDir = fileparts(scriptDir);
captureDir = fullfile(projectDir, "04_Ensayos", "capturas");
resultDir = fullfile(projectDir, "05_Resultados");
figureDir = fullfile(resultDir, "figuras");
if ~isfolder(figureDir)
    mkdir(figureDir);
end
design = load(fullfile(resultDir, "parametros_diseno_lab10.mat"), ...
    "C", "MInf", "Rv");
innovationVarianceTheoretical_mV2 = ...
    (design.C * design.MInf * design.C' + design.Rv) * 1e6;
innovationStdTheoretical_mV = sqrt(innovationVarianceTheoretical_mV2);

fileNames = [
    "lqg_kalman_basal_rep1_20261127.csv"
    "lqg_kalman_basal_rep2_20261127.csv"
    "lqg_kalman_entrada150k_rep1_20261127.csv"
    "lqg_kalman_entrada150k_rep2_20261127.csv"
    "lqg_kalman_medio15k_rep1_20261127.csv"
    "lqg_kalman_medio15k_rep2_20261127.csv"
    "lqg_obs5x_basal_rep1_20261127.csv"
    "lqg_obs5x_basal_rep2_20261127.csv"
    "lqg_obs5x_entrada150k_rep1_20261127.csv"
    "lqg_obs5x_entrada150k_rep2_20261127.csv"
    "lqg_obs5x_medio15k_rep1_20261127.csv"
    "lqg_obs5x_medio15k_rep2_20261127.csv"];

estimators = [repmat("Kalman", 6, 1); repmat("Observador_5x", 6, 1)];
conditions = repmat(repelem(["Basal"; "Entrada_150k"; "Punto_medio_15k"], 2), 2, 1);
repetitions = repmat([1; 2], 6, 1);

nFiles = numel(fileNames);
metrics = table('Size', [nFiles, 21], ...
    'VariableTypes', [repmat("string", 1, 3), "double", repmat("double", 1, 17)], ...
    'VariableNames', ["Estimador", "Condicion", "Archivo", "Repeticion", ...
    "N_muestras", "N_referencia", "y0_mV", "y_ss_mV", "error_ss_mV", ...
    "sigma_ss_mV", "subida_10_90_ms", "establecimiento_2pct_ms", ...
    "sobrepasamiento_pct", "rmse_seguimiento_mV", "rmse_y_estim_mV", ...
    "innovacion_rms_mV", "u_rms_mV", "u_pico_mV", "cpu_max_us", ...
    "intervalo_min_us", "intervalo_max_us"]);

captures = cell(nFiles, 1);
for idx = 1:nFiles
    filePath = fullfile(captureDir, fileNames(idx));
    assert(isfile(filePath), "No se encontro %s.", filePath);
    data = readtable(filePath, 'CommentStyle', '#', 'VariableNamingRule', 'preserve');
    captures{idx} = data;

    assert(height(data) == 600, "%s no contiene 600 muestras.", fileNames(idx));
    assert(isequal(data.k, (0:599).'), "%s tiene indices discontinuos.", fileNames(idx));
    active = data.r_mV == 500;
    activeIdx = find(active);
    assert(numel(activeIdx) == 301 && activeIdx(1) == 33 && activeIdx(end) == 333, ...
        "%s no tiene la ventana de referencia esperada.", fileNames(idx));
    assert(all(data.flags == 0), "%s contiene banderas de seguridad.", fileNames(idx));
    assert(all(data.intervalo_us(2:end) >= 1999 & data.intervalo_us(2:end) <= 2001), ...
        "%s presenta jitter fuera de 1999--2001 us.", fileNames(idx));

    preIdx = max(1, activeIdx(1) - 20):(activeIdx(1) - 1);
    ssIdx = activeIdx(end-99:end);
    y0 = mean(data.y_control_mV(preIdx));
    yss = mean(data.y_control_mV(ssIdx));
    stepAmplitude = 500 - y0;
    riseMs = localRiseTime(data.t_us, data.y_control_mV, activeIdx, y0, 500);
    settlingMs = localSettlingTime(data.t_us, data.y_control_mV, activeIdx, ...
        500, 0.02 * abs(stepAmplitude));
    overshoot = max(0, 100 * (max(data.y_control_mV(activeIdx)) - 500) / abs(stepAmplitude));

    metrics.Estimador(idx) = estimators(idx);
    metrics.Condicion(idx) = conditions(idx);
    metrics.Archivo(idx) = fileNames(idx);
    metrics.Repeticion(idx) = repetitions(idx);
    metrics.N_muestras(idx) = height(data);
    metrics.N_referencia(idx) = numel(activeIdx);
    metrics.y0_mV(idx) = y0;
    metrics.y_ss_mV(idx) = yss;
    metrics.error_ss_mV(idx) = 500 - yss;
    metrics.sigma_ss_mV(idx) = std(data.y_control_mV(ssIdx), 0);
    metrics.subida_10_90_ms(idx) = riseMs;
    metrics.establecimiento_2pct_ms(idx) = settlingMs;
    metrics.sobrepasamiento_pct(idx) = overshoot;
    metrics.rmse_seguimiento_mV(idx) = rms(500 - data.y_control_mV(activeIdx));
    metrics.rmse_y_estim_mV(idx) = rms(data.y_control_mV(activeIdx) - data.xhat2_mV(activeIdx));
    metrics.innovacion_rms_mV(idx) = rms(data.innovacion_mV(activeIdx));
    metrics.u_rms_mV(idx) = rms(data.u_solicitada_mV(activeIdx));
    metrics.u_pico_mV(idx) = max(abs(data.u_solicitada_mV(activeIdx)));
    metrics.cpu_max_us(idx) = max(data.cpu_us);
    metrics.intervalo_min_us(idx) = min(data.intervalo_us(2:end));
    metrics.intervalo_max_us(idx) = max(data.intervalo_us(2:end));
end

metricVars = ["y_ss_mV", "error_ss_mV", "sigma_ss_mV", "subida_10_90_ms", ...
    "establecimiento_2pct_ms", "sobrepasamiento_pct", "rmse_seguimiento_mV", ...
    "rmse_y_estim_mV", "innovacion_rms_mV", "u_rms_mV", "u_pico_mV", "cpu_max_us"];
summaryTable = groupsummary(metrics, ["Estimador", "Condicion"], ["mean", "std"], metricVars);

writetable(metrics, fullfile(resultDir, "resumen_lqg_experimental_lab10.csv"));
writetable(summaryTable, fullfile(resultDir, "comparacion_lqg_experimental_lab10.csv"));

% Consistencia de la innovacion en regimen. Grewal y Andrews indican que,
% para un filtro bien modelado, debe ser aproximadamente insesgada, blanca y
% con covarianza S = C*M(-)*C' + R. Se usan las ultimas 200 muestras activas
% para evitar confundir el transitorio de referencia con una falla estadistica.
maxLag = 20;
innovationDiagnostics = table('Size', [nFiles, 13], ...
    'VariableTypes', [repmat("string", 1, 3), "double", repmat("double", 1, 9)], ...
    'VariableNames', ["Estimador", "Condicion", "Archivo", "Repeticion", ...
    "N_innovacion", "media_innovacion_mV", "sigma_innovacion_mV", ...
    "sigma_teorica_mV", "razon_varianza_S", "NIS_medio", ...
    "rho_lag1", "max_abs_rho_lag1_20", "lags_fuera_95pct"]);
acfByCapture = zeros(maxLag + 1, nFiles);
for idx = 1:nFiles
    data = captures{idx};
    activeIdx = find(data.r_mV == 500);
    diagnosticIdx = activeIdx(end-199:end);
    innovation = data.innovacion_mV(diagnosticIdx);
    centered = innovation - mean(innovation);
    denominator = sum(centered.^2);
    acf = zeros(maxLag + 1, 1);
    acf(1) = 1;
    for lag = 1:maxLag
        acf(lag + 1) = sum(centered(1:end-lag) .* centered(1+lag:end)) / denominator;
    end
    acfByCapture(:, idx) = acf;
    confidence95 = 1.96 / sqrt(numel(innovation));

    innovationDiagnostics.Estimador(idx) = estimators(idx);
    innovationDiagnostics.Condicion(idx) = conditions(idx);
    innovationDiagnostics.Archivo(idx) = fileNames(idx);
    innovationDiagnostics.Repeticion(idx) = repetitions(idx);
    innovationDiagnostics.N_innovacion(idx) = numel(innovation);
    innovationDiagnostics.media_innovacion_mV(idx) = mean(innovation);
    innovationDiagnostics.sigma_innovacion_mV(idx) = std(innovation, 1);
    innovationDiagnostics.sigma_teorica_mV(idx) = innovationStdTheoretical_mV;
    innovationDiagnostics.razon_varianza_S(idx) = ...
        var(innovation, 1) / innovationVarianceTheoretical_mV2;
    innovationDiagnostics.NIS_medio(idx) = ...
        mean(innovation.^2) / innovationVarianceTheoretical_mV2;
    innovationDiagnostics.rho_lag1(idx) = acf(2);
    innovationDiagnostics.max_abs_rho_lag1_20(idx) = max(abs(acf(2:end)));
    innovationDiagnostics.lags_fuera_95pct(idx) = nnz(abs(acf(2:end)) > confidence95);
end
innovationVars = ["media_innovacion_mV", "sigma_innovacion_mV", ...
    "razon_varianza_S", "NIS_medio", "rho_lag1", ...
    "max_abs_rho_lag1_20", "lags_fuera_95pct"];
innovationSummary = groupsummary(innovationDiagnostics, ...
    ["Estimador", "Condicion"], ["mean", "std"], innovationVars);
writetable(innovationDiagnostics, ...
    fullfile(resultDir, "diagnostico_innovacion_lab10.csv"));
writetable(innovationSummary, ...
    fullfile(resultDir, "resumen_diagnostico_innovacion_lab10.csv"));

% Contraste independiente de x1 con el canal J6 del osciloscopio. Las trazas
% se sincronizan por el primer cruce ascendente de 250 mV en la salida J7.
scopeNames = [
    "lqg_kalman_entrada150k_rep2_j6_j7_valida_20261127_220815.csv"
    "lqg_kalman_medio15k_rep2_j6_j7_valida_20261127_221527.csv"
    "lqg_obs5x_basal_rep2_j6_j7_valida_20261127_222114.csv"
    "lqg_obs5x_entrada150k_rep2_j6_j7_valida_20261127_222405.csv"
    "lqg_obs5x_medio15k_rep2_j6_j7_valida_20261127_222826.csv"];
uartRows = [4; 6; 8; 10; 12];
scopeValidation = table('Size', [numel(scopeNames), 9], ...
    'VariableTypes', [repmat("string", 1, 4), repmat("double", 1, 5)], ...
    'VariableNames', ["Estimador", "Condicion", "UART", "Osciloscopio", ...
    "N_comparadas", "rmse_x1_mV", "mae_x1_mV", "sesgo_x1_mV", "correlacion_x1"]);
for idx = 1:numel(scopeNames)
    row = uartRows(idx);
    uart = captures{row};
    scope = readtable(fullfile(captureDir, "scope", scopeNames(idx)), ...
        'VariableNamingRule', 'preserve');
    uartCross = find(uart.y_control_mV >= 250, 1, 'first');
    scopeCross = find(scope.y_j7_V >= 0.250, 1, 'first');
    assert(~isempty(uartCross) && ~isempty(scopeCross), ...
        "No se pudo sincronizar %s.", scopeNames(idx));
    tUart = (uart.t_us - uart.t_us(uartCross)) / 1e6;
    tScope = scope.t_s - scope.t_s(scopeCross);
    compare = uart.r_mV == 500 & tUart >= 0 & tUart <= min(0.50, max(tScope));
    x1Measured = 1000 * interp1(tScope, scope.x1_j6_V, tUart(compare), 'linear');
    x1Error = uart.xhat1_mV(compare) - x1Measured;
    correlation = corr(uart.xhat1_mV(compare), x1Measured, 'Rows', 'complete');

    scopeValidation.Estimador(idx) = estimators(row);
    scopeValidation.Condicion(idx) = conditions(row);
    scopeValidation.UART(idx) = fileNames(row);
    scopeValidation.Osciloscopio(idx) = scopeNames(idx);
    scopeValidation.N_comparadas(idx) = sum(compare);
    scopeValidation.rmse_x1_mV(idx) = rms(x1Error, 'omitnan');
    scopeValidation.mae_x1_mV(idx) = mean(abs(x1Error), 'omitnan');
    scopeValidation.sesgo_x1_mV(idx) = mean(x1Error, 'omitnan');
    scopeValidation.correlacion_x1(idx) = correlation;
end
writetable(scopeValidation, fullfile(resultDir, "validacion_x1_scope_lab10.csv"));

conditionOrder = ["Basal", "Entrada_150k", "Punto_medio_15k"];
conditionTitles = ["Sin ruido agregado", "Ruido por 150 k\Omega", "Ruido en punto medio por 15 k\Omega"];
estimatorOrder = ["Kalman", "Observador_5x"];
colors = [0.0000, 0.4470, 0.7410; 0.8500, 0.3250, 0.0980];

figure('Color', 'w', 'Position', [100, 100, 1200, 650]);
theme(gcf, 'light');
layout = tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
for cIdx = 1:3
    condition = conditionOrder(cIdx);
    nexttile(cIdx);
    hold on;
    yMeans = zeros(600, 2);
    for eIdx = 1:2
        rowIdx = find(estimators == estimatorOrder(eIdx) & conditions == condition);
        yPair = [captures{rowIdx(1)}.y_control_mV, captures{rowIdx(2)}.y_control_mV];
        t = (captures{rowIdx(1)}.t_us - captures{rowIdx(1)}.t_us(33)) / 1000;
        yMeans(:, eIdx) = mean(yPair, 2);
        plot(t, yPair, '-', 'Color', 0.75 + 0.25 * colors(eIdx, :), 'LineWidth', 0.6, ...
            'HandleVisibility', 'off');
        plot(t, yMeans(:, eIdx), 'Color', colors(eIdx, :), 'LineWidth', 1.5);
    end
    plot(t, captures{rowIdx(1)}.r_mV, 'k--', 'LineWidth', 1.0);
    grid on;
    xlim([-30, 650]);
    ylim([-30, 550]);
    title(conditionTitles(cIdx));
    if cIdx == 1
        ylabel('Salida [mV]');
        legend('Kalman', 'Observador 5x', 'Referencia', 'Location', 'southeast');
    end

    nexttile(cIdx + 3);
    hold on;
    for eIdx = 1:2
        rowIdx = find(estimators == estimatorOrder(eIdx) & conditions == condition);
        uPair = [captures{rowIdx(1)}.u_solicitada_mV, captures{rowIdx(2)}.u_solicitada_mV];
        plot(t, uPair, '-', 'Color', 0.75 + 0.25 * colors(eIdx, :), 'LineWidth', 0.6, ...
            'HandleVisibility', 'off');
        plot(t, mean(uPair, 2), 'Color', colors(eIdx, :), 'LineWidth', 1.5);
    end
    grid on;
    xlim([-30, 650]);
    ylim([-100, 600]);
    xlabel('Tiempo desde el escalón [ms]');
    if cIdx == 1
        ylabel('Mando solicitado [mV]');
    end
end
title(layout, 'Comparación experimental del LQG: líneas finas = repeticiones, gruesas = promedio');
exportgraphics(gcf, fullfile(figureDir, "comparacion_lqg_experimental_lab10.png"), 'Resolution', 300);
close(gcf);

figure('Color', 'w', 'Position', [100, 100, 1050, 560]);
theme(gcf, 'light');
layoutAcf = tiledlayout(2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
confidence95 = 1.96 / sqrt(200);
for eIdx = 1:2
    for cIdx = 1:3
        nexttile((eIdx - 1) * 3 + cIdx);
        rowIdx = find(estimators == estimatorOrder(eIdx) & ...
            conditions == conditionOrder(cIdx));
        acfMean = mean(acfByCapture(:, rowIdx), 2);
        stem(0:maxLag, acfMean, 'filled', 'MarkerSize', 3, ...
            'Color', colors(eIdx, :), 'LineWidth', 1.0);
        hold on;
        yline(confidence95, 'k--', 'LineWidth', 0.8);
        yline(-confidence95, 'k--', 'LineWidth', 0.8);
        grid on;
        xlim([0, maxLag]);
        ylim([-0.45, 1.05]);
        title(estimatorOrder(eIdx) + " - " + conditionTitles(cIdx));
        if cIdx == 1
            ylabel('Autocorrelación');
        end
        if eIdx == 2
            xlabel('Retardo [muestras]');
        end
    end
end
title(layoutAcf, 'Autocorrelación de la innovación en régimen');
exportgraphics(gcf, fullfile(figureDir, "autocorrelacion_innovacion_lab10.png"), ...
    'Resolution', 300);
close(gcf);

disp("Resumen por captura:");
disp(metrics(:, ["Estimador", "Condicion", "Repeticion", "y_ss_mV", ...
    "error_ss_mV", "subida_10_90_ms", "establecimiento_2pct_ms", ...
    "rmse_y_estim_mV", "innovacion_rms_mV", "u_pico_mV"]));
disp("Resumen agrupado:");
disp(summaryTable);
disp("Contraste de x1 estimado con J6:");
disp(scopeValidation(:, ["Estimador", "Condicion", "N_comparadas", ...
    "rmse_x1_mV", "sesgo_x1_mV", "correlacion_x1"]));
disp("Consistencia de la innovacion por captura:");
disp(innovationDiagnostics(:, ["Estimador", "Condicion", "Repeticion", ...
    "media_innovacion_mV", "sigma_innovacion_mV", "razon_varianza_S", ...
    "NIS_medio", "max_abs_rho_lag1_20", "lags_fuera_95pct"]));
disp("Consistencia de la innovacion agrupada:");
disp(innovationSummary);

function riseTimeMs = localRiseTime(tUs, y, activeIdx, y0, reference)
stepAmplitude = reference - y0;
lowLevel = y0 + 0.1 * stepAmplitude;
highLevel = y0 + 0.9 * stepAmplitude;
lowRel = find(y(activeIdx) >= lowLevel, 1, 'first');
highRel = find(y(activeIdx) >= highLevel, 1, 'first');
if isempty(lowRel) || isempty(highRel)
    riseTimeMs = NaN;
else
    riseTimeMs = (tUs(activeIdx(highRel)) - tUs(activeIdx(lowRel))) / 1000;
end
end

function settlingTimeMs = localSettlingTime(tUs, y, activeIdx, reference, tolerance)
inside = abs(y(activeIdx) - reference) <= tolerance;
lastOutside = find(~inside, 1, 'last');
if isempty(lastOutside)
    firstInside = 1;
elseif lastOutside == numel(activeIdx)
    settlingTimeMs = NaN;
    return;
else
    firstInside = lastOutside + 1;
end
settlingTimeMs = (tUs(activeIdx(firstInside)) - tUs(activeIdx(1))) / 1000;
end
