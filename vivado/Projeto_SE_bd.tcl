
################################################################
# This is a generated script based on design: Projeto_SE
#
# Though there are limitations about the generated script,
# the main purpose of this utility is to make learning
# IP Integrator Tcl commands easier.
################################################################

namespace eval _tcl {
proc get_script_folder {} {
   set script_path [file normalize [info script]]
   set script_folder [file dirname $script_path]
   return $script_folder
}
}
variable script_folder
set script_folder [_tcl::get_script_folder]

################################################################
# Check if script is running in correct Vivado version.
################################################################
set scripts_vivado_version 2018.2
set current_vivado_version [version -short]

if { [string first $scripts_vivado_version $current_vivado_version] == -1 } {
   puts ""
   catch {common::send_msg_id "BD_TCL-109" "ERROR" "This script was generated using Vivado <$scripts_vivado_version> and is being run in <$current_vivado_version> of Vivado. Please run the script in Vivado <$scripts_vivado_version> then open the design in Vivado <$current_vivado_version>. Upgrade the design by running \"Tools => Report => Report IP Status...\", then run write_bd_tcl to create an updated script."}

   return 1
}

################################################################
# START
################################################################

# To test this script, run the following commands from Vivado Tcl console:
# source Projeto_SE_script.tcl


# The design that will be created by this Tcl script contains the following 
# module references:
# central_alarme, esp_link2, juncao_zonas

# Please add the sources of those modules before sourcing this Tcl script.

# If there is no project opened, this script will create a
# project, but make sure you do not have an existing project
# <./myproj/project_1.xpr> in the current working folder.

set list_projs [get_projects -quiet]
if { $list_projs eq "" } {
   create_project project_1 myproj -part xc7a35tcpg236-1
}


# CHANGE DESIGN NAME HERE
variable design_name
set design_name Projeto_SE

# If you do not already have an existing IP Integrator design open,
# you can create a design using the following command:
#    create_bd_design $design_name

# Creating design if needed
set errMsg ""
set nRet 0

set cur_design [current_bd_design -quiet]
set list_cells [get_bd_cells -quiet]

if { ${design_name} eq "" } {
   # USE CASES:
   #    1) Design_name not set

   set errMsg "Please set the variable <design_name> to a non-empty value."
   set nRet 1

} elseif { ${cur_design} ne "" && ${list_cells} eq "" } {
   # USE CASES:
   #    2): Current design opened AND is empty AND names same.
   #    3): Current design opened AND is empty AND names diff; design_name NOT in project.
   #    4): Current design opened AND is empty AND names diff; design_name exists in project.

   if { $cur_design ne $design_name } {
      common::send_msg_id "BD_TCL-001" "INFO" "Changing value of <design_name> from <$design_name> to <$cur_design> since current design is empty."
      set design_name [get_property NAME $cur_design]
   }
   common::send_msg_id "BD_TCL-002" "INFO" "Constructing design in IPI design <$cur_design>..."

} elseif { ${cur_design} ne "" && $list_cells ne "" && $cur_design eq $design_name } {
   # USE CASES:
   #    5) Current design opened AND has components AND same names.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 1
} elseif { [get_files -quiet ${design_name}.bd] ne "" } {
   # USE CASES: 
   #    6) Current opened design, has components, but diff names, design_name exists in project.
   #    7) No opened design, design_name exists in project.

   set errMsg "Design <$design_name> already exists in your project, please set the variable <design_name> to another value."
   set nRet 2

} else {
   # USE CASES:
   #    8) No opened design, design_name not in project.
   #    9) Current opened design, has components, but diff names, design_name not in project.

   common::send_msg_id "BD_TCL-003" "INFO" "Currently there is no design <$design_name> in project, so creating one..."

   create_bd_design $design_name

   common::send_msg_id "BD_TCL-004" "INFO" "Making design <$design_name> as current_bd_design."
   current_bd_design $design_name

}

common::send_msg_id "BD_TCL-005" "INFO" "Currently the variable <design_name> is equal to \"$design_name\"."

if { $nRet != 0 } {
   catch {common::send_msg_id "BD_TCL-114" "ERROR" $errMsg}
   return $nRet
}

