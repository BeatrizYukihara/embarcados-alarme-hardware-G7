# troca a Zona_Geral pela central_alarme, o esp_link pelo esp_link2 e liga teste/deg/botoes
# uso: abra o project_1 no vivado 2018.2, Tools > Run Tcl Script... e escolha este arquivo
# (a pasta vhdl/ e o pinos.xdc ficam ao lado da pasta vivado/)
set aqui [file dirname [file normalize [info script]]]
set vhdl [file normalize "$aqui/vhdl"]

# 1. fontes novas (viram "module reference" no block design)
set fontes {}
foreach f {uart_rx.vhd uart_tx.vhd esp_link2.vhd display_central.vhd central_alarme.vhd juncao_zonas.vhd} {
  lappend fontes "$vhdl/$f"
}
# pode rodar de novo: tira copias antigas com o mesmo nome (ex.: central_alarme do integracao_esp32)
# (caminhos com espaco: compara nome a nome, sem usar o caminho como filtro)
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

# 2. tira o que sai
set velhos [get_bd_cells -quiet {Zona_Geral_0 esp_link_0 xlconcat_0 xlconcat_1}]
if {$velhos ne ""} { delete_bd_objs $velhos }
set redes [get_bd_nets -quiet {Zona_Geral_0_alarme Zona_Geral_0_disparo Zona_Geral_0_dtemp
  Zona_Geral_0_stemp central_1 seg_1 tempo_zona_geral_1 remoto_1 esp_link_0_seg_ef
  esp_link_0_esp_en_pin esp_link_0_esp_tx_pin esp_rx_pin_1 k_diag_ok_um_dout k_motivo_zero_dout
  xlconcat_0_dout xlconcat_1_dout esp_link_0_central_ef}]
if {$redes ne ""} { delete_bd_objs $redes }
if {[get_bd_ports -quiet central] ne ""} { delete_bd_objs [get_bd_ports central] }
# ARM_ACEITO e RECONHECE_DEG deixam de ser constante 1 (DIAGNOSTICO_OK continua 1)
proc solta {rede p} {
  set n [get_bd_nets -quiet -of_objects [get_bd_pins $p]]
  if {$n ne "" && [get_property NAME $n] eq $rede} { disconnect_bd_net /$rede [get_bd_pins $p] }
}
foreach z {0 1 2 3} {
  solta xlconstant_0_dout MEF_zonas_$z/ARM_ACEITO
  solta xlconstant_0_dout MEF_zonas_$z/RECONHECE_DEG
  foreach p {MODO_TESTE INJECAO_R INJECAO_U INJECAO_F} { solta k_zero_dout MEF_zonas_$z/$p }
}

# 3. blocos novos
foreach {ref nome} {central_alarme central_0 esp_link2 esp_link2_0 juncao_zonas juncao_0} {
  # recria o bloco do zero; as ligacoes sao refeitas abaixo
  if {[get_bd_cells -quiet $nome] ne ""} { delete_bd_objs [get_bd_cells $nome] }
  create_bd_cell -type module -reference $ref $nome
}

# sobras de execucoes anteriores (redes sem origem) atrapalham as ligacoes: apaga
set sobras [get_bd_nets -quiet {central_0_* esp_link2_0_* juncao_0_* esp_link_0_*}]
if {$sobras ne ""} { delete_bd_objs $sobras }

# 4. portas novas
foreach p {botao_desarme_casa reconhece_deg modo_teste injeta_r injeta_u injeta_f} {
  if {[get_bd_ports -quiet $p] eq ""} { create_bd_port -dir I $p }
}
if {[get_bd_ports -quiet display_seg] eq ""} { create_bd_port -dir O -from 6 -to 0 display_seg }
if {[get_bd_ports -quiet display_an] eq ""} { create_bd_port -dir O -from 3 -to 0 display_an }
foreach p {display_dp cm_cerca cm_estrobo} {
  if {[get_bd_ports -quiet $p] eq ""} { create_bd_port -dir O $p }
}

# 5. ligacoes
# liga a origem a cada destino; se um dos dois ja esta numa rede, a rede so cresce
proc liga {a args} {
  foreach t $args {
    set na [get_bd_nets -quiet -of_objects $a]
    set nt [get_bd_nets -quiet -of_objects $t]
    if {$na ne "" && $nt ne ""} {
      if {$na ne $nt} { error "[get_property NAME $t] ja esta ligado em outra rede ($nt)" }
      continue
    }
    connect_bd_net $a $t
  }
}
proc pin {n} { return [get_bd_pins $n] }
proc porta {n} { return [get_bd_ports $n] }

foreach c {central_0 esp_link2_0} {
  liga [porta clk] [pin $c/clk]
  liga [porta reset_geral] [pin $c/rst]
}

