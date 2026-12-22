# medir_ila.tcl - Mide en la placa la latencia del core, en ciclos, para eucDist y dotProd.
# vivado -mode batch -source scripts/medir_ila.tcl -tclargs <salida de implementar.tcl con ila>
# Programa la placa, arma el ILA y espera. Cuando diga "ILA armado", correr coprocessortesting.m.
#   Disparo: ap_start = 1 con op = 6 (eucDist) o 7 (dotProd). Dos ventanas: una por operacion.
#   Latencia: ciclos entre la primera muestra con ap_start = 1 y la muestra con ap_done = 1.
set d [file normalize [lindex $argv 0]]
open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices xc7a100t_*] 0]
current_hw_device $dev
set_property PROGRAM.FILE $d/coprocessor_top.bit $dev
set_property PROBES.FILE  $d/coprocessor_top.ltx $dev
program_hw_devices $dev
refresh_hw_device $dev

set ila [lindex [get_hw_ilas] 0]
set_property CONTROL.WINDOW_COUNT 2 $ila
set_property CONTROL.DATA_DEPTH 512 $ila
set_property CONTROL.TRIGGER_POSITION 16 $ila
set_property TRIGGER_COMPARE_VALUE eq1'bR    [get_hw_probes *ap_start -of $ila]
set_property TRIGGER_COMPARE_VALUE eq4'b011X [get_hw_probes *op_r     -of $ila]
run_hw_ila $ila
puts "ILA armado: correr coprocessortesting.m"
flush stdout
wait_on_hw_ila -timeout 10 $ila
write_hw_ila_data -force -csv_file $d/ila.csv [upload_hw_ila_data $ila]
close_hw_manager

# Lee el CSV: columnas por nombre de senal; las 2 primeras lineas son encabezado
set f [open $d/ila.csv]; set lineas [split [string trim [read $f]] "\n"]; close $f
set col [split [lindex $lineas 0] ","]
foreach {v pat} {win "Sample in Window" st *ap_start* dn *ap_done* op *op_r* rs *res*} {
    set $v [lsearch -glob $col $pat]
}
set inicio -1
foreach l [lrange $lineas 2 end] {
    set c [split $l ","]
    set k [lindex $c $win]
    if {$k == 0} { set inicio -1 }
    if {$inicio < 0 && [lindex $c $st] == 1} { set inicio $k }
    if {$inicio >= 0 && [lindex $c $dn] == 1} {
        puts "LATENCIA op=[lindex $c $op]: [expr {$k - $inicio}] ciclos"
        set inicio 100000
    }
}
