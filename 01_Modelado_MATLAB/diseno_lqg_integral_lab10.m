% LABORATORIO 10 - FILTRO DE KALMAN Y LQG CON ACCION INTEGRAL
%
% El regulador y el estimador se disenan con el modelo identificado validado
% en el Laboratorio 9. El modelo nominal se conserva como referencia, no como
% base de sintesis. El script cubre:
%   1) modelo discreto y seleccion de Ts;
%   2) estimacion trazable de Rv y Rw;
%   3) M_inf, Ke_inf y Riccati recursiva con dos M(0);
%   4) tres reguladores LQR integrales heredados del Laboratorio 9;
%   5) comparacion Kalman vs. observador cinco veces mas rapido;
%   6) exportacion de tablas, figuras y parametros para firmware.
%
% Convenciones:
%   x = [x1; x2], y = C*x, C = [0 1]
%   x[k+1] = A*x[k] + B*u[k] + B1*w[k]
%   y_m[k] = C*x[k] + v[k]
%   xi[k+1] = xi[k] + r[k] - y_m[k]
%   u[k] = -Kx*xhat[k] - Ki*xi[k]

clearvars;
clc;
close all;

fprintf('\nLABORATORIO 10 - LQG INTEGRAL CON MODELO IDENTIFICADO\n');
fprintf('Los resultados de este script son simulaciones.\n');

%% 1. Configuracion comun con el Laboratorio 9
Ts = 0.002;
fs = 1/Ts;
N = 600;
t = (0:N-1)'*Ts;
inicioReferencia = 33;
finReferencia = 333;
referencia = zeros(N, 1);
referencia(inicioReferencia:finReferencia) = 0.500;

limites.uMin = -1.000;
limites.uMax = 1.000;
limites.qPos = 0.015370448;
limites.qNeg = 0.010560423;
limites.codigoPosMax = 65;
limites.codigoNegMax = 94;
limites.antiwindup = true;

fprintf('Ts = %.3f ms; fs = %.1f Hz.\n', 1000*Ts, fs);
fprintf(['Se conserva Ts porque fue validado en hardware, discretiza la ', ...
    'dinamica identificada y deja margen de ejecucion en la ISR.\n']);

%% 2. Modelo nominal de componentes (solo sensibilidad)
R5 = 150e3;
R6 = 47e3;
R1 = 15e3;
R2 = 47e3;
C1 = 100e-9;
C3 = 100e-9;
C = [0, 1];
D = 0;

Fnom = [-1/(R5*C1), 0; -1/(R2*C3), -1/(R1*C3)];
Gnom = [-1/(R6*C1); 0];
sistemaNominal = c2d(ss(Fnom, Gnom, C, D), Ts, "zoh");
[Anom, Bnom, ~, ~] = ssdata(sistemaNominal);

%% 3. Modelo identificado adoptado para toda la sintesis
Kid = 1.002941;
tau1 = 0.00906915;
tau2 = 0.000774399;
gananciaEtapa1 = R5/R6;
gananciaEtapa2 = Kid/gananciaEtapa1;

Fid = [-1/tau1, 0; -gananciaEtapa2/tau2, -1/tau2];
Gid = [-gananciaEtapa1/tau1; 0];
sistemaIdentificado = c2d(ss(Fid, Gid, C, D), Ts, "zoh");
[A, B, ~, ~] = ssdata(sistemaIdentificado);

assert(rank(ctrb(A, B)) == 2, "El modelo identificado no es controlable.");
assert(rank(obsv(A, C)) == 2, "El modelo identificado no es observable.");
assert(rank(obsv(A, C*A)) == 2, ...
    "El estimador actual no puede construirse con este modelo.");

disp('A identificada ='); disp(A);
disp('B identificada ='); disp(B);

%% 4. Covarianzas de ruido y mecanismo de inyeccion
% Como en Idoyaga-Gamarra, w se inyecta fisicamente en el estado intermedio
% x1. Por ello B1=[1;0] y w se expresa en voltios equivalentes sobre x1.
B1 = [1; 0];
carpetaScript = fileparts(mfilename('fullpath'));
archivoCovarianzas = fullfile(carpetaScript, '..', '05_Resultados', ...
    'covarianzas_ruido_validas_lab10.csv');
