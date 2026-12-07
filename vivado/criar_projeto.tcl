# recria o projeto no vivado 2018.2
# no vivado: Tools > Run Tcl Script > criar_projeto.tcl
# o projeto e criado em build/ na raiz do repositorio

set dir [file dirname [file normalize [info script]]]

create_project Projeto_SE $dir/../build/Projeto_SE -part xc7a35tcpg236-1 -force
set_property target_language VHDL [current_project]
set_property ip_repo_paths $dir/../bibliotecas [current_project]
update_ip_catalog

add_files -norecurse $dir/display_estado.vhd
update_compile_order -fileset sources_1

source $dir/Projeto_SE_bd.tcl

# display d/A/U
create_bd_cell -type module -reference display_estado display_estado_0
create_bd_port -dir O -from 6 -to 0 segmentos
create_bd_port -dir O -from 3 -to 0 anodos
create_bd_port -dir O ponto
connect_bd_net [get_bd_ports seg] [get_bd_pins display_estado_0/armada]
connect_bd_net [get_bd_pins Zona_Geral_0/alarme] [get_bd_pins display_estado_0/disparo]
connect_bd_net [get_bd_ports clk] [get_bd_pins display_estado_0/clk]
connect_bd_net [get_bd_pins display_estado_0/segmentos] [get_bd_ports segmentos]
connect_bd_net [get_bd_pins display_estado_0/anodos] [get_bd_ports anodos]
connect_bd_net [get_bd_pins display_estado_0/ponto] [get_bd_ports ponto]
validate_bd_design
save_bd_design

set wrapper [make_wrapper -files [get_files Projeto_SE.bd] -top]
add_files -norecurse $wrapper
set_property top Projeto_SE_wrapper [current_fileset]

add_files -fileset constrs_1 -norecurse $dir/pinos.xdc
