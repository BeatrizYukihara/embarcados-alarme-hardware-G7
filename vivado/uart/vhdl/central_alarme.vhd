-- mef central do alarme (G7)
-- estados: 0 desarmada, 1 armando, 2 armada, 3 atraso, 4 disparo
-- origem da ultima mudanca: 1 esp, 2 botao, 3 chave, 4 tempo
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity central_alarme is
  generic (
    CLK_HZ     : positive := 100000000;
    T_SAIDA_S  : natural  := 10;
    ATRASO_SO_Z1 : boolean := true;  -- true: so a zona 1 (porta de entrada) espera o atraso
    DEBOUNCE_MS: positive := 20
  );
  port (
    clk          : in  std_logic;
    rst          : in  std_logic;
    SW_ARME      : in  std_logic;
    BTN_DESARME  : in  std_logic;
    BTN_DESARME_N: in  std_logic;
    PED_ARMAR    : in  std_logic;
    PED_DESARMAR : in  std_logic;
    AL_Z         : in  std_logic_vector(3 downto 0);
    SEL_ATRASO   : in  std_logic_vector(1 downto 0);
    ESP_INDISP   : in  std_logic;

    CENTRAL_ARMADA : out std_logic;
    CENTRAL_EST  : out std_logic_vector(2 downto 0);
    ORIGEM       : out std_logic_vector(2 downto 0);
    ATRASO_S     : out std_logic_vector(6 downto 0);
    SIRENE       : out std_logic;
    CM_CERCA     : out std_logic;
    CM_ESTROBO   : out std_logic;
    LED_ARMANDO  : out std_logic;
    seg          : out std_logic_vector(6 downto 0);
    dp           : out std_logic;
    an           : out std_logic_vector(3 downto 0)
  );
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_INFO of rst : signal is "xilinx.com:signal:reset:1.0 rst RST";
  attribute X_INTERFACE_PARAMETER of rst : signal is "POLARITY ACTIVE_HIGH";
end entity;

architecture rtl of central_alarme is
  type estado_t is (DESARMADA, ARMANDO, ARMADA, ATRASO, DISPARO);
  signal est : estado_t := DESARMADA;

  constant DIV_MS : positive := CLK_HZ / 1000;
  signal div     : unsigned(19 downto 0) := (others => '0');
  signal tick_ms : std_logic := '0';
  signal ms_cnt  : unsigned(9 downto 0) := (others => '0');
  signal tick_s  : std_logic := '0';

  signal sw_s, bt_s, btn_s : std_logic_vector(1 downto 0) := (others => '0');
  signal sw_f, bt_f, sw_ant, bt_ant : std_logic := '0';
  signal sw_cnt, bt_cnt : unsigned(7 downto 0) := (others => '0');
  signal arma_chave, desarma_chave, desarma_botao : std_logic;

  signal al_ant   : std_logic_vector(3 downto 0) := (others => '0');
  signal al_novo  : std_logic;
  signal t_atraso   : unsigned(6 downto 0);
  signal resta    : unsigned(6 downto 0) := (others => '0');
  signal r_origem : std_logic_vector(2 downto 0) := "000";
  signal pisca    : std_logic := '0';
  signal est_num  : std_logic_vector(2 downto 0);
  signal novo_z1, novo_outra : std_logic;
