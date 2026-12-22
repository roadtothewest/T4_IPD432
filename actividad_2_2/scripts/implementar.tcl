# implementar.tcl - Crea el proyecto, sintetiza, implementa y genera el bitstream del sistema.
# vivado -mode batch -source scripts/implementar.tcl -tclargs <verilog del core> <salida> <MHz> [ila]
#   ila: agrega un ILA sobre el protocolo del core, para medir su latencia en la placa.
lassign $argv vdir out mhz ila
set aqui [file dirname [file normalize [info script]]]/..
set vdir [file normalize $vdir]
set out  [file normalize $out]
create_project -force coproc $out/proyecto -part xc7a100tcsg324-1
add_files [concat [glob $aqui/rtl/*.sv] [glob $aqui/rtl/tareas_anteriores/*.sv] [glob $aqui/rtl/tareas_anteriores/*.v] [glob $vdir/*.v]]
foreach f [glob -nocomplain $vdir/*.dat] { add_files $f }
add_files -fileset constrs_1 $aqui/constrs/coprocessor.xdc
set_property top coprocessor_top [current_fileset]

create_ip -name clk_wiz -vendor xilinx.com -library ip -module_name clk_wiz_0
set_property -dict [list CONFIG.PRIM_IN_FREQ 100.000 CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $mhz \
    CONFIG.USE_RESET true CONFIG.USE_LOCKED true] [get_ips clk_wiz_0]
# Frecuencia obtenida con los divisores del MMCM que eligio el IP: 100 MHz * M / (D * O)
foreach {v prop} {M MMCM_CLKFBOUT_MULT_F D MMCM_DIVCLK_DIVIDE O MMCM_CLKOUT0_DIVIDE_F} {
    set $v [get_property CONFIG.$prop [get_ips clk_wiz_0]]
}
set real [expr {100.0 * $M / ($D * $O)}]
puts "Frecuencia de clk_out1: $real MHz"
set_property generic "CLK_FREQ_HZ=[expr {round($real * 1e6)}]" [current_fileset]
if {$ila eq "ila"} { set_property verilog_define {ILA} [current_fileset] }

launch_runs synth_1 -jobs 4
wait_on_run synth_1

if {$ila eq "ila"} {
    open_run synth_1
    set c _COPROC/_CORE_IF
    create_debug_core u_ila ila
    set_property -dict {C_DATA_DEPTH 1024 C_TRIGIN_EN false C_TRIGOUT_EN false C_INPUT_PIPE_STAGES 1} [get_debug_cores u_ila]
    set_property port_width 1 [get_debug_ports u_ila/clk]
    connect_debug_port u_ila/clk [get_nets -of [get_pins $c/ap_start_reg/C]]
    set k 0
    foreach s {ap_start ap_done op_r[*] res[*]} {
        set n [lsort -dictionary [get_nets $c/$s]]
        if {$k > 0} { create_debug_port u_ila probe }
        set_property port_width [llength $n] [get_debug_ports u_ila/probe$k]
        connect_debug_port u_ila/probe$k $n
        incr k
    }
    set f [open $out/ila.xdc w]; close $f
    add_files -fileset constrs_1 $out/ila.xdc
    set_property target_constrs_file $out/ila.xdc [current_fileset -constrset]
    save_constraints -force
    close_design
}

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
open_run impl_1
report_utilization -file $out/impl_util.rpt
report_utilization -hierarchical -hierarchical_depth 3 -file $out/impl_util_jerarquia.rpt
report_timing_summary -file $out/impl_timing.rpt
report_timing -max_paths 5 -file $out/camino.rpt
open_run synth_1 -name synth_1
report_utilization -file $out/synth_util.rpt
report_utilization -hierarchical -hierarchical_depth 3 -file $out/synth_util_jerarquia.rpt
file copy -force $out/proyecto/coproc.runs/impl_1/coprocessor_top.bit $out/coprocessor_top.bit
if {$ila eq "ila"} { file copy -force $out/proyecto/coproc.runs/impl_1/coprocessor_top.ltx $out/coprocessor_top.ltx }
puts "WNS: [get_property STATS.WNS [get_runs impl_1]] ns   Sintesis: [get_property STATS.ELAPSED [get_runs synth_1]]   Implementacion: [get_property STATS.ELAPSED [get_runs impl_1]]"