set bCheckIPsPassed 1
##################################################################
# CHECK IPs
##################################################################
set bCheckIPs 1
if { $bCheckIPs == 1 } {
   set list_check_ips "\ 
mackenzie.br:user:MEF_zonas:1.0\
mackenzie.br:user:Ultrassom_Top:1.0\
mackenzie.br:user:jingle_alarm:1.0\
xilinx.com:ip:xlconstant:1.1\
mackenzie.br:user:sensor_barreira:1.0\
mackenzie.br:user:sensor_capacitivo:1.0\
mackenzie.br:user:sensor_forca:1.0\
mackenzie.br:user:sensor_magnetico:1.0\
mackenzie.br:user:sensor_microfone:1.0\
mackenzie.br:user:sensor_pir:1.0\
mackenzie.br:user:sensor_vibracao:1.0\
xilinx.com:ip:xlslice:1.0\
xilinx.com:ip:xlconcat:2.1\
"

   set list_ips_missing ""
   common::send_msg_id "BD_TCL-006" "INFO" "Checking if the following IPs exist in the project's IP catalog: $list_check_ips ."

   foreach ip_vlnv $list_check_ips {
      set ip_obj [get_ipdefs -all $ip_vlnv]
      if { $ip_obj eq "" } {
         lappend list_ips_missing $ip_vlnv
      }
   }

   if { $list_ips_missing ne "" } {
      catch {common::send_msg_id "BD_TCL-115" "ERROR" "The following IPs are not found in the IP Catalog:\n  $list_ips_missing\n\nResolution: Please add the repository containing the IP(s) to the project." }
      set bCheckIPsPassed 0
   }

}

##################################################################
# CHECK Modules
##################################################################
set bCheckModules 1
if { $bCheckModules == 1 } {
   set list_check_mods "\ 
central_alarme\
esp_link2\
juncao_zonas\
"

   set list_mods_missing ""
   common::send_msg_id "BD_TCL-006" "INFO" "Checking if the following modules exist in the project's sources: $list_check_mods ."

   foreach mod_vlnv $list_check_mods {
      if { [can_resolve_reference $mod_vlnv] == 0 } {
         lappend list_mods_missing $mod_vlnv
      }
   }

   if { $list_mods_missing ne "" } {
      catch {common::send_msg_id "BD_TCL-115" "ERROR" "The following module(s) are not found in the project: $list_mods_missing" }
      common::send_msg_id "BD_TCL-008" "INFO" "Please add source files for the missing module(s) above."
      set bCheckIPsPassed 0
   }
}

if { $bCheckIPsPassed != 1 } {
  common::send_msg_id "BD_TCL-1003" "WARNING" "Will not continue with creation of design due to the error(s) above."
  return 3
}

##################################################################
# DESIGN PROCs
##################################################################



