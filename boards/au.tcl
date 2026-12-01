# Run in a new Vivado batch process with the output directory as the working directory.
set root [file normalize [lindex $argv 0]]
set part [lindex $argv 1]
set mode [lindex $argv 2]
if {![llength [get_parts -quiet $part]]} { error "Install device support or correct the selected part: $part" }
set synth_options [list -top top -part $part]
if {$mode == 4} {
    set sources {vendor/picorv32.v rtl/uart_tx.v rtl/fabric.v rtl/soc.v rtl/button.v rtl/io_display.v rtl/io_lab.v boards/release_reset.v boards/au_io.v}
} else {
    set sources {vendor/picorv32.v rtl/tick.v rtl/capture4.v rtl/scope_beacon.v rtl/uart_tx.v rtl/fabric.v rtl/soc.v rtl/demo.v boards/release_reset.v boards/au.v}
    lappend synth_options -generic MODE=$mode
}
foreach f $sources {
    read_verilog [file join $root $f]
}
read_xdc [file join $root boards au.xdc]
if {$mode == 4} {read_xdc [file join $root boards au_io.xdc]}
synth_design {*}$synth_options
opt_design
place_design
route_design
report_utilization -file utilization.rpt
report_clocks -file clocks.rpt
check_timing -verbose -file check_timing.rpt
report_timing_summary -report_unconstrained -file timing.rpt
report_drc -file drc.rpt
set setup_path [get_timing_paths -delay_type max -max_paths 1]
set hold_path [get_timing_paths -delay_type min -max_paths 1]
foreach path [list $setup_path $hold_path] {
    if {![llength $path]} {error "No timed path found; examine clocks.rpt"}
    if {[get_property SLACK $path] < 0} {error "Timing failure; examine timing.rpt"}
}
write_checkpoint -force routed.dcp
write_bitstream -force -bin_file design.bit
