# Actividad 2.2: coprocesador vectorial con core en Vitis HLS

eucDist y dotProd sobre vectores de 1024 elementos de 10 bits, por UART, en la Nexys4 DDR.
`hls/`: core en C++. `rtl/`: resto del sistema (`core_if.sv` instancia el core); `rtl/tareas_anteriores/`: UART, display y auxiliares.

## Reproducir

Vitis y Vivado 2025.2. Rutas sin espacios.

**1. Verilog del core**, en Vitis:

- Crear un componente HLS con `hls/coproc.cpp` y el testbench `hls/tb_coproc.cpp`: top `coproc`, part `xc7a100tcsg324-1`, reloj de 10 ns y flujo **Vivado IP** (Vitis Kernel cambia las interfaces).
- C Synthesis > Run: 27 ciclos, 128 DSP, 6578 FF, 15409 LUT. El Verilog queda en `<componente>/<componente>/hls/syn/verilog`.
- Opcional: C Simulation (~1 min, 0 errores). Para C/RTL Cosimulation, agregar antes `-DPASO=8192` a los CFLAGS del testbench (`tb.cflags`), que lo acorta.

O bien, con bash y `settings64.sh` de Vitis cargado: `scripts/generar_core.sh build` deja el mismo Verilog en `build/verilog`.

**2. Sistema**, desde esta carpeta y con `settings64.sh` (o `.bat`) de Vivado cargado:

```
vivado -mode batch -source scripts/implementar.tcl -tclargs <verilog> build/sistema 160    # 7 a 9 min hasta el bitstream (i7-4790K)
vivado -mode batch -source scripts/programar.tcl -tclargs build/sistema/coprocessor_top.bit
sim/simular.sh <verilog>               # opcional, bash: RESULT: PASS
```

Con `166.7` en lugar de `160` no cumple timing (WNS −0,07 ns).

**3. Prueba en Matlab**, desde `matlab/`: ajustar el puerto en `coprocessortesting.m` y correrlo.
Se espera `readA_diff = readB_diff = dot_diff = 0` y `|euc_diff| <= 0.5` (eucDist se redondea al entero).
Prueba completa (204 pares de vectores, ~3 min): `pruebas_repetidas('<puerto>', 200)`.
Display: resultado en decimal; con más de 8 dígitos alterna los primeros (con H) y los últimos 8.

**4. Latencia con ILA**: `implementar.tcl` con salida `build/ila` y `ila` como último argumento; luego
`vivado -mode batch -source scripts/medir_ila.tcl -tclargs build/ila` y, al ver "ILA armado", correr `coprocessortesting.m`.

## Diseño final

- `ARRAY_PARTITION cyclic factor=64` y `UNROLL` de 128: 128 elementos por ciclo, 2 lecturas por banco. Con 256 no alcanzan las DSP y la latencia en tiempo empeora.
- `PIPELINE II=1`: una iteración por ciclo. Vitis ya lo lograba sin el pragma, que solo lo deja explícito.
- Período objetivo de 10 ns: la menor latencia en tiempo tras implementar.
- 160 MHz, WNS +0,12 ns.

| | eucDist | dotProd |
|---|---|---|
| Latencia (ILA, `ap_start` a `ap_done`) | 25 ciclos, 156 ns | 17 ciclos, 106 ns |
| Throughput, 160 MHz / (latencia + 1) | 6,2 Mop/s | 8,9 Mop/s |

Sistema (post-implementación): 6707 LUT, 3942 FF, 128 DSP, 0 BRAM. Core: 6444, 3549, 128, 0.

El repositorio incluye solo las fuentes del diseño final.
