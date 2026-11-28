/* Identificacion incluida en la cabecera de cada registro experimental. */
#ifndef LAB9_VERSION_H
#define LAB9_VERSION_H

/* Identificadores incluidos en cada captura para demostrar que el ensayo
 * corresponde al modelo identificado y al estimador implementados. */
#include "lab9_config.h"

#define LAB9_VERSION_TEXTO          "LAB10-2026-11-25"
#define LAB9_MODELO_TEXTO           "IDENTIFICADO"
#if LAB10_ESTIMADOR == LAB10_ESTIMADOR_KALMAN
#define LAB9_ESTIMADOR_TEXTO        "KALMAN_ESTACIONARIO"
#else
#define LAB9_ESTIMADOR_TEXTO        "OBSERVADOR_5X"
#endif

#endif
