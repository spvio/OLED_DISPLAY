# ZedBoard UG table 13. J18 VADJ must match LVCMOS18.
set_property PACKAGE_PIN F22 [get_ports {sw[0]}]
set_property PACKAGE_PIN G22 [get_ports {sw[1]}]
set_property PACKAGE_PIN H22 [get_ports {sw[2]}]
set_property PACKAGE_PIN F21 [get_ports {sw[3]}]
set_property PACKAGE_PIN H19 [get_ports {sw[4]}]
set_property PACKAGE_PIN H18 [get_ports {sw[5]}]
set_property PACKAGE_PIN H17 [get_ports {sw[6]}]
set_property PACKAGE_PIN M15 [get_ports {sw[7]}]
set_property IOSTANDARD LVCMOS18 [get_ports {sw[*]}]
# Active-high left pushbutton, ZedBoard UG table 12.
set_property -dict {PACKAGE_PIN N15 IOSTANDARD LVCMOS18} [get_ports btnl]
set_property -dict {PACKAGE_PIN R18 IOSTANDARD LVCMOS18} [get_ports btnr]
