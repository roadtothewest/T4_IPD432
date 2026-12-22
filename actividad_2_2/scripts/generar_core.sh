#!/usr/bin/env bash
# generar_core.sh <salida> [csim] [cosim] - Genera el Verilog del core con Vitis HLS (10 ns).
# Deja el componente en <salida>/coproc_hls y copia el Verilog a <salida>/verilog.
#   csim:  además corre el testbench en C (exhaustivo).
#   cosim: además co-simula el RTL (subconjunto del testbench).
# Requiere:  source <instalación>/2025.2/Vitis/settings64.sh
set -euo pipefail
export LIBRARY_PATH=/usr/lib/x86_64-linux-gnu${LIBRARY_PATH:+:$LIBRARY_PATH}   # cosim en Ubuntu
F=$(realpath "$(dirname "$0")/../hls")
mkdir -p "$1"; S=$(realpath "$1"); shift
C=$S/coproc_hls; mkdir -p "$C"; cd "$C"

config() {   # $1 = archivo, $2 = opciones del testbench
    cat > "$1" <<CFG
part=xc7a100tcsg324-1

[hls]
flow_target=vivado
package.output.format=ip_catalog
package.output.syn=false
syn.top=coproc
syn.file=$F/coproc.cpp
tb.file=$F/tb_coproc.cpp
tb.cflags=$2
clock=10ns
CFG
}
config hls_config.cfg ""
config cosim_config.cfg "-DCORTO"

for paso in "$@"; do
    [ "$paso" = csim ] && vitis-run --mode hls --csim --config hls_config.cfg --work_dir coproc > csim.log 2>&1 \
        && grep comprobaciones csim.log
done
v++ -c --mode hls --config hls_config.cfg --work_dir coproc > sintesis.log 2>&1
rm -rf "$S/verilog"; cp -r coproc/hls/syn/verilog "$S/verilog"
echo "Verilog en $S/verilog   Reporte: $C/coproc/hls/syn/report/csynth.rpt"
for paso in "$@"; do
    [ "$paso" = cosim ] && vitis-run --mode hls --cosim --config cosim_config.cfg --work_dir coproc > cosim.log 2>&1 \
        && grep -E "comprobaciones|co-simulation finished" cosim.log
done
exit 0
