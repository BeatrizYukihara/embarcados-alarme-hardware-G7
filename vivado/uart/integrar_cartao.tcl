# poe o leitor rfid (bibli_cartao) no block design: cartao/chaveiro desarma a central
# uso: abra o projeto no vivado 2018.2, Tools > Run Tcl Script... e escolha este arquivo
# precisa ter rodado antes o integrar_uart_app.tcl (central_0 no bd)
set g7_uart [file dirname [file normalize [info script]]]
# chamado pelo criar_projeto.tcl: usa a pasta que ele achou
if {[info exists ::g7_vivado]} { set g7_uart [file join $::g7_vivado uart] }
if {![file exists [file join $g7_uart vhdl desarme_cartao.vhd]]} {
  error "nao achei vhdl/desarme_cartao.vhd em $g7_uart: rode o tcl que esta em vivado/uart do repositorio"
}
set lib [file normalize "$g7_uart/../../bibliotecas/bibli_cartao/src/rfid_lib"]

# 1. fontes (a bibli_cartao entra como codigo, o top de demonstracao dela nao e usado)
set fontes {}
foreach f {btn_debounce.vhd spi_rc522.vhd mfrc522_uid_reader.vhd uid_alarm_guard.vhd rfid_alarm_disarm.vhd} {
  lappend fontes "$lib/$f"
}
lappend fontes "$g7_uart/vhdl/desarme_cartao.vhd"
foreach f $fontes {
  set nome [file tail $f]
  set ja 0
  foreach v [get_files -quiet -of_objects [get_filesets sources_1]] {
    if {[file tail $v] ne $nome} continue
    if {[file normalize $v] eq [file normalize $f]} { set ja 1 } else { remove_files -fileset sources_1 [list $v] }
  }
  if {!$ja} { add_files -fileset sources_1 -norecurse [list $f] }
}
update_compile_order -fileset sources_1

open_bd_design [get_files Projeto_SE.bd]

# estrobo e cerca agora sao a mesma saida (cm_estrobo): tira a porta cm_cerca
if {[get_bd_ports -quiet cm_cerca] ne ""} {
  set n [get_bd_nets -quiet -of_objects [get_bd_ports cm_cerca]]
  if {$n ne ""} { delete_bd_objs $n }
  delete_bd_objs [get_bd_ports cm_cerca]
}
# a central perdeu o pino CM_CERCA: atualiza o bloco
set ip_central [get_ips -quiet Projeto_SE_central_0_*]
if {$ip_central ne ""} { catch { update_module_reference $ip_central } }

# 2. bloco novo
if {[get_bd_cells -quiet cartao_0] ne ""} { delete_bd_objs [get_bd_cells cartao_0] }
set sobras [get_bd_nets -quiet {cartao_0_*}]
if {$sobras ne ""} { delete_bd_objs $sobras }
create_bd_cell -type module -reference desarme_cartao cartao_0

# 3. portas
foreach p {rc522_miso btn_cad_cartao btn_cad_chaveiro} {
  if {[get_bd_ports -quiet $p] eq ""} { create_bd_port -dir I $p }
}
foreach p {rc522_cs_n rc522_sck rc522_mosi rc522_rst_n} {
  if {[get_bd_ports -quiet $p] eq ""} { create_bd_port -dir O $p }
}

# 4. ligacoes
# BTN_DESARME da central estava na constante 0: passa a receber o pulso do cartao
set n [get_bd_nets -quiet -of_objects [get_bd_pins central_0/BTN_DESARME]]
if {$n ne ""} { disconnect_bd_net $n [get_bd_pins central_0/BTN_DESARME] }

connect_bd_net [get_bd_ports clk] [get_bd_pins cartao_0/clk]
connect_bd_net [get_bd_ports reset_geral] [get_bd_pins cartao_0/rst]
connect_bd_net [get_bd_pins cartao_0/pulso_desarme] [get_bd_pins central_0/BTN_DESARME]
# pontos do display: central -> cartao_0 -> display_dp
set n [get_bd_nets -quiet -of_objects [get_bd_pins central_0/dp]]
if {$n ne ""} { delete_bd_objs $n }
connect_bd_net [get_bd_pins central_0/dp] [get_bd_pins cartao_0/dp_in]
connect_bd_net [get_bd_pins cartao_0/dp_out] [get_bd_ports display_dp]
connect_bd_net [get_bd_pins central_0/an] [get_bd_pins cartao_0/an_in]
connect_bd_net [get_bd_ports btn_cad_cartao] [get_bd_pins cartao_0/btn_cartao]
connect_bd_net [get_bd_ports btn_cad_chaveiro] [get_bd_pins cartao_0/btn_chaveiro]
connect_bd_net [get_bd_ports rc522_miso] [get_bd_pins cartao_0/rc522_miso]
foreach p {rc522_cs_n rc522_sck rc522_mosi rc522_rst_n} {
  connect_bd_net [get_bd_pins cartao_0/$p] [get_bd_ports $p]
}

regenerate_bd_layout
validate_bd_design
save_bd_design

# 5. wrapper e pinos
make_wrapper -files [get_files Projeto_SE.bd] -top -force
# usa o pinos.xdc da pasta deste script (vivado/uart/pinos.xdc)
set xdc_repo [file normalize [file join $g7_uart pinos.xdc]]
if {![file exists $xdc_repo]} {
  error "nao achei $xdc_repo: rode este tcl de dentro da pasta vivado/uart do repositorio"
}
set xdc_proj ""
foreach f [get_files -quiet -of_objects [get_filesets constrs_1]] {
  if {[string tolower [file tail $f]] eq "pinos.xdc"} { set xdc_proj $f }
}
if {$xdc_proj eq ""} {
  add_files -fileset constrs_1 -norecurse [list $xdc_repo]
  puts "pinos.xdc adicionado: $xdc_repo"
} elseif {[string tolower [file normalize $xdc_proj]] ne [string tolower $xdc_repo]} {
  # projeto usa uma copia: atualiza a copia
  file copy -force $xdc_repo $xdc_proj
  puts "pinos.xdc atualizado: $xdc_proj"
} else {
  puts "pinos.xdc ja e o do repositorio"
}
puts "pronto: rode Generate Bitstream"
