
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
  set buzzer [ create_bd_port -dir O buzzer ]
  set central [ create_bd_port -dir I central ]
  set clk [ create_bd_port -dir I clk ]
  set degradacao_zona_1 [ create_bd_port -dir O degradacao_zona_1 ]
  set degradacao_zona_2 [ create_bd_port -dir O degradacao_zona_2 ]
  set degradacao_zona_3 [ create_bd_port -dir O degradacao_zona_3 ]
  set degradacao_zona_4 [ create_bd_port -dir O degradacao_zona_4 ]
  set disparo [ create_bd_port -dir O disparo ]
  set dtemp [ create_bd_port -dir O dtemp ]
  set entrada_echo_ultrassonico [ create_bd_port -dir I entrada_echo_ultrassonico ]
  set entrada_sensor_PIR [ create_bd_port -dir I entrada_sensor_PIR ]
  set entrada_sensor_capacitivo [ create_bd_port -dir I entrada_sensor_capacitivo ]
  set entrada_sensor_forca [ create_bd_port -dir I entrada_sensor_forca ]
  set entrada_sensor_microfone [ create_bd_port -dir I entrada_sensor_microfone ]
  set entrada_sensor_optico [ create_bd_port -dir I entrada_sensor_optico ]
  set entrada_sensor_reed [ create_bd_port -dir I entrada_sensor_reed ]
  set entrada_sensor_vibracao [ create_bd_port -dir I entrada_sensor_vibracao ]
  set falha_zona_1 [ create_bd_port -dir I falha_zona_1 ]
  set falha_zona_2 [ create_bd_port -dir I falha_zona_2 ]
  set falha_zona_3 [ create_bd_port -dir I falha_zona_3 ]
  set falha_zona_4 [ create_bd_port -dir I falha_zona_4 ]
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

  # Create instance: Zona_Geral_0, and set properties
  set Zona_Geral_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:Zona_Geral:1.0 Zona_Geral_0 ]

  # Create instance: jingle_alarm_0, and set properties
  set jingle_alarm_0 [ create_bd_cell -type ip -vlnv mackenzie.br:user:jingle_alarm:1.0 jingle_alarm_0 ]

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

  # Create instance: xlconstant_0, and set properties
  set xlconstant_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0 ]

  # Create port connections
  connect_bd_net -net MEF_zonas_0_SAIDA_ALARME [get_bd_pins MEF_zonas_0/SAIDA_ALARME] [get_bd_pins Zona_Geral_0/z1]
  connect_bd_net -net MEF_zonas_0_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_1] [get_bd_pins MEF_zonas_0/SAIDA_DEGRADACAO]
  connect_bd_net -net MEF_zonas_1_SAIDA_ALARME [get_bd_pins MEF_zonas_1/SAIDA_ALARME] [get_bd_pins Zona_Geral_0/z2]
  connect_bd_net -net MEF_zonas_1_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_2] [get_bd_pins MEF_zonas_1/SAIDA_DEGRADACAO]
  connect_bd_net -net MEF_zonas_2_SAIDA_ALARME [get_bd_pins MEF_zonas_2/SAIDA_ALARME] [get_bd_pins Zona_Geral_0/z3]
  connect_bd_net -net MEF_zonas_2_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_3] [get_bd_pins MEF_zonas_2/SAIDA_DEGRADACAO]
  connect_bd_net -net MEF_zonas_3_SAIDA_ALARME [get_bd_pins MEF_zonas_3/SAIDA_ALARME] [get_bd_pins Zona_Geral_0/z4]
  connect_bd_net -net MEF_zonas_3_SAIDA_DEGRADACAO [get_bd_ports degradacao_zona_4] [get_bd_pins MEF_zonas_3/SAIDA_DEGRADACAO]
  connect_bd_net -net Net [get_bd_ports clk] [get_bd_pins MEF_zonas_0/CLK100MHZ] [get_bd_pins MEF_zonas_1/CLK100MHZ] [get_bd_pins MEF_zonas_2/CLK100MHZ] [get_bd_pins MEF_zonas_3/CLK100MHZ] [get_bd_pins Ultrassom_Top_0/clk] [get_bd_pins Zona_Geral_0/clk] [get_bd_pins jingle_alarm_0/clk] [get_bd_pins sensor_barreira_0/clk] [get_bd_pins sensor_capacitivo_0/clk] [get_bd_pins sensor_forca_0/clk] [get_bd_pins sensor_magnetico_0/clk] [get_bd_pins sensor_microfone_0/clk] [get_bd_pins sensor_pir_0/clk] [get_bd_pins sensor_vibracao_0/clk]
  connect_bd_net -net Ultrassom_Top_0_alerta [get_bd_ports sensor_ultrassonico_alarme] [get_bd_pins MEF_zonas_0/SENSOR_U] [get_bd_pins Ultrassom_Top_0/alerta]
  connect_bd_net -net Ultrassom_Top_0_trigger [get_bd_ports trigger_0] [get_bd_pins Ultrassom_Top_0/trigger]
  connect_bd_net -net Zona_Geral_0_alarme [get_bd_ports alarme] [get_bd_pins Zona_Geral_0/alarme] [get_bd_pins jingle_alarm_0/alarme]
  connect_bd_net -net Zona_Geral_0_disparo [get_bd_ports disparo] [get_bd_pins Zona_Geral_0/disparo]
  connect_bd_net -net Zona_Geral_0_dtemp [get_bd_ports dtemp] [get_bd_pins Zona_Geral_0/dtemp]
  connect_bd_net -net Zona_Geral_0_stemp [get_bd_ports stemp] [get_bd_pins Zona_Geral_0/stemp]
  connect_bd_net -net central_1 [get_bd_ports central] [get_bd_pins MEF_zonas_0/CENTRAL] [get_bd_pins MEF_zonas_1/CENTRAL] [get_bd_pins MEF_zonas_2/CENTRAL] [get_bd_pins MEF_zonas_3/CENTRAL]
  connect_bd_net -net entrada_echo_ultrassonico_1 [get_bd_ports entrada_echo_ultrassonico] [get_bd_pins Ultrassom_Top_0/echo]
  connect_bd_net -net entrada_sensor_PIR_1 [get_bd_ports entrada_sensor_PIR] [get_bd_pins sensor_pir_0/pir]
  connect_bd_net -net entrada_sensor_capacitivo_1 [get_bd_ports entrada_sensor_capacitivo] [get_bd_pins sensor_capacitivo_0/touch]
  connect_bd_net -net entrada_sensor_forca_1 [get_bd_ports entrada_sensor_forca] [get_bd_pins sensor_forca_0/pressao]
  connect_bd_net -net entrada_sensor_microfone_1 [get_bd_ports entrada_sensor_microfone] [get_bd_pins sensor_microfone_0/som]
  connect_bd_net -net entrada_sensor_optico_1 [get_bd_ports entrada_sensor_optico] [get_bd_pins sensor_barreira_0/feixe]
  connect_bd_net -net entrada_sensor_reed_1 [get_bd_ports entrada_sensor_reed] [get_bd_pins sensor_magnetico_0/reed]
  connect_bd_net -net entrada_sensor_vibracao_1 [get_bd_ports entrada_sensor_vibracao] [get_bd_pins sensor_vibracao_0/vibracao]
  connect_bd_net -net falha_zona_1_1 [get_bd_ports falha_zona_1] [get_bd_pins MEF_zonas_0/FALHA]
  connect_bd_net -net falha_zona_2_1 [get_bd_ports falha_zona_2] [get_bd_pins MEF_zonas_1/FALHA]
  connect_bd_net -net falha_zona_3_1 [get_bd_ports falha_zona_3] [get_bd_pins MEF_zonas_2/FALHA]
  connect_bd_net -net falha_zona_4_1 [get_bd_ports falha_zona_4] [get_bd_pins MEF_zonas_3/FALHA]
  connect_bd_net -net jingle_alarm_0_buzzer [get_bd_ports buzzer] [get_bd_pins jingle_alarm_0/buzzer]
  connect_bd_net -net reset_geral_1 [get_bd_ports reset_geral] [get_bd_pins MEF_zonas_0/RESET_BOTAO] [get_bd_pins MEF_zonas_1/RESET_BOTAO] [get_bd_pins MEF_zonas_2/RESET_BOTAO] [get_bd_pins MEF_zonas_3/RESET_BOTAO]
  connect_bd_net -net reset_posicao_ultrassonico_1 [get_bd_ports reset_posicao_ultrassonico] [get_bd_pins Ultrassom_Top_0/btn_reset]
  connect_bd_net -net seg_1 [get_bd_ports seg] [get_bd_pins Zona_Geral_0/seg]
  connect_bd_net -net sensor_barreira_0_led [get_bd_ports sensor_optico_alarme] [get_bd_pins MEF_zonas_1/SENSOR_R] [get_bd_pins sensor_barreira_0/led]
  connect_bd_net -net sensor_capacitivo_0_led [get_bd_ports sensor_capacitivo_alarme] [get_bd_pins MEF_zonas_2/SENSOR_U] [get_bd_pins sensor_capacitivo_0/led]
  connect_bd_net -net sensor_forca_0_led [get_bd_ports sensor_forca_alarme] [get_bd_pins MEF_zonas_1/SENSOR_U] [get_bd_pins sensor_forca_0/led]
  connect_bd_net -net sensor_magnetico_0_led [get_bd_ports sensor_magnetico_alarme] [get_bd_pins MEF_zonas_2/SENSOR_R] [get_bd_pins sensor_magnetico_0/led]
  connect_bd_net -net sensor_microfone_0_led [get_bd_ports sensor_microfone_alarme] [get_bd_pins MEF_zonas_3/SENSOR_U] [get_bd_pins sensor_microfone_0/led]
  connect_bd_net -net sensor_pir_0_led [get_bd_ports sensor_pir_alarme] [get_bd_pins MEF_zonas_0/SENSOR_R] [get_bd_pins sensor_pir_0/led]
  connect_bd_net -net sensor_vibracao_0_led [get_bd_ports sensor_vibracao_alarme] [get_bd_pins MEF_zonas_3/SENSOR_R] [get_bd_pins sensor_vibracao_0/led]
  connect_bd_net -net tempo_zona_geral_1 [get_bd_ports tempo_zona_geral] [get_bd_pins Zona_Geral_0/ajuste]
  connect_bd_net -net xlconstant_0_dout [get_bd_pins MEF_zonas_0/ARM_ACEITO] [get_bd_pins MEF_zonas_0/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_0/RECONHECE_DEG] [get_bd_pins MEF_zonas_1/ARM_ACEITO] [get_bd_pins MEF_zonas_1/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_1/RECONHECE_DEG] [get_bd_pins MEF_zonas_2/ARM_ACEITO] [get_bd_pins MEF_zonas_2/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_2/RECONHECE_DEG] [get_bd_pins MEF_zonas_3/ARM_ACEITO] [get_bd_pins MEF_zonas_3/DIAGNOSTICO_OK] [get_bd_pins MEF_zonas_3/RECONHECE_DEG] [get_bd_pins xlconstant_0/dout]
  connect_bd_net -net zona_1_habilitada_1 [get_bd_ports zona_1_habilitada] [get_bd_pins MEF_zonas_0/ZONA_HABILITADA]
  connect_bd_net -net zona_2_habilitada_1 [get_bd_ports zona_2_habilitada] [get_bd_pins MEF_zonas_1/ZONA_HABILITADA]
  connect_bd_net -net zona_3_habilitada_1 [get_bd_ports zona_3_habilitada] [get_bd_pins MEF_zonas_2/ZONA_HABILITADA]
  connect_bd_net -net zona_4_habilitada_1 [get_bd_ports zona_4_habilitada] [get_bd_pins MEF_zonas_3/ZONA_HABILITADA]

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


