# recria o projeto no vivado 2018.2
# no vivado: Tools > Run Tcl Script > criar_projeto.tcl
# o projeto e criado em build/ na raiz do repositorio

set dir [file dirname [file normalize [info script]]]

create_project Projeto_SE $dir/../build/Projeto_SE -part xc7a35tcpg236-1 -force
set_property target_language VHDL [current_project]
set_property ip_repo_paths $dir/../bibliotecas [current_project]
update_ip_catalog

source $dir/Projeto_SE_bd.tcl

set wrapper [make_wrapper -files [get_files Projeto_SE.bd] -top]
add_files -norecurse $wrapper
set_property top Projeto_SE_wrapper [current_fileset]

add_files -fileset constrs_1 -norecurse $dir/pinos.xdc
