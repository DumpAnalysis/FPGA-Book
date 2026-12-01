set_property -dict { PACKAGE_PIN N14 IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -name osc100 -period 10.000 [get_ports clk]
set_property -dict { PACKAGE_PIN P6 IOSTANDARD LVCMOS33 } [get_ports rst_n]
set_property -dict { PACKAGE_PIN P16 IOSTANDARD LVCMOS33 } [get_ports tx]
set pins {K13 K12 L14 L13 M15 M14 M12 P14}
for {set i 0} {$i < 8} {incr i} {
    set p [get_ports [format {led[%d]} $i]]
    set_property PACKAGE_PIN [lindex $pins $i] $p
    set_property IOSTANDARD LVCMOS33 $p
}

# Configuration settings used by the Alchitry Au V2 (Labs V2 2.0.63).
set_property BITSTREAM.GENERAL.COMPRESS TRUE [current_design]
set_property BITSTREAM.CONFIG.CONFIGRATE 66 [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
set_property BITSTREAM.CONFIG.SPI_32BIT_ADDR NO [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property BITSTREAM.CONFIG.SPI_FALL_EDGE YES [current_design]
