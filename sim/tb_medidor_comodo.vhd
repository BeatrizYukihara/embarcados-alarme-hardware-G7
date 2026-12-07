-- compara o Medidor_Comodo novo (com registrador) com o original
-- mesma sequencia de leituras nos dois; as saidas tem que bater
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_medidor_comodo is
end entity;

architecture sim of tb_medidor_comodo is
  constant T    : time := 10 ns;
  constant HOLD : natural := 300;

  signal clk, reset, valido : std_logic := '0';
  signal cont2 : std_logic_vector(31 downto 0) := (others => '0');

  signal base_a, base_b : std_logic_vector(31 downto 0);
  signal rod_a, rod_b   : std_logic_vector(1 downto 0);
  signal cal_a, cal_b, al_a, al_b : std_logic;

  signal erros, checagens : natural := 0;
  signal fim : boolean := false;
  signal disparos : natural := 0;
begin
  process(al_b) begin
    if rising_edge(al_b) then disparos <= disparos + 1; end if;
  end process;

  clk <= not clk after T/2 when not fim;

  ant : entity work.Medidor_Comodo_orig
    generic map (HOLD_CICLOS => HOLD)
    port map (clk, reset, cont2, valido, base_a, rod_a, cal_a, al_a);

  novo : entity work.Medidor_Comodo
    generic map (HOLD_CICLOS => HOLD)
    port map (clk, reset, cont2, valido, base_b, rod_b, cal_b, al_b);

  process
    procedure confere(nome : string) is
    begin
      checagens <= checagens + 1;
      if base_a /= base_b or cal_a /= cal_b or al_a /= al_b then
        erros <= erros + 1;
        report "diferenca em " & nome & ": base " &
          integer'image(to_integer(unsigned(base_a))) & "/" &
          integer'image(to_integer(unsigned(base_b))) &
          " cal " & std_logic'image(cal_a) & "/" & std_logic'image(cal_b) &
          " alerta " & std_logic'image(al_a) & "/" & std_logic'image(al_b)
          severity error;
      end if;
    end procedure;

    -- uma leitura do sensor, depois espera 1000 ciclos (confere no meio e no fim)
    procedure leitura(c : natural; nome : string) is
    begin
      cont2  <= std_logic_vector(to_unsigned(c, 32));
      valido <= '1';
      wait until rising_edge(clk);
      valido <= '0';
      for i in 1 to 100 loop wait until rising_edge(clk); end loop;
      confere(nome & " +100");
      for i in 1 to 900 loop wait until rising_edge(clk); end loop;
      confere(nome & " +1000");
    end procedure;

    procedure pulso_reset is
    begin
      reset <= '1';
      wait until rising_edge(clk);
      reset <= '0';
      for i in 1 to 10 loop wait until rising_edge(clk); end loop;
    end procedure;
  begin
    for i in 1 to 5 loop wait until rising_edge(clk); end loop;

    -- 1) calibracao estavel (~100 cm = 588235 ciclos)
    leitura(588000, "cal1");
    leitura(590000, "cal2");
    leitura(586000, "cal3");
    assert cal_b = '1' report "nao calibrou" severity error;

    -- 2) monitorando: leituras normais nao disparam
    leitura(589000, "normal1");
    leitura(587000, "normal2");

    -- 3) alguem passa: 2 leituras abaixo de 87,5 % disparam
    leitura(400000, "intrusao1");
    leitura(400000, "intrusao2");
    leitura(588000, "volta");
    leitura(588000, "volta2");

    -- 4) leituras fora da faixa sao ignoradas
    leitura(5000, "curta");
    leitura(3000000, "longa");

    -- 5) reset e calibracao instavel (diferenca > 12,5 %) recomeca
    pulso_reset;
    confere("reset");
    leitura(588000, "inst1");
    leitura(300000, "inst2");
    leitura(590000, "inst3");
    assert cal_b = '0' report "calibrou com leituras instaveis" severity error;

    -- 6) calibra de novo com leitura fora da faixa no meio
    leitura(200000, "cal_b1");
    leitura(1, "cal_fora");
    leitura(201000, "cal_b2");
    leitura(199500, "cal_b3");
    leitura(199000, "mon_b1");
    leitura(150000, "intr_b1");
    leitura(150000, "intr_b2");
    leitura(150000, "intr_b3");
    leitura(199000, "mon_b2");

    -- 7) uma leitura baixa isolada nao dispara (CONFIRMA = 2)
    leitura(150000, "isolada");
    leitura(199000, "mon_b3");

    report "fim: " & integer'image(checagens) & " checagens, " &
           integer'image(erros) & " erros, " & integer'image(disparos) & " disparos";
    fim <= true;
    wait;
  end process;
end architecture;