assert(isfile(archivoCovarianzas), ...
    "Ejecute primero analizar_capturas_ruido_lab10.m.");
tablaCovarianzas = readtable(archivoCovarianzas, ...
    'VariableNamingRule','preserve');
assert(height(tablaCovarianzas) == 3 && ...
    all(ismember(["nombresCondicion","qEquivalente_V2","Rv_V2"], ...
    string(tablaCovarianzas.Properties.VariableNames))), ...
    "El archivo de covarianzas no tiene el formato esperado.");

Rv = tablaCovarianzas.Rv_V2(1);
qEntrada = tablaCovarianzas.qEquivalente_V2(2);
qPuntoMedio = tablaCovarianzas.qEquivalente_V2(3);
discrepanciaQ = abs(qEntrada-qPuntoMedio)/mean([qEntrada,qPuntoMedio]);
assert(discrepanciaQ < 0.10, ...
    "Las dos estimaciones experimentales de Rw difieren mas de 10%%.");
Rw = mean([qEntrada,qPuntoMedio]);
sigmaV = sqrt(Rv);
sigmaW = sqrt(Rw);
fuenteRv = "experimental_2_repeticiones";
fuenteRw = "experimental_2_rutas";
Qw = B1*Rw*B1';

fprintf('\nRv = %.9g V^2 (sigma_v = %.3f mV, %s).\n', ...
    Rv, 1000*sigmaV, fuenteRv);
fprintf('Rw = %.9g V^2 (sigma_w = %.3f mV, %s).\n', ...
    Rw, 1000*sigmaW, fuenteRw);
fprintf(['Validacion cruzada de Rw: entrada = %.9g, punto medio = %.9g ', ...
    'V^2; diferencia = %.2f %%.\n'],qEntrada,qPuntoMedio,100*discrepanciaQ);

