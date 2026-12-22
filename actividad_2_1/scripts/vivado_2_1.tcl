# vivado_2_1.tcl - Síntesis e implementación en Vivado del RTL generado por Vitis (actividad 2.1).
#
# Uso:   vivado -mode batch -source scripts/vivado_2_1.tcl -tclargs <workspace> <salida> U:P ...
#   ej.: vivado -mode batch -source scripts/vivado_2_1.tcl -tclargs ~/IPD432/T4/vitis_ws vivado_2_1 8:32
#
# Por cada configuración lee el Verilog de <workspace>/u<U>_p<P>/sum_vector_elements/hls/syn/verilog,
# fija un reloj de 10 ns en ap_clk y corre el flujo por defecto del modo proyecto
# (synth, opt, place, phys_opt, route). La síntesis es out-of-context: el core no tiene pines
# asignados, porque con P >= 8 sus puertos ap_memory superan las 210 E/S del encapsulado.
# Deja en <salida>/u<U>_p<P>/ los reportes de utilización y timing de síntesis e implementación.

set part xc7a100tcsg324-1
set ws   [file normalize [lindex $argv 0]]
set out  [file normalize [lindex $argv 1]]

foreach cfg [lrange $argv 2 end] {
    lassign [split $cfg :] U P
    set dir $out/u${U}_p${P}
    file mkdir $dir

    # Restricción de reloj: igual al período usado en la síntesis de C.
    set xdc $dir/reloj.xdc
    set f [open $xdc w]
    puts $f {create_clock -period 10.000 -name ap_clk [get_ports ap_clk]}
    close $f

    read_verilog [glob $ws/u${U}_p${P}/sum_vector_elements/hls/syn/verilog/*.v]
    read_xdc -mode out_of_context $xdc

    synth_design -top sum_vector_elements -part $part -mode out_of_context
    report_utilization     -file $dir/synth_util.rpt
    report_timing_summary  -file $dir/synth_timing.rpt

    opt_design
    place_design
    phys_opt_design
    route_design
    report_utilization     -file $dir/impl_util.rpt
    report_timing_summary  -file $dir/impl_timing.rpt

    close_project          ;# limpia el diseño en memoria antes de la siguiente configuración
}
