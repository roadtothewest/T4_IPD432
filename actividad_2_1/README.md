# Actividad 2.1

Exploración de `UNROLL` (U) y `ARRAY_PARTITION` block (P) sobre `fuentes/sum_vector.cpp`,
U, P ∈ {1, 8, 16, 32}, xc7a100tcsg324-1, opciones por defecto. Ruta sin espacios.

```
source <Xilinx>/2025.2/Vitis/settings64.sh
source <Xilinx>/2025.2/Vivado/settings64.sh

scripts/sintetizar_2_1.sh <ws>                      # Tabla I: síntesis C de las 16 (10 ns)
scripts/sintetizar_2_1.sh <ws> 32:32:5 32:32:15 32:32:30   # Tabla III (U:P:T, T en ns)
vivado -mode batch -source scripts/vivado_2_1.tcl -tclargs <ws> <salida> 1:1 8:1 8:32 16:1 16:32 32:1 32:32   # Tabla II (~8 min)
vivado -source scripts/elaborar_2_1.tcl -tclargs <ws> 8:8                          # Elaborated Design (GUI)
vivado -mode tcl -source scripts/esquematicos_2_1.tcl -tclargs <ws> <salida> 8:8   # esquemático a PDF
```

Variante `cyclic` (Sección III-B): cambiar `type=block` por `type=cyclic` en `sum_vector.cpp` y sintetizar en otro `<ws>`.
