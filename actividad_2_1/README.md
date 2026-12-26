# Actividad 2.1

Exploración de `UNROLL` (U) y `ARRAY_PARTITION` block (P) sobre `fuentes/sum_vector.cpp`,
U, P ∈ {1, 8, 16, 32}, xc7a100tcsg324-1, opciones por defecto. Vitis y Vivado 2025.2. Ruta sin espacios.

## En Vitis y Vivado

1. En un workspace `<ws>`, crear un componente HLS por configuración, llamado `u<U>_p<P>` (por ejemplo, `u8_p8`): fuente `fuentes/sum_vector.cpp`, top `sum_vector_elements`, part `xc7a100tcsg324-1`, reloj de 10 ns y flujo Vivado IP.
2. Poner los factores en los CFLAGS de síntesis (`syn.cflags`): `-DU_F=8 -DP_F=8`.
3. C Synthesis > Run: latencia, II, FF y LUT estimados. Para ver el efecto del reloj, repetir (32,32) con 5, 15 y 30 ns.
4. Con `settings64.sh` (o `.bat`) de Vivado cargado, desde esta carpeta:

```
vivado -mode batch -source scripts/vivado_2_1.tcl -tclargs <ws> <salida> 8:8      # síntesis e implementación (~1 min por configuración)
vivado -source scripts/elaborar_2_1.tcl -tclargs <ws> 8:8                         # Elaborated Design
vivado -mode tcl -source scripts/esquematicos_2_1.tcl -tclargs <ws> <salida> 8:8  # esquemático a PDF
```

Los tres reciben U:P; el primero y el último aceptan varias, por ejemplo `1:1 8:1 8:32 16:1 16:32 32:1 32:32`.
Variante `cyclic`: cambiar `type=block` por `type=cyclic` en `sum_vector.cpp` y usar otro `<ws>`.

## Todas las síntesis de una vez (bash)

Con `settings64.sh` de Vitis cargado. Crea los mismos componentes del paso 1:

```
scripts/sintetizar_2_1.sh <ws>                             # las 16 a 10 ns
scripts/sintetizar_2_1.sh <ws> 32:32:5 32:32:15 32:32:30   # U:P:T, T en ns
```
