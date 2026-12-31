# Default: MAC debug frame. For the original all-on test, set oled_test_mode all_on
# before sourcing this script, or pass -tclargs all_on in batch mode.
if {[current_project -quiet] ne ""} {
    error "Close the current Vivado project before building the OLED test."
}

set root [file dirname [file normalize [info script]]]
set rtl [file join $root SPI_CONTROLLER]
set sources [list [file join $rtl spi_init.sv] [file join $rtl spi_master.sv] \
    [file join $rtl spi_top.sv]]
set mode frame
if {[info exists ::oled_test_mode]} {
    set mode $::oled_test_mode
} elseif {[info exists argv] && [llength $argv]} {
    set mode [lindex $argv 0]
}
switch -- $mode {
    capture { set top zedboard_capture }
    frame  { set top oled_frame_test }
    all_on { set top oled_test }
    default { error "Choose capture, frame or all_on for oled_test_mode." }
}
set build [file join $root build ${top}_display_top]
set project [file join $build $top.xpr]
set ram [file join $root oled_ram]
lappend sources [file join $root vivado $top.sv] [file join $root display_top.sv] \
    [file join $root display_controller display.controller.sv] \
    [file join $root REGISTERS io_registers.sv] [file join $root REGISTERS metadata_registers.sv] \
    [file join $rtl send.sv] [file join $root decoder decoder.sv]

set input_file [file join $ram mem display.mem]
if {![file exists $input_file]} {
    set input_file [file join $ram mem mac_debug]
}
puts "OLED frame source: $input_file"
set fd [open $input_file r]
set bytes [regexp -all -inline {\S+} [regsub -all {//[^\n]*} [read $fd] ""]]
close $fd
# The optional end marker is outside the 512-byte frame.
if {[llength $bytes] == 513 && [string equal -nocase [lindex $bytes end] FF]} {
    set bytes [lrange $bytes 0 511]
}
if {[llength $bytes] != 512} { error "Expected 512 bytes in $input_file" }
foreach byte $bytes {
    if {![regexp {^[[:xdigit:]]{2}$} $byte]} { error "Invalid byte '$byte' in $input_file" }
}
file mkdir $build
set mem [file join $build mac_debug.mem]
set fd [open $mem w]
puts $fd [join $bytes \n]
close $fd
lappend sources [file join $ram bram.sv] [file join $rtl oled_ram.sv] $mem

if {[file exists $project]} {
    open_project $project
    foreach source $sources {
        if {![llength [get_files -quiet $source]]} {
            add_files -norecurse $source
        }
    }
} else {
    create_project $top $build -part xc7z020clg484-1
    add_files -norecurse $sources
    add_files -fileset constrs_1 -norecurse [file join $root vivado zedboard_oled.xdc]
    set_property top $top [get_filesets sources_1]
}

if {$mode eq "capture"} {
    if {![llength [get_files -quiet switches.xdc]]} {
        add_files -fileset constrs_1 -norecurse [file join $root vivado switches.xdc]
    }
    set_property top $top [get_filesets sources_1]
}
update_compile_order -fileset sources_1
reset_run synth_1
launch_runs impl_1 -to_step write_bitstream -jobs 2
wait_on_run impl_1
set impl [get_runs impl_1]
set bitfile [file join [get_property DIRECTORY $impl] $top.bit]
if {[get_property PROGRESS $impl] ne "100%" || ![file exists $bitfile]} {
    error "OLED build failed: [get_property STATUS $impl]. Check synth_1 and impl_1 logs in $build."
}
puts "Bitstream: $bitfile"
if {$mode eq "capture"} {
    puts "After LD0 lights, press BTNL (N15) to capture SW7..SW0 or BTNR (R18) to erase one byte."
} elseif {$mode eq "frame"} {
    puts "Expect LD0 after the frame transfer and the template from $input_file with A at page 0, column 48."
} else {
    puts "Expect LD0 and the entire OLED to light up."
}
