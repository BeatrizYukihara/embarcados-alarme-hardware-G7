# poe o leitor rfid (bibli_cartao) no block design: cartao/chaveiro desarma a central
# uso: abra o projeto no vivado 2018.2, Tools > Run Tcl Script... e escolha este arquivo
# precisa ter rodado antes o integrar_uart_app.tcl (central_0 no bd)
set aqui [file dirname [file normalize [info script]]]
set lib [file normalize "$aqui/../../bibliotecas/bibli_cartao/src/rfid_lib"]

# 1. fontes (a bibli_cartao entra como codigo, o top de demonstracao dela nao e usado)
set fontes {}
foreach f {btn_debounce.vhd spi_rc522.vhd mfrc522_uid_reader.vhd uid_alarm_guard.vhd rfid_alarm_disarm.vhd} {
  lappend fontes "$lib/$f"
}
lappend fontes "$aqui/vhdl/desarme_cartao.vhd"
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
connect_bd_net [get_bd_ports btn_cad_cartao] [get_bd_pins cartao_0/btn_cartao]
connect_bd_net [get_bd_ports btn_cad_chaveiro] [get_bd_pins cartao_0/btn_chaveiro]
connect_bd_net [get_bd_ports rc522_miso] [get_bd_pins cartao_0/rc522_miso]
foreach p {rc522_cs_n rc522_sck rc522_mosi rc522_rst_n} {
  connect_bd_net [get_bd_pins cartao_0/$p] [get_bd_ports $p]
}

regenerate_bd_layout
validate_bd_design
save_bd_design

# 5. wrapper e pinos (so quando o projeto usa uma copia do pinos.xdc)
make_wrapper -files [get_files Projeto_SE.bd] -top -force
set xdc [lindex [get_files -quiet -of_objects [get_filesets constrs_1] *pinos.xdc] 0]
if {$xdc ne "" && [file normalize $xdc] ne [file normalize "$aqui/pinos.xdc"]} {
  file copy -force "$aqui/pinos.xdc" $xdc
  puts "pinos.xdc substituido"
}
puts "pronto: rode Generate Bitstream"
