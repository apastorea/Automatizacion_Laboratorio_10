% VERIFICAR_FIRMWARE_LAB10 Comprueba trazabilidad MATLAB-C del Lab 10.

clearvars;
clc;

carpeta = fileparts(mfilename('fullpath'));
raiz = fullfile(carpeta, '..');
archivoMat = fullfile(raiz, '05_Resultados', ...
    'parametros_diseno_lab10.mat');
archivoC = fullfile(raiz, '02_Firmware_PSoC_5LP', 'src', ...
    'lab9_control_optimo.c');
archivoConfig = fullfile(raiz, '02_Firmware_PSoC_5LP', 'src', ...
    'lab9_config.h');
archivoHex = fullfile(raiz, '02_Firmware_PSoC_5LP', ...
    'PSoC_Creator_Lab10_Base', 'Lab9.cydsn', 'CortexM3', ...
    'ARM_GCC_541', 'Release', 'Lab9.hex');

assert(isfile(archivoMat), "Falta ejecutar diseno_lqg_integral_lab10.m.");
assert(isfile(archivoC), "No se encuentra el nucleo C.");
assert(isfile(archivoConfig), "No se encuentra la configuracion C.");
assert(isfile(archivoHex), "No se encuentra el HEX compilado.");

D = load(archivoMat);
textoC = fileread(archivoC);
textoConfig = fileread(archivoConfig);

valores = [D.A(1,1), D.A(2,1), D.A(2,2), D.B(1), D.B(2), ...
    D.KeInf(:).', D.Lrapido(:).', D.Kx(:).', D.Ki];
nombres = ["A11","A21","A22","B1","B2","Ke1","Ke2", ...
    "L5x1","L5x2","Kx1","Kx2","Ki"];

% Extrae todas las constantes float del archivo y comprueba que cada valor
% de MATLAB tenga una representacion C con error inferior a 1e-6.
tokens = regexp(textoC, ...
    '[-+]?(?:\d+\.\d+|\d+)(?:[eE][-+]?\d+)?f', 'match');
constantes = cellfun(@(s) str2double(erase(s,'f')), tokens);
for i = 1:numel(valores)
    errorMin = min(abs(constantes-valores(i)));
    assert(errorMin < 1e-6, ...
        "No coincide %s entre MATLAB y C (error %.3e).", ...
        nombres(i), errorMin);
end

assert(contains(textoConfig, ...
    '#define LAB9_MODO                  LAB9_MODO_MONITOR'), ...
    "El firmware entregado no esta en MONITOR.");
assert(contains(textoConfig, ...
    '#define LAB9_CASO                  LAB9_CASO_3'), ...
    "El caso del firmware no coincide con el seleccionado.");
assert(contains(textoConfig, ...
    '#define LAB10_RUIDO_MEDIDA_HABILITADO  (0u)'), ...
    "El ruido de medida artificial debe quedar deshabilitado.");

fprintf('Firmware verificado: %d constantes coinciden con MATLAB.\n', ...
    numel(valores));
fprintf('HEX presente y configuracion segura confirmada.\n');

