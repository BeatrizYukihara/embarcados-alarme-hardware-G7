# Definitional proc to organize widgets for parameters.
proc init_gui { IPINST } {
  ipgui::add_param $IPINST -name "Component_Name"
  #Adding Page
  set Page_0 [ipgui::add_page $IPINST -name "Page 0"]
  ipgui::add_param $IPINST -name "G_DEBOUNCE" -parent ${Page_0}
  ipgui::add_param $IPINST -name "G_HOLD" -parent ${Page_0}
  ipgui::add_param $IPINST -name "G_PERIODO" -parent ${Page_0}


}

proc update_PARAM_VALUE.G_DEBOUNCE { PARAM_VALUE.G_DEBOUNCE } {
	# Procedure called to update G_DEBOUNCE when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.G_DEBOUNCE { PARAM_VALUE.G_DEBOUNCE } {
	# Procedure called to validate G_DEBOUNCE
	return true
}

proc update_PARAM_VALUE.G_HOLD { PARAM_VALUE.G_HOLD } {
	# Procedure called to update G_HOLD when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.G_HOLD { PARAM_VALUE.G_HOLD } {
	# Procedure called to validate G_HOLD
	return true
}

proc update_PARAM_VALUE.G_PERIODO { PARAM_VALUE.G_PERIODO } {
	# Procedure called to update G_PERIODO when any of the dependent parameters in the arguments change
}

proc validate_PARAM_VALUE.G_PERIODO { PARAM_VALUE.G_PERIODO } {
	# Procedure called to validate G_PERIODO
	return true
}


proc update_MODELPARAM_VALUE.G_PERIODO { MODELPARAM_VALUE.G_PERIODO PARAM_VALUE.G_PERIODO } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.G_PERIODO}] ${MODELPARAM_VALUE.G_PERIODO}
}

proc update_MODELPARAM_VALUE.G_DEBOUNCE { MODELPARAM_VALUE.G_DEBOUNCE PARAM_VALUE.G_DEBOUNCE } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.G_DEBOUNCE}] ${MODELPARAM_VALUE.G_DEBOUNCE}
}

proc update_MODELPARAM_VALUE.G_HOLD { MODELPARAM_VALUE.G_HOLD PARAM_VALUE.G_HOLD } {
	# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
	set_property value [get_property value ${PARAM_VALUE.G_HOLD}] ${MODELPARAM_VALUE.G_HOLD}
}

