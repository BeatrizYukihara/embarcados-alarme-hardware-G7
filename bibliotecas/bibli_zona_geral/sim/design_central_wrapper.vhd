--Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2018.2 (win64) Build 2258646 Thu Jun 14 20:03:12 MDT 2018
--Date        : Wed Dec  2 18:06:50 2026
--Host        : 231226-P06SISTD running 64-bit major release  (build 9200)
--Command     : generate_target design_central_wrapper.bd
--Design      : design_central_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity design_central_wrapper is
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
end design_central_wrapper;

architecture STRUCTURE of design_central_wrapper is
  component design_central is
  port (
    z1 : in STD_LOGIC;
    z2 : in STD_LOGIC;
    z3 : in STD_LOGIC;
    z4 : in STD_LOGIC;
    seg : in STD_LOGIC;
    clk : in STD_LOGIC;
    dtemp : out STD_LOGIC;
    stemp : out STD_LOGIC;
    ajuste : in STD_LOGIC_VECTOR ( 1 downto 0 );
    alarme : out STD_LOGIC;
    disparo : out STD_LOGIC;
    an : out STD_LOGIC_VECTOR ( 3 downto 0 )
  );
  end component design_central;
begin
design_central_i: component design_central
     port map (
      ajuste(1 downto 0) => ajuste(1 downto 0),
      alarme => alarme,
      an(3 downto 0) => an(3 downto 0),
      clk => clk,
      disparo => disparo,
      dtemp => dtemp,
      seg => seg,
      stemp => stemp,
      z1 => z1,
      z2 => z2,
      z3 => z3,
      z4 => z4
    );
end STRUCTURE;
