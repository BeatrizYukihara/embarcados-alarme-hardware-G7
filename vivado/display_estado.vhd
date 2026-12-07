-- mostra o estado da central no display da basys 3
-- d = desarmada, A = armada, U = disparo (slide "indicacao e acionamento")
-- so o digito da direita acende, os outros ficam apagados
library ieee;
use ieee.std_logic_1164.all;

entity display_estado is
  port (
    clk       : in  std_logic;
    armada    : in  std_logic;                     -- chave de arme (seg)
    disparo   : in  std_logic;                     -- alarme da Zona_Geral
    segmentos : out std_logic_vector(6 downto 0);  -- gfedcba, ativo em 0
    ponto     : out std_logic;
    anodos    : out std_logic_vector(3 downto 0)   -- ativo em 0
  );
end entity;

architecture rtl of display_estado is
  constant L_D : std_logic_vector(6 downto 0) := "0100001";
  constant L_A : std_logic_vector(6 downto 0) := "0001000";
  constant L_U : std_logic_vector(6 downto 0) := "1000001";

  signal arm_s, disp_s : std_logic_vector(1 downto 0) := "00";
  signal letra : std_logic_vector(6 downto 0) := L_D;
begin
  process(clk)
  begin
    if rising_edge(clk) then
      arm_s  <= arm_s(0) & armada;
      disp_s <= disp_s(0) & disparo;

      if disp_s(1) = '1' then
        letra <= L_U;
      elsif arm_s(1) = '1' then
        letra <= L_A;
      else
        letra <= L_D;
      end if;
    end if;
  end process;

  segmentos <= letra;
  ponto     <= '1';
  anodos    <= "1110";
end architecture;
