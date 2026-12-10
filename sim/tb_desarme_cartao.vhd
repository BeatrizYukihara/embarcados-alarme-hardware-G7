-- tb: rc522 simulado -> desarme_cartao -> central_alarme
-- ghdl: bibli_cartao/src/rfid_lib/*.vhd, vivado/uart/vhdl/{display_central,central_alarme,desarme_cartao}.vhd e este arquivo
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_desarme_cartao is
end entity;

architecture sim of tb_desarme_cartao is
  type bytes_t is array (0 to 7) of std_logic_vector(7 downto 0);

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal fim : boolean := false;

  signal btn_cartao, btn_chaveiro : std_logic := '0';
  signal cs_n, sck, mosi, miso, rst_n : std_logic;
  signal pulso, tag_ok, tag_negada, leitor_ok : std_logic;
  signal an_t   : std_logic_vector(3 downto 0) := "1111";
  signal dp_out : std_logic;

  signal sw_arme : std_logic := '0';
  signal est     : std_logic_vector(2 downto 0);
  signal origem  : std_logic_vector(2 downto 0);
  signal armada  : std_logic;

  -- tag que esta na antena
  signal presente : boolean := false;
  signal uid_tag  : std_logic_vector(31 downto 0) := (others => '0');
  signal pulsos   : natural := 0;
  signal erros    : natural := 0;
begin
  clk <= not clk after 5 ns when not fim;

  dut: entity work.desarme_cartao
    generic map (PULSO_MS => 30, CADASTRO_MS => 200)
    port map (
      clk => clk, rst => rst, btn_cartao => btn_cartao, btn_chaveiro => btn_chaveiro,
      rc522_cs_n => cs_n, rc522_sck => sck, rc522_mosi => mosi, rc522_miso => miso,
      rc522_rst_n => rst_n, an_in => an_t, dp_in => '1', dp_out => dp_out,
      pulso_desarme => pulso, tag_ok => tag_ok,
      tag_negada => tag_negada, leitor_ok => leitor_ok);

  central: entity work.central_alarme
    generic map (T_SAIDA_S => 0)
    port map (
      clk => clk, rst => rst, SW_ARME => sw_arme, BTN_DESARME => pulso, BTN_DESARME_N => '1',
      PED_ARMAR => '0', PED_DESARMAR => '0', AL_Z => "0000", SEL_ATRASO => "00",
      ESP_INDISP => '0', CENTRAL_ARMADA => armada, CENTRAL_EST => est, ORIGEM => origem,
      ATRASO_S => open, SIRENE => open, CM_ESTROBO => open,
      LED_ARMANDO => open, seg => open, dp => open, an => open);

  conta: process (pulso)
  begin
    if rising_edge(pulso) then pulsos <= pulsos + 1; end if;
  end process;

  -- modelo simples do rc522 (escravo spi modo 0)
  rc522: process
    variable rx      : std_logic_vector(15 downto 0);
    variable tx      : std_logic_vector(7 downto 0);
    variable addr    : integer;
    variable leitura : boolean;
    variable fifo_in : bytes_t;
    variable n_in    : integer := 0;
    variable resp    : bytes_t;
    variable n_resp, i_resp : integer := 0;
    variable irq     : std_logic_vector(7 downto 0) := x"00";
    variable u       : std_logic_vector(31 downto 0);
  begin
    miso <= '0';
    wait until falling_edge(cs_n);
    rx := (others => '0');
    for b in 0 to 15 loop
      wait until rising_edge(sck);
      rx := rx(14 downto 0) & mosi;
      if b = 7 then
        leitura := rx(7) = '1';
        addr := to_integer(unsigned(rx(6 downto 1)));
        tx := x"00";
        if leitura then
          case addr is
            when 16#37# => tx := x"92";
            when 16#14# => tx := x"83";
            when 16#04# => tx := irq;
            when 16#06# => tx := x"00";
            when 16#0A# => tx := std_logic_vector(to_unsigned(n_resp - i_resp, 8));
            when 16#09# =>
              if i_resp < n_resp then tx := resp(i_resp); i_resp := i_resp + 1; end if;
            when others => null;
          end case;
        end if;
      end if;
      wait until falling_edge(sck);
      if b >= 7 and b < 15 then
        miso <= tx(14 - b);
      end if;
    end loop;
    wait until rising_edge(cs_n);
    if not leitura then
      case addr is
        when 16#0A# => if rx(7) = '1' then n_in := 0; end if;
        when 16#09# => if n_in < 8 then fifo_in(n_in) := rx(7 downto 0); n_in := n_in + 1; end if;
        when 16#04# => irq := x"00";
        when 16#01# =>
          if rx(3 downto 0) = x"C" then  -- transceive
            n_resp := 0; i_resp := 0; irq := x"01";
            if presente and n_in = 1 and fifo_in(0) = x"52" then
              resp(0) := x"04"; resp(1) := x"00"; n_resp := 2; irq := x"20";
            elsif presente and n_in = 2 and fifo_in(0) = x"93" and fifo_in(1) = x"20" then
              u := uid_tag;
              resp(0) := u(31 downto 24); resp(1) := u(23 downto 16);
              resp(2) := u(15 downto 8);  resp(3) := u(7 downto 0);
              resp(4) := u(31 downto 24) xor u(23 downto 16) xor u(15 downto 8) xor u(7 downto 0);
              n_resp := 5; irq := x"20";
            end if;
          end if;
        when others => null;
      end case;
    end if;
  end process;

  teste: process
    procedure confere(c : boolean; msg : string) is
    begin
      if c then
        report "ok   " & msg;
      else
        report "FALHA " & msg severity error;
        erros <= erros + 1;
      end if;
    end procedure;
    procedure espera_ms(n : natural) is
    begin
      wait for n * 1 ms;
    end procedure;
    variable p0 : natural;
    -- le o 2o e o 3o ponto: '1' = aceso
    procedure le_pontos(variable p2, p3 : out std_logic) is
    begin
      an_t <= "1011"; wait for 20 ns; p2 := not dp_out;
      an_t <= "1101"; wait for 20 ns; p3 := not dp_out;
      an_t <= "1111";
    end procedure;
    variable p2, p3, pa : std_logic;
  begin
    wait for 100 ns;
    rst <= '0';
    wait until leitor_ok = '1' for 300 ms;
    confere(leitor_ok = '1', "leitor inicializou");

    sw_arme <= '1';
    espera_ms(40);
    confere(est = "010", "central armada pela chave");

    -- tag desconhecida
    uid_tag <= x"DEADBEEF"; presente <= true;
    espera_ms(40);
    confere(tag_negada = '1', "tag desconhecida negada");
    le_pontos(p2, p3);
    confere(p2 = '1' and p3 = '0', "2o ponto aceso com tag na antena");
    confere(pulsos = 0 and est = "010", "tag desconhecida nao desarma");
    presente <= false;
    espera_ms(60);
    le_pontos(p2, p3);
    confere(p2 = '0' and p3 = '0', "pontos apagados sem tag");

    -- cartao cadastrado
    uid_tag <= x"7B8B7193"; presente <= true;
    espera_ms(80);
    confere(pulsos = 1, "cartao gera um pulso");
    confere(est = "000" and origem = "010", "cartao desarmou a central");

    -- cartao continua na antena e a central e armada de novo
    sw_arme <= '0'; espera_ms(40); sw_arme <= '1'; espera_ms(80);
    confere(est = "010" and pulsos = 1, "cartao parado na antena nao desarma de novo");
    presente <= false;
    espera_ms(60);

    -- chaveiro
    uid_tag <= x"1F20D948"; presente <= true;
    espera_ms(80);
    confere(pulsos = 2 and est = "000", "chaveiro desarmou");
    presente <= false;
    espera_ms(60);

    -- cadastro: segura BTNR e aproxima uma tag nova
    sw_arme <= '0'; espera_ms(40); sw_arme <= '1'; espera_ms(40);
    btn_cartao <= '1'; espera_ms(20);
    le_pontos(pa, p3);
    espera_ms(256);
    le_pontos(p2, p3);
    confere(pa /= p2 and p3 = '0', "2o ponto pisca esperando a tag");
    uid_tag <= x"CAFE0001"; presente <= true;
    espera_ms(60);
    confere(pulsos = 2 and est = "010", "cadastrar nao desarma");
    btn_cartao <= '0';
    presente <= false;
    espera_ms(60);
    le_pontos(p2, p3);
    confere(p2 = '1' and p3 = '1', "2o e 3o pontos depois do cadastro");
    espera_ms(200);
    le_pontos(p2, p3);
    confere(p2 = '0' and p3 = '0', "aviso de cadastro apaga sozinho");

    uid_tag <= x"7B8B7193"; presente <= true;
    espera_ms(60);
    confere(pulsos = 2 and est = "010" and tag_negada = '1', "cartao antigo perdeu o lugar");
    presente <= false;
    espera_ms(60);

    uid_tag <= x"CAFE0001"; presente <= true;
    espera_ms(80);
    confere(pulsos = 3 and est = "000", "tag cadastrada desarma");
    presente <= false;

    if erros = 0 then
      report "RESULTADO: todos os testes passaram";
    else
      report "RESULTADO: " & integer'image(erros) & " falhas" severity error;
    end if;
    fim <= true;
    wait;
  end process;
end architecture;
