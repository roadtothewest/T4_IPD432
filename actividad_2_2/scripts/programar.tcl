# programar.tcl - Programa la Nexys4 DDR por JTAG (configuracion volatil).
# vivado -mode batch -source scripts/programar.tcl -tclargs <archivo .bit>
open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices xc7a100t_*] 0]
current_hw_device $dev
set_property PROGRAM.FILE [file normalize [lindex $argv 0]] $dev
program_hw_devices $dev
puts "Programado: $dev"
close_hw_manager
