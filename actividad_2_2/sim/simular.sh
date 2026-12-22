#!/usr/bin/env bash
# simular.sh <dir verilog de HLS> - Simula el coprocesador completo con xsim.
# Requiere:  source <instalación>/2025.2/Vivado/settings64.sh
set -euo pipefail
export LIBRARY_PATH=/usr/lib/x86_64-linux-gnu    # el enlazador de xelab no busca ahí en Ubuntu
AQUI=$(cd "$(dirname "$0")" && pwd); V=$(realpath "$1")
mkdir -p "$AQUI/build"; cd "$AQUI/build"
cp "$V"/*.dat . 2>/dev/null || true
xvlog -sv "$AQUI"/../rtl/coproc_pkg.sv "$AQUI"/../rtl/tareas_anteriores/*.sv "$AQUI"/../rtl/{core_if,cmd_decoder,output_interface,coprocessor}.sv "$AQUI"/tb_coprocessor.sv > compilar.log
xvlog "$AQUI"/../rtl/tareas_anteriores/*.v "$V"/*.v >> compilar.log
xelab -debug off -timescale 1ns/1ps tb_coprocessor -s sim > elab.log
xsim sim -R | grep -vE "^(INFO|\*\*|  \*\*|$)"
