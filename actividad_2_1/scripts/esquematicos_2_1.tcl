# esquematicos_2_1.tcl - Exporta a PDF el esquemático del Elaborated Design de varias configuraciones.
#
# Uso:   vivado -mode tcl -source scripts/esquematicos_2_1.tcl -tclargs <workspace> <salida> U:P ...
#   ej.: vivado -mode tcl -source scripts/esquematicos_2_1.tcl -tclargs ../../vitis_ws ../../esquematicos 1:1 8:8
#
# Abre la GUI (write_schematic la necesita), escribe <salida>/u<U>_p<P>.pdf y se cierra solo.

set ws  [file normalize [lindex $argv 0]]
set out [file normalize [lindex $argv 1]]
file mkdir $out
start_gui

foreach cfg [lrange $argv 2 end] {
    lassign [split $cfg :] U P
    create_project -in_memory -part xc7a100tcsg324-1
    read_verilog [glob $ws/u${U}_p${P}/sum_vector_elements/hls/syn/verilog/*.v]
    synth_design -rtl -top sum_vector_elements -name elab_u${U}_p${P}
    show_schematic [concat [get_cells] [get_ports]]
    write_schematic -format pdf -orientation landscape -force $out/u${U}_p${P}.pdf
    close_project
}
exit
