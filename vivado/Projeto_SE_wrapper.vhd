--Copyright 1986-2018 Xilinx, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2018.2 (win64) Build 2258646 Thu Jun 14 20:03:12 MDT 2018
--Date        : Mon Dec  7 17:47:47 2026
--Host        : 231233-P06COMP2 running 64-bit major release  (build 9200)
--Command     : generate_target Projeto_SE_wrapper.bd
--Design      : Projeto_SE_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity Projeto_SE_wrapper is
  port (
    alarme : out STD_LOGIC;
    buzzer : out STD_LOGIC;
    central : in STD_LOGIC;
    clk : in STD_LOGIC;
    degradacao_zona_1 : out STD_LOGIC;
    degradacao_zona_2 : out STD_LOGIC;
    degradacao_zona_3 : out STD_LOGIC;
    degradacao_zona_4 : out STD_LOGIC;
    disparo : out STD_LOGIC;
    dtemp : out STD_LOGIC;
    entrada_echo_ultrassonico : in STD_LOGIC;
    entrada_sensor_PIR : in STD_LOGIC;
    entrada_sensor_capacitivo : in STD_LOGIC;
    entrada_sensor_forca : in STD_LOGIC;
    entrada_sensor_microfone : in STD_LOGIC;
    entrada_sensor_optico : in STD_LOGIC;
    entrada_sensor_reed : in STD_LOGIC;
    entrada_sensor_vibracao : in STD_LOGIC;
    falha_zona_1 : in STD_LOGIC;
    falha_zona_2 : in STD_LOGIC;
    falha_zona_3 : in STD_LOGIC;
    falha_zona_4 : in STD_LOGIC;
    reset_geral : in STD_LOGIC;
    reset_posicao_ultrassonico : in STD_LOGIC;
    seg : in STD_LOGIC;
    sensor_capacitivo_alarme : out STD_LOGIC;
    sensor_forca_alarme : out STD_LOGIC;
    sensor_magnetico_alarme : out STD_LOGIC;
    sensor_microfone_alarme : out STD_LOGIC;
    sensor_optico_alarme : out STD_LOGIC;
    sensor_pir_alarme : out STD_LOGIC;
    sensor_ultrassonico_alarme : out STD_LOGIC_VECTOR ( 0 to 0 );
    sensor_vibracao_alarme : out STD_LOGIC;
    stemp : out STD_LOGIC;
    tempo_zona_geral : in STD_LOGIC_VECTOR ( 1 downto 0 );
    trigger_0 : out STD_LOGIC;
    zona_1_habilitada : in STD_LOGIC;
    zona_2_habilitada : in STD_LOGIC;
    zona_3_habilitada : in STD_LOGIC;
    zona_4_habilitada : in STD_LOGIC
  );
end Projeto_SE_wrapper;

architecture STRUCTURE of Projeto_SE_wrapper is
  component Projeto_SE is
  port (
    reset_geral : in STD_LOGIC;
    central : in STD_LOGIC;
    degradacao_zona_1 : out STD_LOGIC;
    degradacao_zona_2 : out STD_LOGIC;
    degradacao_zona_3 : out STD_LOGIC;
    degradacao_zona_4 : out STD_LOGIC;
    alarme : out STD_LOGIC;
    falha_zona_2 : in STD_LOGIC;
    falha_zona_3 : in STD_LOGIC;
    falha_zona_4 : in STD_LOGIC;
    zona_2_habilitada : in STD_LOGIC;
    zona_3_habilitada : in STD_LOGIC;
    zona_4_habilitada : in STD_LOGIC;
    sensor_pir_alarme : out STD_LOGIC;
    entrada_sensor_PIR : in STD_LOGIC;
    entrada_echo_ultrassonico : in STD_LOGIC;
    reset_posicao_ultrassonico : in STD_LOGIC;
    sensor_forca_alarme : out STD_LOGIC;
    entrada_sensor_forca : in STD_LOGIC;
    zona_1_habilitada : in STD_LOGIC;
    sensor_optico_alarme : out STD_LOGIC;
    entrada_sensor_optico : in STD_LOGIC;
    falha_zona_1 : in STD_LOGIC;
    seg : in STD_LOGIC;
    disparo : out STD_LOGIC;
    dtemp : out STD_LOGIC;
    stemp : out STD_LOGIC;
    clk : in STD_LOGIC;
    tempo_zona_geral : in STD_LOGIC_VECTOR ( 1 downto 0 );
    trigger_0 : out STD_LOGIC;
    entrada_sensor_vibracao : in STD_LOGIC;
    sensor_vibracao_alarme : out STD_LOGIC;
    entrada_sensor_microfone : in STD_LOGIC;
    sensor_microfone_alarme : out STD_LOGIC;
    entrada_sensor_reed : in STD_LOGIC;
    sensor_magnetico_alarme : out STD_LOGIC;
    entrada_sensor_capacitivo : in STD_LOGIC;
    sensor_capacitivo_alarme : out STD_LOGIC;
    sensor_ultrassonico_alarme : out STD_LOGIC_VECTOR ( 0 to 0 );
    buzzer : out STD_LOGIC
  );
  end component Projeto_SE;
begin
Projeto_SE_i: component Projeto_SE
     port map (
      alarme => alarme,
      buzzer => buzzer,
      central => central,
      clk => clk,
      degradacao_zona_1 => degradacao_zona_1,
      degradacao_zona_2 => degradacao_zona_2,
      degradacao_zona_3 => degradacao_zona_3,
      degradacao_zona_4 => degradacao_zona_4,
      disparo => disparo,
      dtemp => dtemp,
      entrada_echo_ultrassonico => entrada_echo_ultrassonico,
      entrada_sensor_PIR => entrada_sensor_PIR,
      entrada_sensor_capacitivo => entrada_sensor_capacitivo,
      entrada_sensor_forca => entrada_sensor_forca,
      entrada_sensor_microfone => entrada_sensor_microfone,
      entrada_sensor_optico => entrada_sensor_optico,
      entrada_sensor_reed => entrada_sensor_reed,
      entrada_sensor_vibracao => entrada_sensor_vibracao,
      falha_zona_1 => falha_zona_1,
      falha_zona_2 => falha_zona_2,
      falha_zona_3 => falha_zona_3,
      falha_zona_4 => falha_zona_4,
      reset_geral => reset_geral,
      reset_posicao_ultrassonico => reset_posicao_ultrassonico,
      seg => seg,
      sensor_capacitivo_alarme => sensor_capacitivo_alarme,
      sensor_forca_alarme => sensor_forca_alarme,
      sensor_magnetico_alarme => sensor_magnetico_alarme,
      sensor_microfone_alarme => sensor_microfone_alarme,
      sensor_optico_alarme => sensor_optico_alarme,
      sensor_pir_alarme => sensor_pir_alarme,
      sensor_ultrassonico_alarme(0) => sensor_ultrassonico_alarme(0),
      sensor_vibracao_alarme => sensor_vibracao_alarme,
      stemp => stemp,
      tempo_zona_geral(1 downto 0) => tempo_zona_geral(1 downto 0),
      trigger_0 => trigger_0,
      zona_1_habilitada => zona_1_habilitada,
      zona_2_habilitada => zona_2_habilitada,
      zona_3_habilitada => zona_3_habilitada,
      zona_4_habilitada => zona_4_habilitada
    );
end STRUCTURE;
