# In a fresh Vivado Tcl console: source {C:/path/to/OLED_DISPLAY/vivado_oled.tcl}
# Batch: vivado -mode batch -source vivado_oled.tcl
if {[current_project -quiet] ne ""} {
    error "Close the current Vivado project before building the OLED test."
}

set root [file dirname [file normalize [info script]]]
set rtl [file join $root SPI_CONTROLLER]
set build [file join $root build oled_test]
set project [file join $build oled_test.xpr]

if {[file exists $project]} {
    open_project $project
} else {
    create_project oled_test $build -part xc7z020clg484-1
    add_files -norecurse [list [file join $rtl spi_init.sv] \
        [file join $rtl spi_master.sv] [file join $rtl spi_top.sv] \
        [file join $root vivado oled_test.sv]]
    add_files -fileset constrs_1 -norecurse [file join $root vivado zedboard_oled.xdc]
    set_property top oled_test [get_filesets sources_1]
}

update_compile_order -fileset sources_1
reset_run synth_1
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
set impl [get_runs impl_1]
set bitfile [file join [get_property DIRECTORY $impl] oled_test.bit]
if {[get_property PROGRESS $impl] ne "100%" || ![file exists $bitfile]} {
    error "OLED build failed: [get_property STATUS $impl]. Check synth_1 and impl_1 logs in $build."
}
puts "In Hardware Manager, program the ZedBoard with $bitfile"
puts "Expect LD0 and the entire OLED to light up."
