-- (c) Copyright 1995-2026 Xilinx, Inc. All rights reserved.
-- 
-- This file contains confidential and proprietary information
-- of Xilinx, Inc. and is protected under U.S. and
-- international copyright and other intellectual property
-- laws.
-- 
-- DISCLAIMER
-- This disclaimer is not a license and does not grant any
-- rights to the materials distributed herewith. Except as
-- otherwise provided in a valid license issued to you by
-- Xilinx, and to the maximum extent permitted by applicable
-- law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
-- WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
-- AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
-- BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
-- INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
-- (2) Xilinx shall not be liable (whether in contract or tort,
-- including negligence, or under any other theory of
-- liability) for any loss or damage of any kind or nature
-- related to, arising under or in connection with these
-- materials, including for any direct, or any indirect,
-- special, incidental, or consequential loss or damage
-- (including loss of data, profits, goodwill, or any type of
-- loss or damage suffered as a result of any action brought
-- by a third party) even if such damage or loss was
-- reasonably foreseeable or Xilinx had been advised of the
-- possibility of the same.
-- 
-- CRITICAL APPLICATIONS
-- Xilinx products are not designed or intended to be fail-
-- safe, or for use in any application requiring fail-safe
-- performance, such as life-support or safety devices or
-- systems, Class III medical devices, nuclear facilities,
-- applications related to the deployment of airbags, or any
-- other applications that could lead to death, personal
-- injury, or severe property or environmental damage
-- (individually and collectively, "Critical
-- Applications"). Customer assumes the sole risk and
-- liability of any use of Xilinx products in Critical
-- Applications, subject only to applicable laws and
-- regulations governing limitations on product liability.
-- 
-- THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
-- PART OF THIS FILE AT ALL TIMES.
-- 
-- DO NOT MODIFY THIS FILE.

-- IP VLNV: xilinx.com:module_ref:unidade_controle:1.0
-- IP Revision: 1

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
USE ieee.numeric_std.ALL;

ENTITY design_central_unidade_controle_0_0 IS
  PORT (
    clk : IN STD_LOGIC;
    stemp : IN STD_LOGIC;
    dtemp : OUT STD_LOGIC;
    z1 : IN STD_LOGIC;
    z2 : IN STD_LOGIC;
    z3 : IN STD_LOGIC;
    z4 : IN STD_LOGIC;
    alarme : OUT STD_LOGIC;
    esp32 : OUT STD_LOGIC;
    seg : IN STD_LOGIC
  );
END design_central_unidade_controle_0_0;

ARCHITECTURE design_central_unidade_controle_0_0_arch OF design_central_unidade_controle_0_0 IS
  ATTRIBUTE DowngradeIPIdentifiedWarnings : STRING;
  ATTRIBUTE DowngradeIPIdentifiedWarnings OF design_central_unidade_controle_0_0_arch: ARCHITECTURE IS "yes";
  COMPONENT unidade_controle IS
    PORT (
      clk : IN STD_LOGIC;
      stemp : IN STD_LOGIC;
      dtemp : OUT STD_LOGIC;
      z1 : IN STD_LOGIC;
      z2 : IN STD_LOGIC;
      z3 : IN STD_LOGIC;
      z4 : IN STD_LOGIC;
      alarme : OUT STD_LOGIC;
      esp32 : OUT STD_LOGIC;
      seg : IN STD_LOGIC
    );
  END COMPONENT unidade_controle;
  ATTRIBUTE X_CORE_INFO : STRING;
  ATTRIBUTE X_CORE_INFO OF design_central_unidade_controle_0_0_arch: ARCHITECTURE IS "unidade_controle,Vivado 2018.2";
  ATTRIBUTE CHECK_LICENSE_TYPE : STRING;
  ATTRIBUTE CHECK_LICENSE_TYPE OF design_central_unidade_controle_0_0_arch : ARCHITECTURE IS "design_central_unidade_controle_0_0,unidade_controle,{}";
  ATTRIBUTE CORE_GENERATION_INFO : STRING;
  ATTRIBUTE CORE_GENERATION_INFO OF design_central_unidade_controle_0_0_arch: ARCHITECTURE IS "design_central_unidade_controle_0_0,unidade_controle,{x_ipProduct=Vivado 2018.2,x_ipVendor=xilinx.com,x_ipLibrary=module_ref,x_ipName=unidade_controle,x_ipVersion=1.0,x_ipCoreRevision=1,x_ipLanguage=VHDL,x_ipSimLanguage=MIXED}";
  ATTRIBUTE IP_DEFINITION_SOURCE : STRING;
  ATTRIBUTE IP_DEFINITION_SOURCE OF design_central_unidade_controle_0_0_arch: ARCHITECTURE IS "module_ref";
  ATTRIBUTE X_INTERFACE_INFO : STRING;
  ATTRIBUTE X_INTERFACE_PARAMETER : STRING;
  ATTRIBUTE X_INTERFACE_PARAMETER OF clk: SIGNAL IS "XIL_INTERFACENAME clk, FREQ_HZ 100000000, PHASE 0.000";
  ATTRIBUTE X_INTERFACE_INFO OF clk: SIGNAL IS "xilinx.com:signal:clock:1.0 clk CLK";
BEGIN
  U0 : unidade_controle
    PORT MAP (
      clk => clk,
      stemp => stemp,
      dtemp => dtemp,
      z1 => z1,
      z2 => z2,
      z3 => z3,
      z4 => z4,
      alarme => alarme,
      esp32 => esp32,
      seg => seg
    );
END design_central_unidade_controle_0_0_arch;
