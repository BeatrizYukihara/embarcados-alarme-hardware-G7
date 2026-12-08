-- display: letra da central no digito da esquerda (d / A / U)
-- e contagem regressiva nos 3 da direita durante armando e atraso
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity display_central is
  port (
    clk     : in  std_logic;
    tick_ms : in  std_logic;
    estado  : in  std_logic_vector(2 downto 0);
    resta   : in  std_logic_vector(6 downto 0);
    pisca   : in  std_logic;
    ponto   : in  std_logic;
    seg     : out std_logic_vector(6 downto 0);
    dp      : out std_logic;
    an      : out std_logic_vector(3 downto 0)
  );
end entity;

architecture rtl of display_central is
  constant APAGA : std_logic_vector(6 downto 0) := "1111111";
  constant L_A   : std_logic_vector(6 downto 0) := "0001000";
  constant L_D   : std_logic_vector(6 downto 0) := "0100001";
  constant L_U   : std_logic_vector(6 downto 0) := "1000001";

  function digito(n : natural) return std_logic_vector is
  begin
    case n is
      when 0 => return "1000000";
      when 1 => return "1111001";
      when 2 => return "0100100";
      when 3 => return "0110000";
      when 4 => return "0011001";
      when 5 => return "0010010";
      when 6 => return "0000010";
      when 7 => return "1111000";
      when 8 => return "0000000";
      when others => return "0010000";
    end case;
  end function;

  signal sel : unsigned(1 downto 0) := (others => '0');
  signal n   : natural range 0 to 127;
  signal letra, d2, d1, d0 : std_logic_vector(6 downto 0);
  signal conta : boolean;
begin
  process (clk)
  begin
    if rising_edge(clk) then
      if tick_ms = '1' then
        sel <= sel + 1;
      end if;
    end if;
  end process;

  n <= to_integer(unsigned(resta));
  conta <= estado = "001" or estado = "011";

  with estado select letra <=
    L_D   when "000",
    L_A   when "010",
    L_A   when "011",
    L_U   when "100",
    APAGA when others;

  d2 <= digito(n / 100)        when conta and n >= 100 else APAGA;
  d1 <= digito((n / 10) mod 10) when conta and n >= 10 else APAGA;
  d0 <= digito(n mod 10)       when conta else APAGA;

  process (sel, letra, d2, d1, d0, estado, pisca, ponto)
  begin
    dp <= '1';
    case sel is
      when "11" =>
        an <= "0111";
        if estado = "001" and pisca = '1' then seg <= L_A;
        elsif estado = "001" then seg <= APAGA;
        else seg <= letra;
        end if;
      when "10" => an <= "1011"; seg <= d2;
      when "01" => an <= "1101"; seg <= d1;
      when others =>
        an <= "1110"; seg <= d0;
        dp <= not ponto;
    end case;
  end process;
end architecture;
