-- desarme por cartao rfid (rc522) usando a bibli_cartao
-- cartao/chaveiro autorizado aproximado -> pulso de 100 ms em pulso_desarme
-- o pulso vai na entrada BTN_DESARME da central (mesmo caminho do botao da casa)
-- cadastro: segura BTNR (cartao) ou BTNL (chaveiro) e aproxima a tag
-- pontos do display (o resto do display continua sendo da central):
--   2o ponto aceso    = tem uma tag na antena (id lido)
--   2o ponto piscando = botao de cadastro apertado, esperando a tag
--   2o e 3o pontos    = tag cadastrada (fica 2 s)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity desarme_cartao is
  generic (
    CLK_HZ       : positive := 100000000;
    PULSO_MS     : positive := 100;
    CADASTRO_MS  : positive := 2000;
    UID_CARTAO   : std_logic_vector(31 downto 0) := x"7B8B7193";
    UID_CHAVEIRO : std_logic_vector(31 downto 0) := x"1F20D948"
  );
  port (
    clk           : in  std_logic;
    rst           : in  std_logic;
    btn_cartao    : in  std_logic;  -- BTNR
    btn_chaveiro  : in  std_logic;  -- BTNL
    rc522_cs_n    : out std_logic;
    rc522_sck     : out std_logic;
    rc522_mosi    : out std_logic;
    rc522_miso    : in  std_logic;
    rc522_rst_n   : out std_logic;
    an_in         : in  std_logic_vector(3 downto 0);  -- anodos da central
    dp_in         : in  std_logic;                     -- ponto da central
    dp_out        : out std_logic;                     -- vai no display_dp
    pulso_desarme : out std_logic;
    tag_ok        : out std_logic;
    tag_negada    : out std_logic;
    leitor_ok     : out std_logic
  );
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_INFO of rst : signal is "xilinx.com:signal:reset:1.0 rst RST";
  attribute X_INTERFACE_PARAMETER of rst : signal is "POLARITY ACTIVE_HIGH";
end entity;

architecture rtl of desarme_cartao is
  constant N_MS    : natural := CLK_HZ / 1000;
  constant N_PULSO : natural := N_MS * PULSO_MS;

  signal cad_cartao, cad_chaveiro, nada1, nada2 : std_logic;
  signal learn      : std_logic_vector(3 downto 0);
  signal autorizado : std_logic;
  signal uid_ok     : std_logic;
  signal aut_ant    : std_logic := '0';
  signal cadastrando: std_logic;
  signal cnt        : natural range 0 to N_PULSO := 0;

  signal div_ms     : natural range 0 to N_MS - 1 := 0;
  signal ms         : unsigned(9 downto 0) := (others => '0');
  signal t_cad      : natural range 0 to CADASTRO_MS := 0;
  signal cadastrou  : std_logic;
  signal pt2, pt3   : std_logic;
begin
  DB_R: entity work.btn_debounce
    port map (clk => clk, btn_in => btn_cartao, level => cad_cartao, rise => nada1);
  DB_L: entity work.btn_debounce
    port map (clk => clk, btn_in => btn_chaveiro, level => cad_chaveiro, rise => nada2);

  learn       <= "00" & cad_chaveiro & cad_cartao;  -- slot 0 cartao, slot 1 chaveiro
  cadastrando <= cad_cartao or cad_chaveiro;

  RFID: entity work.rfid_alarm_disarm
    generic map (
      N_UIDS => 2, UID_0 => UID_CARTAO, UID_1 => UID_CHAVEIRO,
      LATCH_ALARM => true, REQUIRE_NEW_TAP => true)
    port map (
      clk => clk,
      rc522_cs_n => rc522_cs_n, rc522_sck => rc522_sck,
      rc522_mosi => rc522_mosi, rc522_miso => rc522_miso, rc522_rst_n => rc522_rst_n,
      alarm_in => '0', alarm_out => open, learn => learn,
      uid => open, uid_valid => uid_ok, authorized => autorizado, denied => tag_negada,
      init_done => leitor_ok, card_seen => open, heartbeat => open,
      dbg0 => open, dbg1 => open, dbg2 => open);

  tag_ok <= autorizado;

  -- so a chegada da tag desarma (tag esquecida na antena nao desarma de novo)
  -- e cadastrar uma tag nova nao desarma
  process (clk)
  begin
    if rising_edge(clk) then
      aut_ant <= autorizado;
      if rst = '1' then
        cnt <= 0;
      elsif autorizado = '1' and aut_ant = '0' and cadastrando = '0' then
        cnt <= N_PULSO;
      elsif cnt /= 0 then
        cnt <= cnt - 1;
      end if;
    end if;
  end process;

  pulso_desarme <= '1' when cnt /= 0 else '0';

  -- a guarda grava o uid quando o botao esta apertado e tem uid valido
  cadastrou <= cadastrando and uid_ok;

  -- base de 1 ms: pisca do ponto e tempo do aviso de cadastro
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        div_ms <= 0;
        ms     <= (others => '0');
        t_cad  <= 0;
      else
        if div_ms = N_MS - 1 then
          div_ms <= 0;
          ms     <= ms + 1;
        else
          div_ms <= div_ms + 1;
        end if;
        if cadastrou = '1' then
          t_cad <= CADASTRO_MS;
        elsif div_ms = N_MS - 1 and t_cad /= 0 then
          t_cad <= t_cad - 1;
        end if;
      end if;
    end if;
  end process;

  -- '1' = ponto aceso
  pt2 <= '1' when t_cad /= 0 else
         '1' when uid_ok = '1' else
         ms(8) when cadastrando = '1' else
         '0';
  pt3 <= '1' when t_cad /= 0 else '0';

  -- dp e ativo em 0; an(2) = 2o digito da esquerda, an(1) = 3o
  dp_out <= '0' when (an_in(2) = '0' and pt2 = '1') or (an_in(1) = '0' and pt3 = '1') else
            dp_in;
end architecture;
