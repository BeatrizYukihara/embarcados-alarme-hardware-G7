# recria o projeto no vivado 2018.2
# no vivado: Tools > Run Tcl Script > criar_projeto.tcl
# o projeto e criado em build/ na raiz do repositorio

# nome proprio: scripts internos do vivado mudam a variavel global "dir"
set g7_vivado [file dirname [file normalize [info script]]]

create_project Projeto_SE $g7_vivado/../build/Projeto_SE -part xc7a35tcpg236-1 -force
set_property target_language VHDL [current_project]
set_property ip_repo_paths $g7_vivado/../bibliotecas [current_project]
update_ip_catalog

# central, junção das zonas e uart com a esp (module reference no bd)
foreach f {uart_rx.vhd uart_tx.vhd esp_link2.vhd display_central.vhd central_alarme.vhd juncao_zonas.vhd} {
  add_files -norecurse [list $g7_vivado/uart/vhdl/$f]
}
update_compile_order -fileset sources_1

source $g7_vivado/Projeto_SE_bd.tcl
validate_bd_design
save_bd_design

# leitor rfid (cartao/chaveiro desarma a central)
source $g7_vivado/uart/integrar_cartao.tcl

set wrapper [make_wrapper -files [get_files Projeto_SE.bd] -top -force]
add_files -norecurse $wrapper
set_property top Projeto_SE_wrapper [current_fileset]

# o pinos.xdc (vivado/uart) entra pelo integrar_cartao.tcl