%% 5. Kalman estacionario: M_inf y Ke_inf
% dare(A',C',Qw,Rv) resuelve exactamente la ecuacion de Riccati previa del
% enunciado: M=A*(M-M*C'/(C*M*C'+Rv)*C*M)*A'+Qw.
[MInf, ~, ~] = dare(A', C', Qw, Rv);
MInf = real((MInf+MInf')/2);
SInf = C*MInf*C'+Rv;
KeInf = MInf*C'/SInf;
PInf = MInf-MInf*C'/SInf*C*MInf;
residuoRiccati = norm( ...
    MInf-(A*PInf*A'+Qw), inf);
polosKalman = eig((eye(2)-KeInf*C)*A);

assert(residuoRiccati < 1e-10, ...
    "La solucion estacionaria no satisface Riccati.");
assert(all(eig(MInf) >= -1e-12), "MInf no es semidefinida positiva.");
assert(max(abs(polosKalman)) < 1, "El filtro de Kalman es inestable.");

disp('MInf ='); disp(MInf);
disp('PInf ='); disp(PInf);
disp('KeInf ='); disp(KeInf);
disp('Polos del Kalman actual ='); disp(polosKalman.');
fprintf('Residuo de Riccati estacionaria: %.3e.\n', residuoRiccati);

%% 6. Riccati recursiva con las dos condiciones iniciales solicitadas
Nriccati = 160;
M0Estacionaria = MInf;
M0Distinta = 100*MInf+max(Rv, eps)*eye(2);
[histInf, errorInf] = evolucionKalman( ...
    A, C, Qw, Rv, M0Estacionaria, MInf, Nriccati);
[histDistinta, errorDistinta] = evolucionKalman( ...
    A, C, Qw, Rv, M0Distinta, MInf, Nriccati);

assert(max(abs(histInf(:,1)-KeInf)) < 1e-10, ...
    "Ke(k) no inicia en KeInf cuando M(0)=MInf.");
assert(errorDistinta(end) < 1e-8, ...
    "La Riccati recursiva no converge desde M(0) distinta.");

%% 7. Reguladores LQR integrales heredados del Laboratorio 9
Aaug = [A, zeros(2,1); -C, 1];
Baug = [B; 0];
assert(rank(ctrb(Aaug, Baug)) == 3, ...
    "El sistema aumentado no es controlable.");

casos(1).nombre = "caso_1";
casos(1).Q = diag([0.01, 0.01, 0.001]);
casos(1).R = 1;
casos(2).nombre = "caso_2";
casos(2).Q = diag([0.01, 0.01, 0.1]);
casos(2).R = 0.1;
casos(3).nombre = "caso_3";
casos(3).Q = diag([0.01, 0.01, 0.001]);
casos(3).R = 0.01;

tablaLqr = table();
for i = 1:numel(casos)
    [K, S, polos] = dlqr(Aaug, Baug, casos(i).Q, casos(i).R);
    casos(i).K = K;
    casos(i).S = S;
    casos(i).polos = polos;
    assert(max(abs(polos)) < 1, ...
        "El regulador del caso %d es inestable.", i);
    fila = table(i, casos(i).nombre, casos(i).Q(1,1), ...
        casos(i).Q(2,2), casos(i).Q(3,3), casos(i).R, ...
        K(1), K(2), K(3), max(abs(polos)), ...
        'VariableNames', {'caso','nombre','Q11','Q22','Q33','R', ...
        'Kx1','Kx2','Ki','radio_espectral'});
    tablaLqr = [tablaLqr; fila]; %#ok<AGROW>
end

% El caso 3 se adopta como punto de partida: mantiene la ponderacion de
% estados del caso 1, acelera la respuesta y evita la agresividad del caso 2.
casoSeleccionado = 3;
Kseleccionada = casos(casoSeleccionado).K;
Kx = Kseleccionada(1:2);
Ki = Kseleccionada(3);
polosControl = casos(casoSeleccionado).polos;

%% 8. Observador actual cinco veces mas rapido
% En tiempo discreto, multiplicar por cinco la rapidez equivale a elevar a
% la quinta potencia los polos dominantes: exp(s*Ts)^5=exp(5*s*Ts).
[~, orden] = sort(abs(polosControl), 'descend');
polosDominantes = polosControl(orden(1:2));
polosRapidos = polosDominantes.^5;
Lrapido = place(A', (C*A)', polosRapidos).';
polosObservadorRapido = eig((eye(2)-Lrapido*C)*A);

assert(max(abs(polosKalman)) < max(abs(polosControl)), ...
    "El Kalman no es suficientemente rapido respecto del regulador.");
assert(max(abs(sort(polosObservadorRapido)-sort(polosRapidos))) < 1e-8, ...
    "Los polos del observador rapido no coinciden con el diseno.");

disp('Ganancia del observador cinco veces mas rapido ='); disp(Lrapido);
disp('Polos del observador rapido ='); disp(polosObservadorRapido.');

%% 9. Simulacion reproducible con ruido comun
rng(1010, 'twister');
ruidoProceso = sigmaW*randn(N,1);
ruidoMedida = sigmaV*randn(N,1);

simKalman = simularLazo(A, B, C, B1, KeInf, Kx, Ki, referencia, ...
    ruidoProceso, ruidoMedida, limites, inicioReferencia);
simRapido = simularLazo(A, B, C, B1, Lrapido, Kx, Ki, referencia, ...
    ruidoProceso, ruidoMedida, limites, inicioReferencia);

metKalman = calcularMetricas(simKalman, referencia, inicioReferencia, ...
    finReferencia);
metRapido = calcularMetricas(simRapido, referencia, inicioReferencia, ...
    finReferencia);

tablaComparacion = table( ...
    ["Kalman"; "Observador_5x"], ...
    [metKalman.rmseX1_mV; metRapido.rmseX1_mV], ...
    [metKalman.rmseX2_mV; metRapido.rmseX2_mV], ...
    [metKalman.rmseY_mV; metRapido.rmseY_mV], ...
    [metKalman.rmseSeguimiento_mV; metRapido.rmseSeguimiento_mV], ...
    [metKalman.uRms_mV; metRapido.uRms_mV], ...
    [metKalman.uPico_mV; metRapido.uPico_mV], ...
    [metKalman.saturaciones; metRapido.saturaciones], ...
    'VariableNames', {'estimador','rmse_x1_mV','rmse_x2_mV', ...
    'rmse_y_mV','rmse_seguimiento_mV','u_rms_mV','u_pico_mV', ...
    'saturaciones'});

disp(' ');
disp('REGULADORES LQR INTEGRALES:');
disp(tablaLqr);
disp('COMPARACION DE ESTIMADORES:');
disp(tablaComparacion);

%% 10. Exportacion de resultados y figuras
carpetaResultados = fullfile(carpetaScript, '..', '05_Resultados');
carpetaFiguras = fullfile(carpetaResultados, 'figuras');
if ~isfolder(carpetaResultados), mkdir(carpetaResultados); end
if ~isfolder(carpetaFiguras), mkdir(carpetaFiguras); end

writetable(tablaLqr, fullfile(carpetaResultados, ...
    'resumen_lqr_integral_lab10.csv'));
writetable(tablaComparacion, fullfile(carpetaResultados, ...
    'comparacion_estimadores_lab10.csv'));

tablaSenales = table(t, referencia, ruidoProceso, ruidoMedida, ...
    simKalman.y, simKalman.ym, simKalman.xhat(1,:).', ...
    simKalman.xhat(2,:).', simKalman.u, simRapido.y, ...
    simRapido.xhat(1,:).', simRapido.xhat(2,:).', simRapido.u, ...
    'VariableNames', {'t_s','r_V','w_V','v_V','y_kalman_V', ...
    'ym_kalman_V','xhat1_kalman_V','xhat2_kalman_V','u_kalman_V', ...
    'y_obs5x_V','xhat1_obs5x_V','xhat2_obs5x_V','u_obs5x_V'});
writetable(tablaSenales, fullfile(carpetaResultados, ...
    'simulacion_lqg_lab10.csv'));

figRiccati = figure('Color','w','Name','Riccati Kalman Lab10');
tiledlayout(2,1,'TileSpacing','compact');
nexttile;
semilogy(0:Nriccati-1, max(errorInf, eps), 'LineWidth', 1.3);
hold on;
semilogy(0:Nriccati-1, max(errorDistinta, eps), 'LineWidth', 1.3);
grid on;
ylabel('||M(k)-MInf||inf');
legend('M(0)=MInf','M(0) distinta','Location','best');
title('Convergencia de la Riccati del estimador');
nexttile;
plot(0:Nriccati-1, histDistinta(1,:), 'LineWidth', 1.2);
hold on;
plot(0:Nriccati-1, histDistinta(2,:), 'LineWidth', 1.2);
yline(KeInf(1), '--');
yline(KeInf(2), '--');
grid on;
xlabel('Muestra k');
ylabel('Ganancia');
legend('Ke_1(k)','Ke_2(k)','Ke_1 Inf','Ke_2 Inf', ...
    'Location','best');
exportgraphics(figRiccati, fullfile(carpetaFiguras, ...
    'convergencia_riccati_kalman_lab10.png'), 'Resolution', 220);

figComparacion = figure('Color','w','Name','LQG Lab10');
tiledlayout(3,1,'TileSpacing','compact');
nexttile;
stairs(1000*t, 1000*referencia, 'k--', 'LineWidth', 1.2);
hold on;
stairs(1000*t, 1000*simKalman.y, 'LineWidth', 1.1);
stairs(1000*t, 1000*simRapido.y, 'LineWidth', 1.1);
grid on;
ylabel('Salida [mV]');
legend('Referencia','Kalman','Observador 5x','Location','best');
nexttile;
stairs(1000*t, 1000*(simKalman.x(1,:).'-simKalman.xhat(1,:).'), ...
    'LineWidth', 1.0);
hold on;
stairs(1000*t, 1000*(simRapido.x(1,:).'-simRapido.xhat(1,:).'), ...
    'LineWidth', 1.0);
grid on;
ylabel('Error x1 [mV]');
legend('Kalman','Observador 5x','Location','best');
nexttile;
stairs(1000*t, 1000*simKalman.u, 'LineWidth', 1.1);
hold on;
stairs(1000*t, 1000*simRapido.u, 'LineWidth', 1.1);
yline(1000*limites.uMax, 'k--');
yline(1000*limites.uMin, 'k--');
grid on;
xlabel('Tiempo [ms]');
ylabel('Mando [mV]');
legend('Kalman','Observador 5x','Limites','Location','best');
exportgraphics(figComparacion, fullfile(carpetaFiguras, ...
    'comparacion_kalman_observador_lab10.png'), 'Resolution', 220);

save(fullfile(carpetaResultados, 'parametros_diseno_lab10.mat'), ...
    'Ts','A','B','C','B1','Rv','Rw','MInf','PInf','KeInf', ...
    'Lrapido','Aaug','Baug','casos','casoSeleccionado','Kx','Ki', ...
    'polosKalman','polosObservadorRapido','polosControl');

fprintf('\nResultados escritos en: %s\n', carpetaResultados);

%% Funciones locales
function [histK, errorM] = evolucionKalman(A, C, Qw, Rv, M, MInf, N)
    histK = zeros(size(A,1), N);
    errorM = zeros(N,1);
    for k = 1:N
        S = C*M*C'+Rv;
        K = M*C'/S;
        P = M-K*C*M;
        histK(:,k) = K;
        errorM(k) = norm(M-MInf, inf);
        M = A*P*A'+Qw;
        M = (M+M')/2;
    end
end

function S = simularLazo(A, B, C, B1, L, Kx, Ki, r, w, v, limites, kInicio)
    cantidad = numel(r);
    x = zeros(2,1);
    z = zeros(2,1);
    xi = 0;
    S.x = zeros(2,cantidad);
    S.xhat = zeros(2,cantidad);
    S.y = zeros(cantidad,1);
    S.ym = zeros(cantidad,1);
    S.u = zeros(cantidad,1);
    S.uSolicitada = zeros(cantidad,1);
    S.saturado = false(cantidad,1);

    for k = 1:cantidad
        y = C*x;
        ym = y+v(k);
        innovacion = ym-C*z;
        xhat = z+L*innovacion;

        if k < kInicio
            uSolicitada = 0;
            uAplicada = 0;
            xi = 0;
        else
            uSolicitada = -Kx*xhat-Ki*xi;
            uLimitada = min(limites.uMax, max(limites.uMin, uSolicitada));
            uAplicada = cuantizarMando(uLimitada, limites);
            saturado = abs(uLimitada-uSolicitada) > 1e-12;
            error = r(k)-ym;
            bloqueo = limites.antiwindup && ...
                ((uSolicitada > limites.uMax && error > 0) || ...
                 (uSolicitada < limites.uMin && error < 0));
            if ~bloqueo, xi = xi+error; end
        end

        S.x(:,k) = x;
        S.xhat(:,k) = xhat;
        S.y(k) = y;
        S.ym(k) = ym;
        S.u(k) = uAplicada;
        S.uSolicitada(k) = uSolicitada;
        if k < kInicio
            S.saturado(k) = false;
        else
            S.saturado(k) = saturado;
        end

        x = A*x+B*uAplicada+B1*w(k);
        z = A*xhat+B*uAplicada;
        assert(all(isfinite([x; z; xi; uAplicada])), ...
            "La simulacion produjo NaN o Inf.");
    end
end

function u = cuantizarMando(u, limites)
    if u >= 0
        codigo = min(limites.codigoPosMax, ...
            max(0, round(u/limites.qPos)));
        u = codigo*limites.qPos;
    else
        codigo = min(limites.codigoNegMax, ...
            max(0, round(-u/limites.qNeg)));
        u = -codigo*limites.qNeg;
    end
end

function m = calcularMetricas(S, r, kInicio, kFin)
    ventana = kInicio:kFin;
    errorEstado = S.x-S.xhat;
    m.rmseX1_mV = 1000*sqrt(mean(errorEstado(1,:).^2));
    m.rmseX2_mV = 1000*sqrt(mean(errorEstado(2,:).^2));
    m.rmseY_mV = 1000*sqrt(mean((S.y-S.ym).^2));
    m.rmseSeguimiento_mV = 1000*sqrt(mean((r(ventana)-S.y(ventana)).^2));
    m.uRms_mV = 1000*sqrt(mean(S.u(ventana).^2));
    m.uPico_mV = 1000*max(abs(S.u));
    m.saturaciones = nnz(S.saturado);
end