begin
  -- base de tempo
  process (clk)
  begin
    if rising_edge(clk) then
      tick_ms <= '0';
      tick_s  <= '0';
      if rst = '1' then
        div <= (others => '0');
        ms_cnt <= (others => '0');
      elsif div = DIV_MS - 1 then
        div <= (others => '0');
        tick_ms <= '1';
        if ms_cnt = 999 then
          ms_cnt <= (others => '0');
          tick_s <= '1';
        else
          ms_cnt <= ms_cnt + 1;
        end if;
      else
        div <= div + 1;
      end if;
    end if;
  end process;
  pisca <= ms_cnt(9);

  -- chave de arme e botao de desarme: sincroniza e filtra
  process (clk)
  begin
    if rising_edge(clk) then
      sw_s  <= sw_s(0) & SW_ARME;
      btn_s <= btn_s(0) & (BTN_DESARME or not BTN_DESARME_N);
      if rst = '1' then
        sw_cnt <= (others => '0');
        bt_cnt <= (others => '0');
        sw_f <= sw_s(1);  sw_ant <= sw_s(1);
        bt_f <= '0';      bt_ant <= '0';
      else
        sw_ant <= sw_f;
        bt_ant <= bt_f;
        if sw_s(1) = sw_f then
          sw_cnt <= (others => '0');
        elsif tick_ms = '1' then
          if sw_cnt = DEBOUNCE_MS then
            sw_f <= sw_s(1);
            sw_cnt <= (others => '0');
          else
            sw_cnt <= sw_cnt + 1;
          end if;
        end if;
        if btn_s(1) = bt_f then
          bt_cnt <= (others => '0');
        elsif tick_ms = '1' then
          if bt_cnt = DEBOUNCE_MS then
            bt_f <= btn_s(1);
            bt_cnt <= (others => '0');
          else
            bt_cnt <= bt_cnt + 1;
          end if;
        end if;
      end if;
    end if;
  end process;
  arma_chave    <= sw_f and not sw_ant;
  desarma_chave <= sw_ant and not sw_f;
  desarma_botao <= bt_f and not bt_ant;

  with SEL_ATRASO select t_atraso <=
    to_unsigned(0, 7)   when "00",
    to_unsigned(15, 7)  when "01",
    to_unsigned(60, 7)  when "10",
    to_unsigned(120, 7) when others;

  al_novo    <= '1' when (AL_Z and not al_ant) /= "0000" else '0';
  novo_z1    <= AL_Z(0) and not al_ant(0);
  novo_outra <= '1' when (AL_Z(3 downto 1) and not al_ant(3 downto 1)) /= "000" else '0';

  -- mef
  process (clk)
  begin
    if rising_edge(clk) then
      if rst = '1' then
        est      <= DESARMADA;
        r_origem <= "000";
        resta    <= (others => '0');
        al_ant   <= (others => '0');
      else
        al_ant <= AL_Z;
        if tick_s = '1' and resta /= 0 then
          resta <= resta - 1;
        end if;

        if (desarma_botao = '1' or desarma_chave = '1' or PED_DESARMAR = '1')
           and est /= DESARMADA then
          est <= DESARMADA;
          if desarma_botao = '1' then r_origem <= "010";
          elsif desarma_chave = '1' then r_origem <= "011";
          else r_origem <= "001";
          end if;
        else
          case est is
            when DESARMADA =>
              if arma_chave = '1' or PED_ARMAR = '1' then
                resta <= to_unsigned(T_SAIDA_S, 7);
                est   <= ARMANDO;
                if arma_chave = '1' then r_origem <= "011"; else r_origem <= "001"; end if;
              end if;

            when ARMANDO =>
              if resta = 0 then
                est <= ARMADA;
                r_origem <= "100";
              end if;

            when ARMADA =>
              if al_novo = '1' then
                if t_atraso = 0 or (ATRASO_SO_Z1 and novo_z1 = '0') then
                  est <= DISPARO;
                else
                  resta <= t_atraso;
                  est   <= ATRASO;
                end if;
                r_origem <= "100";
              end if;

            when ATRASO =>
              if resta = 0 or (ATRASO_SO_Z1 and novo_outra = '1') then
                est <= DISPARO;
                r_origem <= "100";
              end if;

            when DISPARO =>
              null;
          end case;
        end if;
      end if;
    end if;
  end process;

  with est select est_num <=
    "000" when DESARMADA,
    "001" when ARMANDO,
    "010" when ARMADA,
    "011" when ATRASO,
    "100" when DISPARO;

  CENTRAL_EST    <= est_num;
  CENTRAL_ARMADA <= '1' when est = ARMADA or est = ATRASO or est = DISPARO else '0';
  ORIGEM         <= r_origem;
  ATRASO_S       <= std_logic_vector(t_atraso);
  SIRENE         <= '1' when est = DISPARO else '0';
  CM_CERCA       <= '1' when est = DISPARO else '0';
  CM_ESTROBO     <= '1' when est = DISPARO else '0';
  LED_ARMANDO    <= '1' when est = ARMANDO or est = ATRASO else '0';

  u_disp : entity work.display_central
    port map (
      clk => clk, tick_ms => tick_ms, estado => est_num, resta => std_logic_vector(resta),
      pisca => pisca, ponto => ESP_INDISP, seg => seg, dp => dp, an => an);
end architecture;
