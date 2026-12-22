# elaborar_2_1.tcl - Abre en la GUI de Vivado el Elaborated Design de una configuración (actividad 2.1).
#
# Uso:   vivado -source scripts/elaborar_2_1.tcl -tclargs <workspace> U:P
#   ej.: vivado -source scripts/elaborar_2_1.tcl -tclargs ~/IPD432/T4/vitis_ws 8:8
#
# Carga el Verilog generado por Vitis para esa configuración y lo elabora (synth_design -rtl).
# Luego, en la GUI: Schematic. Para ver otra configuración, cerrar Vivado y volver a correr.

set ws [file normalize [lindex $argv 0]]
lassign [split [lindex $argv 1] :] U P

create_project -in_memory -part xc7a100tcsg324-1
read_verilog [glob $ws/u${U}_p${P}/sum_vector_elements/hls/syn/verilog/*.v]
synth_design -rtl -top sum_vector_elements -name elab_u${U}_p${P}