# Procedure to create entire design; Provide argument to make
# procedure reusable. If parentCell is "", will use root.
proc create_root_design { parentCell } {

  variable script_folder
  variable design_name

  if { $parentCell eq "" } {
     set parentCell [get_bd_cells /]
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_msg_id "BD_TCL-100" "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_msg_id "BD_TCL-101" "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj


  # Create interface ports

  # Create ports
  set alarme [ create_bd_port -dir O alarme ]
  set botao_desarme_casa [ create_bd_port -dir I botao_desarme_casa ]
  set buzzer [ create_bd_port -dir O buzzer ]
  set clk [ create_bd_port -dir I clk ]
  set cm_cerca [ create_bd_port -dir O cm_cerca ]
  set cm_estrobo [ create_bd_port -dir O cm_estrobo ]
  set degradacao_zona_1 [ create_bd_port -dir O degradacao_zona_1 ]
  set degradacao_zona_2 [ create_bd_port -dir O degradacao_zona_2 ]
  set degradacao_zona_3 [ create_bd_port -dir O degradacao_zona_3 ]
  set degradacao_zona_4 [ create_bd_port -dir O degradacao_zona_4 ]
  set disparo [ create_bd_port -dir O disparo ]
  set display_an [ create_bd_port -dir O -from 3 -to 0 display_an ]
  set display_dp [ create_bd_port -dir O display_dp ]
  set display_seg [ create_bd_port -dir O -from 6 -to 0 display_seg ]
  set dtemp [ create_bd_port -dir O dtemp ]
  set entrada_echo_ultrassonico [ create_bd_port -dir I entrada_echo_ultrassonico ]
  set entrada_sensor_PIR [ create_bd_port -dir I entrada_sensor_PIR ]
  set entrada_sensor_capacitivo [ create_bd_port -dir I entrada_sensor_capacitivo ]
  set entrada_sensor_forca [ create_bd_port -dir I entrada_sensor_forca ]
  set entrada_sensor_microfone [ create_bd_port -dir I entrada_sensor_microfone ]
  set entrada_sensor_optico [ create_bd_port -dir I entrada_sensor_optico ]
  set entrada_sensor_reed [ create_bd_port -dir I entrada_sensor_reed ]
  set entrada_sensor_vibracao [ create_bd_port -dir I entrada_sensor_vibracao ]
  set esp_en_pin [ create_bd_port -dir O esp_en_pin ]
  set esp_rx_pin [ create_bd_port -dir I esp_rx_pin ]
  set esp_tx_pin [ create_bd_port -dir O esp_tx_pin ]
  set falha_zona_1 [ create_bd_port -dir I falha_zona_1 ]
  set falha_zona_2 [ create_bd_port -dir I falha_zona_2 ]
  set falha_zona_3 [ create_bd_port -dir I falha_zona_3 ]
  set falha_zona_4 [ create_bd_port -dir I falha_zona_4 ]
  set injeta_f [ create_bd_port -dir I injeta_f ]
  set injeta_r [ create_bd_port -dir I injeta_r ]
  set injeta_u [ create_bd_port -dir I injeta_u ]
  set modo_teste [ create_bd_port -dir I modo_teste ]
  set reconhece_deg [ create_bd_port -dir I reconhece_deg ]
  set remoto [ create_bd_port -dir I remoto ]
  set reset_geral [ create_bd_port -dir I reset_geral ]
  set reset_posicao_ultrassonico [ create_bd_port -dir I reset_posicao_ultrassonico ]
  set seg [ create_bd_port -dir I seg ]
  set sensor_capacitivo_alarme [ create_bd_port -dir O sensor_capacitivo_alarme ]
  set sensor_forca_alarme [ create_bd_port -dir O sensor_forca_alarme ]
  set sensor_magnetico_alarme [ create_bd_port -dir O sensor_magnetico_alarme ]
  set sensor_microfone_alarme [ create_bd_port -dir O sensor_microfone_alarme ]
  set sensor_optico_alarme [ create_bd_port -dir O sensor_optico_alarme ]
  set sensor_pir_alarme [ create_bd_port -dir O sensor_pir_alarme ]
  set sensor_ultrassonico_alarme [ create_bd_port -dir O -from 0 -to 0 sensor_ultrassonico_alarme ]
  set sensor_vibracao_alarme [ create_bd_port -dir O sensor_vibracao_alarme ]
  set stemp [ create_bd_port -dir O stemp ]
  set tempo_zona_geral [ create_bd_port -dir I -from 1 -to 0 tempo_zona_geral ]
  set trigger_0 [ create_bd_port -dir O trigger_0 ]
  set zona_1_habilitada [ create_bd_port -dir I zona_1_habilitada ]
  set zona_2_habilitada [ create_bd_port -dir I zona_2_habilitada ]
  set zona_3_habilitada [ create_bd_port -dir I zona_3_habilitada ]
  set zona_4_habilitada [ create_bd_port -dir I zona_4_habilitada ]

  # Create instance: MEF_zonas_0, and set properties
  set MEF_zonas_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:MEF_zonas:1.0 MEF_zonas_0 ]

  # Create instance: MEF_zonas_1, and set properties
  set MEF_zonas_1 [ create_bd_cell -type ip -vlnv mackenzie.br:user:MEF_zonas:1.0 MEF_zonas_1 ]

  # Create instance: MEF_zonas_2, and set properties
  set MEF_zonas_2 [ create_bd_cell -type ip -vlnv mackenzie.br:user:MEF_zonas:1.0 MEF_zonas_2 ]

  # Create instance: MEF_zonas_3, and set properties
  set MEF_zonas_3 [ create_bd_cell -type ip -vlnv mackenzie.br:user:MEF_zonas:1.0 MEF_zonas_3 ]

  # Create instance: Ultrassom_Top_0, and set properties
  set Ultrassom_Top_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:Ultrassom_Top:1.0 Ultrassom_Top_0 ]

  # Create instance: central_0, and set properties
  set block_name central_alarme
  set block_cell_name central_0
  if { [catch {set central_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_msg_id "BD_TCL-105" "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $central_0 eq "" } {
     catch {common::send_msg_id "BD_TCL-106" "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: esp_link2_0, and set properties
  set block_name esp_link2
  set block_cell_name esp_link2_0
  if { [catch {set esp_link2_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_msg_id "BD_TCL-105" "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $esp_link2_0 eq "" } {
     catch {common::send_msg_id "BD_TCL-106" "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: jingle_alarm_0, and set properties
  set jingle_alarm_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:jingle_alarm:1.0 jingle_alarm_0 ]

  # Create instance: juncao_0, and set properties
  set block_name juncao_zonas
  set block_cell_name juncao_0
  if { [catch {set juncao_0 [create_bd_cell -type module -reference $block_name $block_cell_name] } errmsg] } {
     catch {common::send_msg_id "BD_TCL-105" "ERROR" "Unable to add referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   } elseif { $juncao_0 eq "" } {
     catch {common::send_msg_id "BD_TCL-106" "ERROR" "Unable to referenced block <$block_name>. Please add the files for ${block_name}'s definition into the project."}
     return 1
   }
  
  # Create instance: k_diag_ok_um, and set properties
  set k_diag_ok_um [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 k_diag_ok_um ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {15} \
   CONFIG.CONST_WIDTH {4} \
 ] $k_diag_ok_um

  # Create instance: k_motivo_zero, and set properties
  set k_motivo_zero [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 k_motivo_zero ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0} \
   CONFIG.CONST_WIDTH {16} \
 ] $k_motivo_zero

  # Create instance: k_zero, and set properties
  set k_zero [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 k_zero ]
  set_property -dict [ list \
   CONFIG.CONST_VAL {0} \
   CONFIG.CONST_WIDTH {1} \
 ] $k_zero

  # Create instance: sensor_barreira_0, and set properties
  set sensor_barreira_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_barreira:1.0 sensor_barreira_0 ]

  # Create instance: sensor_capacitivo_0, and set properties
  set sensor_capacitivo_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_capacitivo:1.0 sensor_capacitivo_0 ]

  # Create instance: sensor_forca_0, and set properties
  set sensor_forca_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_forca:1.0 sensor_forca_0 ]

  # Create instance: sensor_magnetico_0, and set properties
  set sensor_magnetico_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_magnetico:1.0 sensor_magnetico_0 ]

  # Create instance: sensor_microfone_0, and set properties
  set sensor_microfone_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_microfone:1.0 sensor_microfone_0 ]

  # Create instance: sensor_pir_0, and set properties
  set sensor_pir_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_pir:1.0 sensor_pir_0 ]

  # Create instance: sensor_vibracao_0, and set properties
  set sensor_vibracao_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:sensor_vibracao:1.0 sensor_vibracao_0 ]

  # Create instance: slice_hab_0, and set properties
  set slice_hab_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 slice_hab_0 ]
  set_property -dict [ list \
   CONFIG.DIN_FROM {0} \
   CONFIG.DIN_TO {0} \
   CONFIG.DIN_WIDTH {4} \
   CONFIG.DOUT_WIDTH {1} \
 ] $slice_hab_0

  # Create instance: slice_hab_1, and set properties
  set slice_hab_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 slice_hab_1 ]
  set_property -dict [ list \
   CONFIG.DIN_FROM {1} \
   CONFIG.DIN_TO {1} \
   CONFIG.DIN_WIDTH {4} \
   CONFIG.DOUT_WIDTH {1} \
 ] $slice_hab_1

  # Create instance: slice_hab_2, and set properties
  set slice_hab_2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 slice_hab_2 ]
  set_property -dict [ list \
   CONFIG.DIN_FROM {2} \
   CONFIG.DIN_TO {2} \
   CONFIG.DIN_WIDTH {4} \
   CONFIG.DOUT_WIDTH {1} \
 ] $slice_hab_2

  # Create instance: slice_hab_3, and set properties
  set slice_hab_3 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlslice:1.0 slice_hab_3 ]
  set_property -dict [ list \
   CONFIG.DIN_FROM {3} \
   CONFIG.DIN_TO {3} \
   CONFIG.DIN_WIDTH {4} \
   CONFIG.DOUT_WIDTH {1} \
 ] $slice_hab_3

  # Create instance: xlconcat_2, and set properties
  set xlconcat_2 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_2 ]
  set_property -dict [ list \
   CONFIG.NUM_PORTS {4} \
 ] $xlconcat_2

  # Create instance: xlconcat_3, and set properties
  set xlconcat_3 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_3 ]
  set_property -dict [ list \
   CONFIG.NUM_PORTS {8} \
 ] $xlconcat_3

  # Create instance: xlconcat_4, and set properties
  set xlconcat_4 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconcat:2.1 xlconcat_4 ]
  set_property -dict [ list \
   CONFIG.NUM_PORTS {4} \
 ] $xlconcat_4

  # Create instance: xlconstant_0, and set properties
  set xlconstant_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0 ]

  # Create port connections
  connect_bd_net -net MEF_zonas_0_SAIDA_ALARME [get_bd_pins MEF_zonas_0/SAIDA_ALARME] [get_bd_pins juncao_0/alarme_1]
  connect_bd_net -net MEF_zonas_0_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_1] [get_bd_pins MEF_zonas_0/SAIDA_DEGRADACAO] [get_bd_pins juncao_0/deg_1]
  connect_bd_net -net MEF_zonas_0_SAIDA_ESTADO [get_bd_pins MEF_zonas_0/SAIDA_ESTADO] [get_bd_pins juncao_0/estado_1]
  connect_bd_net -net MEF_zonas_0_SAIDA_MODO_TESTE [get_bd_pins MEF_zonas_0/SAIDA_MODO_TESTE] [get_bd_pins juncao_0/teste_1]
  connect_bd_net -net MEF_zonas_1_SAIDA_ALARME [get_bd_pins MEF_zonas_1/SAIDA_ALARME] [get_bd_pins juncao_0/alarme_2]
  connect_bd_net -net MEF_zonas_1_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_2] [get_bd_pins MEF_zonas_1/SAIDA_DEGRADACAO] [get_bd_pins juncao_0/deg_2]
  connect_bd_net -net MEF_zonas_1_SAIDA_ESTADO [get_bd_pins MEF_zonas_1/SAIDA_ESTADO] [get_bd_pins juncao_0/estado_2]
  connect_bd_net -net MEF_zonas_1_SAIDA_MODO_TESTE [get_bd_pins MEF_zonas_1/SAIDA_MODO_TESTE] [get_bd_pins juncao_0/teste_2]
  connect_bd_net -net MEF_zonas_2_SAIDA_ALARME [get_bd_pins MEF_zonas_2/SAIDA_ALARME] [get_bd_pins juncao_0/alarme_3]
  connect_bd_net -net MEF_zonas_2_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_3] [get_bd_pins MEF_zonas_2/SAIDA_DEGRADACAO] [get_bd_pins juncao_0/deg_3]
  connect_bd_net -net MEF_zonas_2_SAIDA_ESTADO [get_bd_pins MEF_zonas_2/SAIDA_ESTADO] [get_bd_pins juncao_0/estado_3]
  connect_bd_net -net MEF_zonas_2_SAIDA_MODO_TESTE [get_bd_pins MEF_zonas_2/SAIDA_MODO_TESTE] [get_bd_pins juncao_0/teste_3]
  connect_bd_net -net MEF_zonas_3_SAIDA_ALARME [get_bd_pins MEF_zonas_3/SAIDA_ALARME] [get_bd_pins juncao_0/alarme_4]
  connect_bd_net -net MEF_zonas_3_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_4] [get_bd_pins MEF_zonas_3/SAIDA_DEGRADACAO] [get_bd_pins juncao_0/deg_4]
  connect_bd_net -net MEF_zonas_3_SAIDA_ESTADO [get_bd_pins MEF_zonas_3/SAIDA_ESTADO] [get_bd_pins juncao_0/estado_4]
  connect_bd_net -net MEF_zonas_3_SAIDA_MODO_TESTE [get_bd_pins MEF_zonas_3/SAIDA_MODO_TESTE] [get_bd_pins juncao_0/teste_4]
  connect_bd_net -net Net [get_bd_ports clk] [get_bd_pins MEF_zonas_0/CLK100MHZ] [get_bd_pins MEF_zonas_1/CLK100MHZ] [get_bd_pins MEF_zonas_2/CLK100MHZ] [get_bd_pins MEF_zonas_3/CLK100MHZ] [get_bd_pins Ultrassom_Top_0/clk] [get_bd_pins central_0/clk] [get_bd_pins esp_link2_0/clk] [get_bd_pins jingle_alarm_0/clk] [get_bd_pins sensor_barreira_0/clk] [get_bd_pins sensor_capacitivo_0/clk] [get_bd_pins sensor_forca_0/clk] [get_bd_pins sensor_magnetico_0/clk] [get_bd_pins sensor_microfone_0/clk] [get_bd_pins sensor_pir_0/clk] [get_bd_pins sensor_vibracao_0/clk]
  connect_bd_net -net Ultrassom_Top_0_alerta [get_bd_ports sensor_ultrassonico_alarme] [get_bd_pins MEF_zonas_0/SENSOR_U] [get_bd_pins Ultrassom_Top_0/alerta] [get_bd_pins xlconcat_3/In6]
  connect_bd_net -net Ultrassom_Top_0_trigger [get_bd_ports trigger_0] [get_bd_pins Ultrassom_Top_0/trigger]
  connect_bd_net -net botao_desarme_casa_1 [get_bd_ports botao_desarme_casa] [get_bd_pins central_0/BTN_DESARME_N]
  connect_bd_net -net central_0_ATRASO_S [get_bd_pins central_0/ATRASO_S] [get_bd_pins esp_link2_0/atraso_s]
  connect_bd_net -net central_0_CENTRAL_ARMADA [get_bd_ports alarme] [get_bd_pins MEF_zonas_0/ARM_ACEITO] [get_bd_pins MEF_zonas_0/CENTRAL] [get_bd_pins MEF_zonas_1/ARM_ACEITO] [get_bd_pins MEF_zonas_1/CENTRAL] [get_bd_pins MEF_zonas_2/ARM_ACEITO] [get_bd_pins MEF_zonas_2/CENTRAL] [get_bd_pins MEF_zonas_3/ARM_ACEITO] [get_bd_pins MEF_zonas_3/CENTRAL] [get_bd_pins central_0/CENTRAL_ARMADA]
  connect_bd_net -net central_0_CENTRAL_EST [get_bd_pins central_0/CENTRAL_EST] [get_bd_pins esp_link2_0/central_est]
  connect_bd_net -net central_0_CM_CERCA [get_bd_ports cm_cerca] [get_bd_pins central_0/CM_CERCA]
  connect_bd_net -net central_0_CM_ESTROBO [get_bd_ports cm_estrobo] [get_bd_pins central_0/CM_ESTROBO]
  connect_bd_net -net central_0_LED_ARMANDO [get_bd_ports dtemp] [get_bd_pins central_0/LED_ARMANDO]
  connect_bd_net -net central_0_ORIGEM [get_bd_pins central_0/ORIGEM] [get_bd_pins esp_link2_0/origem]
  connect_bd_net -net central_0_SIRENE [get_bd_ports disparo] [get_bd_pins central_0/SIRENE] [get_bd_pins esp_link2_0/sirene_in] [get_bd_pins jingle_alarm_0/alarme]
  connect_bd_net -net central_0_an [get_bd_ports display_an] [get_bd_pins central_0/an]
  connect_bd_net -net central_0_dp [get_bd_ports display_dp] [get_bd_pins central_0/dp]
  connect_bd_net -net central_0_seg [get_bd_ports display_seg] [get_bd_pins central_0/seg]
  connect_bd_net -net entrada_echo_ultrassonico_1 [get_bd_ports entrada_echo_ultrassonico] [get_bd_pins Ultrassom_Top_0/echo]
  connect_bd_net -net entrada_sensor_PIR_1 [get_bd_ports entrada_sensor_PIR] [get_bd_pins sensor_pir_0/pir]
  connect_bd_net -net entrada_sensor_capacitivo_1 [get_bd_ports entrada_sensor_capacitivo] [get_bd_pins sensor_capacitivo_0/touch]
  connect_bd_net -net entrada_sensor_forca_1 [get_bd_ports entrada_sensor_forca] [get_bd_pins sensor_forca_0/pressao]
  connect_bd_net -net entrada_sensor_microfone_1 [get_bd_ports entrada_sensor_microfone] [get_bd_pins sensor_microfone_0/som]
  connect_bd_net -net entrada_sensor_optico_1 [get_bd_ports entrada_sensor_optico] [get_bd_pins sensor_barreira_0/feixe]
  connect_bd_net -net entrada_sensor_reed_1 [get_bd_ports entrada_sensor_reed] [get_bd_pins sensor_magnetico_0/reed]
  connect_bd_net -net entrada_sensor_vibracao_1 [get_bd_ports entrada_sensor_vibracao] [get_bd_pins sensor_vibracao_0/vibracao]
  connect_bd_net -net esp_link2_0_esp_en_pin [get_bd_ports esp_en_pin] [get_bd_pins esp_link2_0/esp_en_pin]
  connect_bd_net -net esp_link2_0_esp_indisp [get_bd_pins central_0/ESP_INDISP] [get_bd_pins esp_link2_0/esp_indisp]
  connect_bd_net -net esp_link2_0_esp_tx_pin [get_bd_ports esp_tx_pin] [get_bd_pins esp_link2_0/esp_tx_pin]
  connect_bd_net -net esp_link2_0_hab_ef [get_bd_pins esp_link2_0/hab_ef] [get_bd_pins slice_hab_0/Din] [get_bd_pins slice_hab_1/Din] [get_bd_pins slice_hab_2/Din] [get_bd_pins slice_hab_3/Din]
  connect_bd_net -net esp_link2_0_link_ok [get_bd_ports stemp] [get_bd_pins esp_link2_0/link_ok]
  connect_bd_net -net esp_link2_0_ped_armar [get_bd_pins central_0/PED_ARMAR] [get_bd_pins esp_link2_0/ped_armar]
  connect_bd_net -net esp_link2_0_ped_desarmar [get_bd_pins central_0/PED_DESARMAR] [get_bd_pins esp_link2_0/ped_desarmar]
  connect_bd_net -net esp_rx_pin_1 [get_bd_ports esp_rx_pin] [get_bd_pins esp_link2_0/esp_rx_pin]
  connect_bd_net -net falha_zona_1_1 [get_bd_ports falha_zona_1] [get_bd_pins MEF_zonas_0/FALHA] [get_bd_pins xlconcat_2/In0]
  connect_bd_net -net falha_zona_2_1 [get_bd_ports falha_zona_2] [get_bd_pins MEF_zonas_1/FALHA] [get_bd_pins xlconcat_2/In1]
  connect_bd_net -net falha_zona_3_1 [get_bd_ports falha_zona_3] [get_bd_pins MEF_zonas_2/FALHA] [get_bd_pins xlconcat_2/In2]
  connect_bd_net -net falha_zona_4_1 [get_bd_ports falha_zona_4] [get_bd_pins MEF_zonas_3/FALHA] [get_bd_pins xlconcat_2/In3]
  connect_bd_net -net injeta_f_1 [get_bd_ports injeta_f] [get_bd_pins MEF_zonas_0/INJECAO_F] [get_bd_pins MEF_zonas_1/INJECAO_F] [get_bd_pins MEF_zonas_2/INJECAO_F] [get_bd_pins MEF_zonas_3/INJECAO_F]
  connect_bd_net -net injeta_r_1 [get_bd_ports injeta_r] [get_bd_pins MEF_zonas_0/INJECAO_R] [get_bd_pins MEF_zonas_1/INJECAO_R] [get_bd_pins MEF_zonas_2/INJECAO_R] [get_bd_pins MEF_zonas_3/INJECAO_R]
  connect_bd_net -net injeta_u_1 [get_bd_ports injeta_u] [get_bd_pins MEF_zonas_0/INJECAO_U] [get_bd_pins MEF_zonas_1/INJECAO_U] [get_bd_pins MEF_zonas_2/INJECAO_U] [get_bd_pins MEF_zonas_3/INJECAO_U]
  connect_bd_net -net jingle_alarm_0_buzzer [get_bd_ports buzzer] [get_bd_pins jingle_alarm_0/buzzer]
  connect_bd_net -net juncao_0_al_central [get_bd_pins central_0/AL_Z] [get_bd_pins juncao_0/al_central]
  connect_bd_net -net juncao_0_al_z [get_bd_pins esp_link2_0/al_z] [get_bd_pins juncao_0/al_z]
  connect_bd_net -net juncao_0_deg_z [get_bd_pins esp_link2_0/deg_z] [get_bd_pins juncao_0/deg_z]
  connect_bd_net -net juncao_0_estado_z [get_bd_pins esp_link2_0/estado_z] [get_bd_pins juncao_0/estado_z]
  connect_bd_net -net juncao_0_teste_z [get_bd_pins esp_link2_0/teste_z] [get_bd_pins juncao_0/teste_z]
  connect_bd_net -net k_diag_ok_um_dout [get_bd_pins esp_link2_0/diag_ok_z] [get_bd_pins k_diag_ok_um/dout]
  connect_bd_net -net k_motivo_zero_dout [get_bd_pins esp_link2_0/motivo_z] [get_bd_pins k_motivo_zero/dout]
  connect_bd_net -net k_zero_dout [get_bd_pins Ultrassom_Top_0/sw_mostra_base] [get_bd_pins central_0/BTN_DESARME] [get_bd_pins k_zero/dout]
  connect_bd_net -net modo_teste_1 [get_bd_ports modo_teste] [get_bd_pins MEF_zonas_0/MODO_TESTE] [get_bd_pins MEF_zonas_1/MODO_TESTE] [get_bd_pins MEF_zonas_2/MODO_TESTE] [get_bd_pins MEF_zonas_3/MODO_TESTE]
  connect_bd_net -net reconhece_deg_1 [get_bd_ports reconhece_deg] [get_bd_pins MEF_zonas_0/RECONHECE_DEG] [get_bd_pins MEF_zonas_1/RECONHECE_DEG] [get_bd_pins MEF_zonas_2/RECONHECE_DEG] [get_bd_pins MEF_zonas_3/RECONHECE_DEG]
  connect_bd_net -net remoto_1 [get_bd_ports remoto] [get_bd_pins esp_link2_0/remoto_in]
  connect_bd_net -net reset_geral_1 [get_bd_ports reset_geral] [get_bd_pins MEF_zonas_0/RESET_BOTAO] [get_bd_pins MEF_zonas_1/RESET_BOTAO] [get_bd_pins MEF_zonas_2/RESET_BOTAO] [get_bd_pins MEF_zonas_3/RESET_BOTAO] [get_bd_pins central_0/rst] [get_bd_pins esp_link2_0/rst]
  connect_bd_net -net reset_posicao_ultrassonico_1 [get_bd_ports reset_posicao_ultrassonico] [get_bd_pins Ultrassom_Top_0/btn_reset]
  connect_bd_net -net seg_1 [get_bd_ports seg] [get_bd_pins central_0/SW_ARME]
  connect_bd_net -net sensor_barreira_0_led [get_bd_ports sensor_optico_alarme] [get_bd_pins MEF_zonas_1/SENSOR_R] [get_bd_pins sensor_barreira_0/led] [get_bd_pins xlconcat_3/In5]
  connect_bd_net -net sensor_capacitivo_0_led [get_bd_ports sensor_capacitivo_alarme] [get_bd_pins MEF_zonas_2/SENSOR_U] [get_bd_pins sensor_capacitivo_0/led] [get_bd_pins xlconcat_3/In2]
  connect_bd_net -net sensor_forca_0_led [get_bd_ports sensor_forca_alarme] [get_bd_pins MEF_zonas_1/SENSOR_U] [get_bd_pins sensor_forca_0/led] [get_bd_pins xlconcat_3/In4]
  connect_bd_net -net sensor_magnetico_0_led [get_bd_ports sensor_magnetico_alarme] [get_bd_pins MEF_zonas_2/SENSOR_R] [get_bd_pins sensor_magnetico_0/led] [get_bd_pins xlconcat_3/In3]
  connect_bd_net -net sensor_microfone_0_led [get_bd_ports sensor_microfone_alarme] [get_bd_pins MEF_zonas_3/SENSOR_U] [get_bd_pins sensor_microfone_0/led] [get_bd_pins xlconcat_3/In1]
  connect_bd_net -net sensor_pir_0_led [get_bd_ports sensor_pir_alarme] [get_bd_pins MEF_zonas_0/SENSOR_R] [get_bd_pins sensor_pir_0/led] [get_bd_pins xlconcat_3/In7]
  connect_bd_net -net sensor_vibracao_0_led [get_bd_ports sensor_vibracao_alarme] [get_bd_pins MEF_zonas_3/SENSOR_R] [get_bd_pins sensor_vibracao_0/led] [get_bd_pins xlconcat_3/In0]
  connect_bd_net -net slice_hab_0_Dout [get_bd_pins MEF_zonas_0/ZONA_HABILITADA] [get_bd_pins slice_hab_0/Dout]
  connect_bd_net -net slice_hab_1_Dout [get_bd_pins MEF_zonas_1/ZONA_HABILITADA] [get_bd_pins slice_hab_1/Dout]
  connect_bd_net -net slice_hab_2_Dout [get_bd_pins MEF_zonas_2/ZONA_HABILITADA] [get_bd_pins slice_hab_2/Dout]
  connect_bd_net -net slice_hab_3_Dout [get_bd_pins MEF_zonas_3/ZONA_HABILITADA] [get_bd_pins slice_hab_3/Dout]
  connect_bd_net -net tempo_zona_geral_1 [get_bd_ports tempo_zona_geral] [get_bd_pins central_0/SEL_ATRASO]
  connect_bd_net -net xlconcat_2_dout [get_bd_pins esp_link2_0/f_z] [get_bd_pins xlconcat_2/dout]
  connect_bd_net -net xlconcat_3_dout [get_bd_pins esp_link2_0/sens_in] [get_bd_pins xlconcat_3/dout]
  connect_bd_net -net xlconcat_4_dout [get_bd_pins esp_link2_0/hab_in] [get_bd_pins xlconcat_4/dout]
  connect_bd_net -net xlconstant_0_dout [get_bd_pins MEF_zonas_0/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_1/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_2/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_3/DIAGNOSTICO_OK] [get_bd_pins xlconstant_0/dout]
  connect_bd_net -net zona_1_habilitada_1 [get_bd_ports zona_1_habilitada] [get_bd_pins xlconcat_4/In0]
  connect_bd_net -net zona_2_habilitada_1 [get_bd_ports zona_2_habilitada] [get_bd_pins xlconcat_4/In1]
  connect_bd_net -net zona_3_habilitada_1 [get_bd_ports zona_3_habilitada] [get_bd_pins xlconcat_4/In2]
  connect_bd_net -net zona_4_habilitada_1 [get_bd_ports zona_4_habilitada] [get_bd_pins xlconcat_4/In3]

  # Create address segments


  # Restore current instance
  current_bd_instance $oldCurInst

  save_bd_design
}
# End of create_root_design()


##################################################################
# MAIN FLOW
##################################################################

create_root_design ""


