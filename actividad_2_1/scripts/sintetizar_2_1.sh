#!/usr/bin/env bash
# sintetizar_2_1.sh - Síntesis C de las configuraciones de la Tabla I (actividad 2.1).
#
# Uso:   scripts/sintetizar_2_1.sh <workspace> [U:P[:T] ...]
#   ej.: scripts/sintetizar_2_1.sh ~/IPD432/T4/vitis_ws 8:16 32:32:5
# T es el período en ns (10 si se omite). Sin lista, corre las 16 de la Tabla I a 10 ns.
# Barrido de reloj: scripts/sintetizar_2_1.sh <workspace> 32:32:5 32:32:15 32:32:30
#
# Por cada configuración crea en <workspace> el componente HLS u<U>_p<P>, con los mismos dos
# archivos que crea el IDE (hls_config.cfg y vitis-comp.json), y corre la síntesis C con el
# mismo comando que ejecuta el IDE al presionar C SYNTHESIS > Run:
#   v++ -c --mode hls --config hls_config.cfg --work_dir sum_vector_elements
# Requiere v++ en el PATH:  source <instalación>/2025.2/Vitis/settings64.sh

set -euo pipefail

WS=$(realpath "$1"); shift
FUENTE=$(realpath "$(dirname "$0")/../fuentes/sum_vector.cpp")
CONFIGS=${*:-"1:1 1:8 1:16 1:32 8:1 8:8 8:16 8:32 16:1 16:8 16:16 16:32 32:1 32:8 32:16 32:32"}
PARALELO=4    # síntesis simultáneas (cada una usa ~1 núcleo y <1 GB de RAM)

sintetizar() {    # $1 = "U:P" o "U:P:T"
    local U P T
    IFS=: read -r U P T <<< "$1"
    T=${T:-10}
    local N="u${U}_p${P}"
    [ "$T" = 10 ] || N="${N}_t${T}"     # p. ej. u32_p32_t5
    local C="$WS/$N"
    mkdir -p "$C"

    # Configuración del componente: solo cambian los factores (syn.cflags).
    cat > "$C/hls_config.cfg" <<EOF
part=xc7a100tcsg324-1

[hls]
flow_target=vivado
package.output.format=ip_catalog
package.output.syn=false
syn.top=sum_vector_elements
syn.file=$FUENTE
clock=${T}ns
syn.cflags=-DU_F=$U -DP_F=$P
EOF

    # Descriptor que usa el IDE para mostrar el componente en el workspace.
    cat > "$C/vitis-comp.json" <<EOF
{
  "name": "$N",
  "type": "HLS",
  "configuration": {
    "componentType": "HLS",
    "configFiles": [
      "hls_config.cfg"
    ],
    "work_dir": "sum_vector_elements"
  },
  "useSysrootToolchain": false,
  "template": "empty_hls_component",
  "templateFlow": "VITIS"
}
EOF

    if (cd "$C" && v++ -c --mode hls --config "$C/hls_config.cfg" \
                      --work_dir sum_vector_elements > sintesis.log 2>&1); then
        echo "OK     $N"
    else
        echo "FALLÓ  $N  (ver $C/sintesis.log)"
    fi
}

export -f sintetizar
export WS FUENTE
printf '%s\n' $CONFIGS | xargs -P "$PARALELO" -I{} bash -c 'sintetizar {}'
