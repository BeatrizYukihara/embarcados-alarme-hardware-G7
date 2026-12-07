library ieee;
use ieee.std_logic_1164.all;

entity tb_display_estado is
end entity;

architecture sim of tb_display_estado is
  signal clk, armada, disparo, ponto : std_logic := '0';
  signal segmentos : std_logic_vector(6 downto 0);
  signal anodos    : std_logic_vector(3 downto 0);
  signal fim : boolean := false;
  signal erros : natural := 0;
begin
  clk <= not clk after 5 ns when not fim;

  dut : entity work.display_estado
    port map (clk, armada, disparo, segmentos, ponto, anodos);

  process
    procedure espera_confere(esperado : std_logic_vector(6 downto 0); nome : string) is
    begin
      for i in 1 to 5 loop wait until rising_edge(clk); end loop;
      wait for 1 ns;
      if segmentos /= esperado or anodos /= "1110" then
        erros <= erros + 1;
        report "erro em " & nome severity error;
      end if;
    end procedure;
  begin
    espera_confere("0100001", "desarmada (d)");
    armada <= '1';
    espera_confere("0001000", "armada (A)");
    disparo <= '1';
    espera_confere("1000001", "disparo (U)");
    armada <= '0';
    espera_confere("1000001", "disparo tem prioridade");
    disparo <= '0';
    espera_confere("0100001", "volta para d");
    wait for 1 ns;
    report "fim: " & integer'image(erros) & " erros";
    fim <= true;
    wait;
  end process;
end architecture;