# central
liga [porta seg] [pin central_0/SW_ARME]
# BTNR e BTNL sao do cartao e do chaveiro: entrada de botao da placa fica em 0
liga [pin k_zero/dout] [pin central_0/BTN_DESARME]
liga [porta botao_desarme_casa] [pin central_0/BTN_DESARME_N]
liga [porta tempo_zona_geral] [pin central_0/SEL_ATRASO]
liga [pin esp_link2_0/ped_armar] [pin central_0/PED_ARMAR]
liga [pin esp_link2_0/ped_desarmar] [pin central_0/PED_DESARMAR]
liga [pin esp_link2_0/esp_indisp] [pin central_0/ESP_INDISP]
liga [pin juncao_0/al_central] [pin central_0/AL_Z]
liga [pin central_0/CENTRAL_ARMADA] [porta alarme] \
  [pin MEF_zonas_0/CENTRAL] [pin MEF_zonas_1/CENTRAL] [pin MEF_zonas_2/CENTRAL] [pin MEF_zonas_3/CENTRAL] \
  [pin MEF_zonas_0/ARM_ACEITO] [pin MEF_zonas_1/ARM_ACEITO] \
  [pin MEF_zonas_2/ARM_ACEITO] [pin MEF_zonas_3/ARM_ACEITO]
liga [pin central_0/SIRENE] [pin esp_link2_0/sirene_in] [pin jingle_alarm_0/alarme] [porta disparo]
liga [pin central_0/CENTRAL_EST] [pin esp_link2_0/central_est]
liga [pin central_0/ORIGEM] [pin esp_link2_0/origem]
liga [pin central_0/ATRASO_S] [pin esp_link2_0/atraso_s]
liga [pin central_0/LED_ARMANDO] [porta dtemp]
liga [pin central_0/CM_CERCA] [porta cm_cerca]
liga [pin central_0/CM_ESTROBO] [porta cm_estrobo]
liga [pin central_0/seg] [porta display_seg]
liga [pin central_0/dp] [porta display_dp]
liga [pin central_0/an] [porta display_an]

# zonas -> juncao
foreach z {0 1 2 3} {
  set n [expr {$z + 1}]
  liga [pin MEF_zonas_$z/SAIDA_ALARME] [pin juncao_0/alarme_$n]
  liga [pin MEF_zonas_$z/SAIDA_DEGRADACAO] [pin juncao_0/deg_$n]
  liga [pin MEF_zonas_$z/SAIDA_MODO_TESTE] [pin juncao_0/teste_$n]
  liga [pin MEF_zonas_$z/SAIDA_ESTADO] [pin juncao_0/estado_$n]
}
liga [porta reconhece_deg] [pin MEF_zonas_0/RECONHECE_DEG] [pin MEF_zonas_1/RECONHECE_DEG] \
  [pin MEF_zonas_2/RECONHECE_DEG] [pin MEF_zonas_3/RECONHECE_DEG]
foreach {p q} {modo_teste MODO_TESTE injeta_r INJECAO_R injeta_u INJECAO_U injeta_f INJECAO_F} {
  liga [porta $p] [pin MEF_zonas_0/$q] [pin MEF_zonas_1/$q] [pin MEF_zonas_2/$q] [pin MEF_zonas_3/$q]
}

# esp_link2
liga [pin juncao_0/al_z] [pin esp_link2_0/al_z]
liga [pin juncao_0/deg_z] [pin esp_link2_0/deg_z]
liga [pin juncao_0/teste_z] [pin esp_link2_0/teste_z]
liga [pin juncao_0/estado_z] [pin esp_link2_0/estado_z]
liga [pin xlconcat_2/dout] [pin esp_link2_0/f_z]
liga [pin xlconcat_3/dout] [pin esp_link2_0/sens_in]
liga [pin xlconcat_4/dout] [pin esp_link2_0/hab_in]
liga [pin k_motivo_zero/dout] [pin esp_link2_0/motivo_z]
liga [pin k_diag_ok_um/dout] [pin esp_link2_0/diag_ok_z]
liga [porta remoto] [pin esp_link2_0/remoto_in]
liga [pin esp_link2_0/hab_ef] [pin slice_hab_0/Din] [pin slice_hab_1/Din] [pin slice_hab_2/Din] [pin slice_hab_3/Din]
liga [pin esp_link2_0/link_ok] [porta stemp]
liga [porta esp_rx_pin] [pin esp_link2_0/esp_rx_pin]
liga [pin esp_link2_0/esp_tx_pin] [porta esp_tx_pin]
liga [pin esp_link2_0/esp_en_pin] [porta esp_en_pin]

regenerate_bd_layout
validate_bd_design
save_bd_design

# 6. wrapper e pinos
make_wrapper -files [get_files Projeto_SE.bd] -top -force
set xdc [get_files -quiet -of_objects [get_filesets constrs_1] *pinos.xdc]
if {$xdc ne ""} {
  file copy -force "$aqui/pinos.xdc" [lindex $xdc 0]
  puts "pinos.xdc substituido"
}
puts "pronto: rode Generate Bitstream"
