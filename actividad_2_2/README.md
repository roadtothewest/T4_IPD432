# Actividad 2.2: coprocesador vectorial con core en Vitis HLS

eucDist y dotProd sobre vectores de 1024 elementos de 10 bits, por UART, en la Nexys4 DDR.
`hls/`: core en C++. `rtl/`: resto del sistema (`core_if.sv` instancia el core); `rtl/tareas_anteriores/`: UART, display y auxiliares.

## Reproducir

Vitis y Vivado 2025.2. Rutas sin espacios.

```
source <Xilinx>/2025.2/Vitis/settings64.sh
source <Xilinx>/2025.2/Vivado/settings64.sh

scripts/generar_core.sh build          # Verilog del core en build/verilog
sim/simular.sh build/verilog           # opcional: RESULT: PASS
vivado -mode batch -source scripts/implementar.tcl -tclargs build/verilog build/sistema 160    # 7 a 9 min hasta el bitstream (i7-4790K)
vivado -mode batch -source scripts/programar.tcl -tclargs build/sistema/coprocessor_top.bit
```

En Matlab, desde `matlab/`: ajustar el puerto en `coprocessortesting.m` y correrlo.
Se espera `readA_diff = readB_diff = dot_diff = 0` y `|euc_diff| <= 0.5` (eucDist se redondea al entero).
Prueba completa (204 pares de vectores, ~3 min): `pruebas_repetidas('<puerto>', 200)`.
Display: resultado en decimal; con más de 8 dígitos alterna los primeros (con H) y los últimos 8.

Latencia con ILA: `implementar.tcl` con salida `build/ila` y `ila` como último argumento; luego
`vivado -mode batch -source scripts/medir_ila.tcl -tclargs build/ila` y, al ver "ILA armado", correr `coprocessortesting.m`.

## Diseño final

- `ARRAY_PARTITION cyclic factor=64` y `UNROLL` de 128: 128 elementos por ciclo, 2 lecturas por banco.
- `PIPELINE II=1`, período objetivo de 10 ns: la menor latencia en tiempo tras implementar.
- 160 MHz, WNS +0,12 ns.

| | eucDist | dotProd |
|---|---|---|
| Latencia (ILA, `ap_start` a `ap_done`) | 25 ciclos, 156 ns | 17 ciclos, 106 ns |
| Throughput, 160 MHz / (latencia + 1) | 6,2 Mop/s | 8,9 Mop/s |

Sistema (post-implementación): 6707 LUT, 3942 FF, 128 DSP, 0 BRAM. Core: 6444, 3549, 128, 0.
