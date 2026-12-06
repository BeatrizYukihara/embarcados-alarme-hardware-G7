--Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2018.2 (win64) Build 2258646 Thu Jun 14 20:03:12 MDT 2018
--Date        : Wed Dec  2 18:06:50 2026
--Host        : 231226-P06SISTD running 64-bit major release  (build 9200)
--Command     : generate_target design_central.bd
--Design      : design_central
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity design_central is
  port (
    ajuste : in STD_LOGIC_VECTOR ( 1 downto 0 );
    alarme : out STD_LOGIC;
    an : out STD_LOGIC_VECTOR ( 3 downto 0 );
    clk : in STD_LOGIC;
    disparo : out STD_LOGIC;
    dtemp : out STD_LOGIC;
    seg : in STD_LOGIC;
    stemp : out STD_LOGIC;
    z1 : in STD_LOGIC;
    z2 : in STD_LOGIC;
    z3 : in STD_LOGIC;
    z4 : in STD_LOGIC
  );
  attribute CORE_GENERATION_INFO : string;
  attribute CORE_GENERATION_INFO of design_central : entity is "design_central,IP_Integrator,{x_ipVendor=xilinx.com,x_ipLibrary=BlockDiagram,x_ipName=design_central,x_ipVersion=1.00.a,x_ipLanguage=VHDL,numBlks=3,numReposBlks=3,numNonXlnxBlks=0,numHierBlks=0,maxHierDepth=0,numSysgenBlks=0,numHlsBlks=0,numHdlrefBlks=3,numPkgbdBlks=0,bdsource=USER,synth_mode=OOC_per_IP}";
  attribute HW_HANDOFF : string;
  attribute HW_HANDOFF of design_central : entity is "design_central.hwdef";
end design_central;

architecture STRUCTURE of design_central is
  component design_central_temporizador_0_0 is
  port (
    clk : in STD_LOGIC;
    dtemp : in STD_LOGIC;
    seg : in STD_LOGIC;
    stemp : out STD_LOGIC;
    ajuste : in STD_LOGIC_VECTOR ( 1 downto 0 )
  );
  end component design_central_temporizador_0_0;
  component design_central_Display_0_0 is
  port (
    an : out STD_LOGIC_VECTOR ( 3 downto 0 )
  );
  end component design_central_Display_0_0;
  component design_central_unidade_controle_0_0 is
  port (
    clk : in STD_LOGIC;
    stemp : in STD_LOGIC;
    dtemp : out STD_LOGIC;
    z1 : in STD_LOGIC;
    z2 : in STD_LOGIC;
    z3 : in STD_LOGIC;
    z4 : in STD_LOGIC;
    alarme : out STD_LOGIC;
    esp32 : out STD_LOGIC;
    seg : in STD_LOGIC
  );
  end component design_central_unidade_controle_0_0;
  signal Display_0_an : STD_LOGIC_VECTOR ( 3 downto 0 );
  signal ajuste_1 : STD_LOGIC_VECTOR ( 1 downto 0 );
  signal clk_1 : STD_LOGIC;
  signal seg_1 : STD_LOGIC;
  signal temporizador_0_stemp : STD_LOGIC;
  signal unidade_controle_0_alarme : STD_LOGIC;
  signal unidade_controle_0_dtemp : STD_LOGIC;
  signal unidade_controle_0_esp32 : STD_LOGIC;
  signal z1_1 : STD_LOGIC;
  signal z2_1 : STD_LOGIC;
  signal z3_1 : STD_LOGIC;
  signal z4_1 : STD_LOGIC;
begin
  ajuste_1(1 downto 0) <= ajuste(1 downto 0);
  alarme <= unidade_controle_0_alarme;
  an(3 downto 0) <= Display_0_an(3 downto 0);
  clk_1 <= clk;
  disparo <= unidade_controle_0_esp32;
  dtemp <= unidade_controle_0_dtemp;
  seg_1 <= seg;
  stemp <= temporizador_0_stemp;
  z1_1 <= z1;
  z2_1 <= z2;
  z3_1 <= z3;
  z4_1 <= z4;
Display_0: component design_central_Display_0_0
     port map (
      an(3 downto 0) => Display_0_an(3 downto 0)
    );
temporizador_0: component design_central_temporizador_0_0
     port map (
      ajuste(1 downto 0) => ajuste_1(1 downto 0),
      clk => clk_1,
      dtemp => unidade_controle_0_dtemp,
      seg => seg_1,
      stemp => temporizador_0_stemp
    );
unidade_controle_0: component design_central_unidade_controle_0_0
     port map (
      alarme => unidade_controle_0_alarme,
      clk => clk_1,
      dtemp => unidade_controle_0_dtemp,
      esp32 => unidade_controle_0_esp32,
      seg => seg_1,
      stemp => temporizador_0_stemp,
      z1 => z1_1,
      z2 => z2_1,
      z3 => z3_1,
      z4 => z4_1
    );
end STRUCTURE;
