-- esp_link2: ponte fpga <-> esp32 por uart (115200 8n1) + reset da esp pelo pino en
-- quadro de 7 bytes: AA | tipo | id | d0 | d1 | d2 | crc8 (poli 0x07 sobre tipo..d2)
--
-- esp -> fpga
--   0x01 comando   id = cmd_id, d0 = comando, d1 = argumento
--        1 armar | 2 desarmar (recusado se DESARME_REMOTO = false) | 3 isolar mascara (d1[3:0])
--        4 pedir estado | 5 isolar zona (d1 = 1..4) | 6 reintegrar zona (d1 = 1..4)
--   0x02 heartbeat (1 por segundo)
-- fpga -> esp
--   0x10 status    d0 = armada|alarme|disparo|modo_deg|al[3:0]  d1 = deg[3:0]|hab[3:0]  d2 = 0000|f[3:0]
--   0x11 evento    d0 = deg|al que subiram  d1 = sensores  d2 = 0000|f que subiu
--   0x12 resposta  id = cmd_id  d0 = 0 ok / 1 recusado  d1 = motivo  d2 = estado da central
--   0x13 diag      d0 = motivo z2|z1  d1 = motivo z4|z3  d2 = 0000|diag_ok
--   0x14 zonas     d0 = t2 e2(3) t1 e1(3)  d1 = t4 e4 t3 e3  d2 = f[3:0]|iso[3:0]
--   0x15 central   d0 = est(3) origem(3) sirene modo_deg  d1 = atraso_s  d2 = 000000|desarme_remoto|remoto
--   zonas e central saem juntos, com o mesmo id, tirados no mesmo ciclo (a esp junta os dois)
--
-- o arme e o desarme ficam na central_alarme. este bloco so pede o arme (pulso ped_armar)
-- e nunca desarma, a menos que DESARME_REMOTO = true. o fpga continua funcionando sem a esp.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity esp_link2 is
  generic (
    CLK_HZ         : positive := 100_000_000;
    BAUD           : positive := 115200;
    WD_MS          : positive := 3000;   -- sem quadro valido da esp => reset
    BOOT_MS        : positive := 8000;   -- prazo para a esp voltar depois do reset
    RST_MS         : positive := 100;    -- largura do pulso em en
    MAX_TRIES      : positive := 3;      -- resets seguidos antes de desistir
    CMD_TOUT_MS    : positive := 1500;   -- prazo para o arme efetivar
    STATUS_MS      : positive := 500;    -- envio periodico
    DESARME_REMOTO : boolean  := false); -- professor: desarme nao vem do app
  port (
    clk, rst     : in  std_logic;
    -- central_alarme
    central_est  : in  std_logic_vector(2 downto 0);  -- 0 desarmada 1 armando 2 armada 3 atraso 4 disparo
    origem       : in  std_logic_vector(2 downto 0);
    atraso_s     : in  std_logic_vector(6 downto 0);
    sirene_in    : in  std_logic;
    ped_armar    : out std_logic;                     -- pulso de 1 ciclo
    ped_desarmar : out std_logic;                     -- so com DESARME_REMOTO = true
    -- zonas (bit 0 = z1)
    al_z         : in  std_logic_vector(3 downto 0);
    deg_z        : in  std_logic_vector(3 downto 0);
    f_z          : in  std_logic_vector(3 downto 0);
    estado_z     : in  std_logic_vector(11 downto 0); -- SAIDA_ESTADO das 4 MEF (z1 = 2..0)
    teste_z      : in  std_logic_vector(3 downto 0);  -- SAIDA_MODO_TESTE
    sens_in      : in  std_logic_vector(7 downto 0);
    motivo_z     : in  std_logic_vector(15 downto 0);
    diag_ok_z    : in  std_logic_vector(3 downto 0);
    -- chaves
    remoto_in    : in  std_logic;                     -- 1 = app pode armar
    hab_in       : in  std_logic_vector(3 downto 0);  -- chaves de habilitacao
    hab_ef       : out std_logic_vector(3 downto 0);  -- chave e nao isolada pelo app
    iso_mask     : out std_logic_vector(3 downto 0);
    link_ok      : out std_logic;
    esp_indisp   : out std_logic;                     -- not link_ok (ponto do display)
    esp_giveup   : out std_logic;
    -- pinos
    esp_rx_pin   : in  std_logic;                     -- <- gpio17 (tx2)
    esp_tx_pin   : out std_logic;                     -- -> gpio16 (rx2)
    esp_en_pin   : out std_logic);
  attribute X_INTERFACE_INFO : string;
  attribute X_INTERFACE_PARAMETER : string;
  attribute X_INTERFACE_INFO of rst : signal is "xilinx.com:signal:reset:1.0 rst RST";
  attribute X_INTERFACE_PARAMETER of rst : signal is "POLARITY ACTIVE_HIGH";
end esp_link2;

architecture rtl of esp_link2 is
  subtype byte is std_logic_vector(7 downto 0);
  type quadro_t    is array (0 to 6) of byte;
  type campos_rx_t is array (0 to 4) of byte;

  constant SOF : byte := x"AA";
  constant T_COMANDO   : byte := x"01";
  constant T_HEARTBEAT : byte := x"02";
  constant T_STATUS    : byte := x"10";
  constant T_EVENTO    : byte := x"11";
  constant T_RESPOSTA  : byte := x"12";
  constant T_DIAG      : byte := x"13";
  constant T_ZONAS     : byte := x"14";
  constant T_CENTRAL   : byte := x"15";

  constant C_ARMAR      : byte := x"01";
  constant C_DESARMAR   : byte := x"02";
  constant C_ISO_MASC   : byte := x"03";
  constant C_ESTADO     : byte := x"04";
  constant C_ISO_ZONA   : byte := x"05";
  constant C_REINTEGRAR : byte := x"06";

  constant R_OK  : byte := x"00";
  constant R_REC : byte := x"01";
  constant M_NENHUM     : byte := x"00";
  constant M_SEM_EFEITO : byte := x"01";  -- central nao mudou no prazo
  constant M_LOCAL      : byte := x"02";  -- chave remoto em 0
  constant M_INVALIDO   : byte := x"03";
  constant M_PROIBIDO   : byte := x"04";  -- desarme remoto desligado
  constant M_OCUPADO    : byte := x"05";  -- outro comando em andamento
  constant M_ARMADA     : byte := x"06";  -- isolar/reintegrar so com a central desarmada
  constant M_CHAVE      : byte := x"07";  -- zona isolada pela chave da placa

  constant EST_DESARMADA : std_logic_vector(2 downto 0) := "000";
  constant EST_ATRASO    : std_logic_vector(2 downto 0) := "011";
  constant EST_DISPARO   : std_logic_vector(2 downto 0) := "100";

  constant CICLOS_POR_BIT : positive := CLK_HZ / BAUD;

  function crc8_atualiza(c, b : byte) return byte is
    variable r : byte := c xor b;
  begin
    for i in 0 to 7 loop
      if r(7) = '1' then r := (r(6 downto 0) & '0') xor x"07";
      else               r :=  r(6 downto 0) & '0';
      end if;
    end loop;
    return r;
  end function;

  function crc8_do_quadro(t, i, a, b, c : byte) return byte is
    variable r : byte := x"00";
  begin
    r := crc8_atualiza(r, t); r := crc8_atualiza(r, i); r := crc8_atualiza(r, a);
    r := crc8_atualiza(r, b); r := crc8_atualiza(r, c);
    return r;
  end function;

  function bool_bit(b : boolean) return std_logic is
  begin
    if b then return '1'; else return '0'; end if;
  end function;

  function monta(t, i, a, b, c : byte) return quadro_t is
    variable q : quadro_t;
  begin
    q := (SOF, t, i, a, b, c, crc8_do_quadro(t, i, a, b, c));
    return q;
  end function;

  -- entradas sincronizadas (chaves sao assincronas; o resto ganha so 2 ciclos de atraso)
  -- est 3 | origem 3 | atraso 7 | sirene | al 4 | deg 4 | f 4 | estado 12 | teste 4 | sens 8
  -- | remoto | hab 4 | motivo 16 | diag 4  = 79 bits
  constant NB : natural := 79;
  signal brutas, meio, sinc : std_logic_vector(NB-1 downto 0) := (others => '0');
  alias s_est    : std_logic_vector(2 downto 0)  is sinc(78 downto 76);
  alias s_orig   : std_logic_vector(2 downto 0)  is sinc(75 downto 73);
  alias s_atraso : std_logic_vector(6 downto 0)  is sinc(72 downto 66);
  alias s_sirene : std_logic                     is sinc(65);
  alias s_al     : std_logic_vector(3 downto 0)  is sinc(64 downto 61);
  alias s_deg    : std_logic_vector(3 downto 0)  is sinc(60 downto 57);
  alias s_f      : std_logic_vector(3 downto 0)  is sinc(56 downto 53);
  alias s_estz   : std_logic_vector(11 downto 0) is sinc(52 downto 41);
  alias s_teste  : std_logic_vector(3 downto 0)  is sinc(40 downto 37);
  alias s_sens   : std_logic_vector(7 downto 0)  is sinc(36 downto 29);
  alias s_remoto : std_logic                     is sinc(28);
  alias s_hab    : std_logic_vector(3 downto 0)  is sinc(27 downto 24);
  alias s_diag   : std_logic_vector(19 downto 0) is sinc(19 downto 0);  -- diag_ok & motivo

  signal hab_efetiva : std_logic_vector(3 downto 0);
  signal iso_reg     : std_logic_vector(3 downto 0) := (others => '0');

  signal cont_ms   : integer range 0 to CLK_HZ / 1000 - 1 := 0;
  signal pulso_1ms : std_logic := '0';

  signal rx_byte, tx_byte : byte := (others => '0');
  signal rx_ok, tx_go, tx_ocupada : std_logic := '0';

  signal rx_pos      : integer range 0 to 6 := 0;
  signal rx_ms       : integer range 0 to 15 := 0;
  signal rx_campos   : campos_rx_t := (others => (others => '0'));
  signal quadro_ok   : std_logic := '0';
  alias rx_tipo : byte is rx_campos(0);
  alias rx_id   : byte is rx_campos(1);
  alias rx_d0   : byte is rx_campos(2);
  alias rx_d1   : byte is rx_campos(3);

  signal ped_armar_r, ped_desarmar_r : std_logic := '0';
  signal cmd_andando  : std_logic := '0';
  signal cmd_alvo     : std_logic := '0';      -- 1 = esperando armar, 0 = esperando desarmar
  signal cmd_id       : byte := (others => '0');
  signal cmd_ms       : integer range 0 to CMD_TOUT_MS := 0;

  signal resp_pend    : std_logic := '0';
  signal resp_id, resp_res, resp_mot : byte := (others => '0');
  signal ult_valido   : std_logic := '0';
  signal ult_id, ult_res, ult_mot : byte := (others => '0');
  signal forcar       : std_logic := '0';

  signal al_ant, deg_ant, f_ant : std_logic_vector(3 downto 0) := (others => '0');
  signal ev_al, ev_deg, ev_f    : std_logic_vector(3 downto 0) := (others => '0');
  signal seq_ev, seq_st, seq_dg, seq_zc : unsigned(7 downto 0) := (others => '0');
  signal ult_status : std_logic_vector(23 downto 0) := (others => '0');
  signal ult_zc     : std_logic_vector(47 downto 0) := (others => '0');
  signal zc_foto    : std_logic_vector(47 downto 0) := (others => '0');
  signal zc_central_pend : std_logic := '0';  -- falta mandar o quadro central do par
  signal ult_diag   : std_logic_vector(19 downto 0) := (others => '0');
  signal ms_status, ms_zc : integer range 0 to STATUS_MS := 0;
  signal ms_envio   : integer range 0 to 5 := 0;
  signal ms_diag    : integer range 0 to 2000 := 0;

  signal q_tx    : quadro_t := (others => (others => '0'));
  signal tx_idx  : integer range 0 to 7 := 0;
  signal tx_and  : std_logic := '0';

  type esp_t is (ESP_AGUARDA_BOOT, ESP_OK, ESP_RESETANDO, ESP_DESISTIU);
  signal est_esp    : esp_t := ESP_AGUARDA_BOOT;
  signal ms_estado  : integer range 0 to 100_000 := 0;
  signal tentativas : integer range 0 to MAX_TRIES := 0;
  signal esp_caiu   : std_logic;                 -- esp em reset ou sem link: esquece o ultimo cmd_id
begin
  hab_efetiva <= hab_in and not iso_reg;
  hab_ef   <= hab_efetiva;
  iso_mask <= iso_reg;

  brutas <= central_est & origem & atraso_s & sirene_in & al_z & deg_z & f_z & estado_z & teste_z
            & sens_in & remoto_in & hab_efetiva & "0000" & diag_ok_z & motivo_z;

  process(clk) begin
    if rising_edge(clk) then
      meio <= brutas; sinc <= meio;
    end if;
  end process;

  process(clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        cont_ms <= 0; pulso_1ms <= '0';
      elsif cont_ms = CLK_HZ / 1000 - 1 then
        cont_ms <= 0; pulso_1ms <= '1';
      else
        cont_ms <= cont_ms + 1; pulso_1ms <= '0';
      end if;
    end if;
  end process;

  u_rx : entity work.uart_rx
    generic map (CICLOS_POR_BIT => CICLOS_POR_BIT)
    port map (clk => clk, rx => esp_rx_pin, dado => rx_byte, valido => rx_ok);

  u_tx : entity work.uart_tx
    generic map (CICLOS_POR_BIT => CICLOS_POR_BIT)
    port map (clk => clk, inicia => tx_go, dado => tx_byte, tx => esp_tx_pin, ocupada => tx_ocupada);

  -- recepcao de quadros
  process(clk) begin
    if rising_edge(clk) then
      quadro_ok <= '0';
      if rst = '1' then
        rx_pos <= 0; rx_ms <= 0;
      else
        if pulso_1ms = '1' and rx_pos /= 0 then
          if rx_ms >= 5 then rx_pos <= 0; rx_ms <= 0;
          else rx_ms <= rx_ms + 1;
          end if;
        end if;
        if rx_ok = '1' then
          rx_ms <= 0;
          if rx_pos = 0 then
            if rx_byte = SOF then rx_pos <= 1; end if;
          elsif rx_pos < 6 then
            rx_campos(rx_pos - 1) <= rx_byte;
            rx_pos <= rx_pos + 1;
          else
            rx_pos <= 0;
            if rx_byte = crc8_do_quadro(rx_campos(0), rx_campos(1), rx_campos(2),
                                        rx_campos(3), rx_campos(4)) then
              quadro_ok <= '1';
            end if;
          end if;
        end if;
      end if;
    end if;
  end process;

  -- envio e comandos
  process(clk)
    variable nova     : boolean;
    variable n_id, n_res, n_mot : byte;
    variable modo_deg : std_logic;
    variable armada   : std_logic;
    variable alarme   : std_logic;
    variable st_agora : std_logic_vector(23 downto 0);
    variable zc_agora : std_logic_vector(47 downto 0);
    variable z        : integer range 0 to 3;
    variable byte_est : byte;
  begin
    if rising_edge(clk) then
      tx_go <= '0';
      ped_armar_r <= '0';
      ped_desarmar_r <= '0';

      if rst = '1' then
        iso_reg <= (others => '0');
        cmd_andando <= '0'; resp_pend <= '0'; ult_valido <= '0'; forcar <= '0';
        ev_al <= (others => '0'); ev_deg <= (others => '0'); ev_f <= (others => '0');
        al_ant <= (others => '0'); deg_ant <= (others => '0'); f_ant <= (others => '0');
        tx_and <= '0'; tx_idx <= 0; zc_central_pend <= '0';
        ms_status <= 0; ms_zc <= 0; ms_envio <= 0; ms_diag <= 0;
        seq_ev <= (others => '0'); seq_st <= (others => '0');
        seq_dg <= (others => '0'); seq_zc <= (others => '0');
        ult_status <= (others => '0'); ult_zc <= (others => '0'); ult_diag <= (others => '0');
      else
        -- tempos
        if pulso_1ms = '1' then
          if ms_status < STATUS_MS then ms_status <= ms_status + 1; end if;
          if ms_zc     < STATUS_MS then ms_zc     <= ms_zc + 1;     end if;
          if ms_envio  < 5         then ms_envio  <= ms_envio + 1;  end if;
          if ms_diag   < 2000      then ms_diag   <= ms_diag + 1;   end if;
          if cmd_andando = '1' and cmd_ms < CMD_TOUT_MS then cmd_ms <= cmd_ms + 1; end if;
        end if;

        -- bordas de subida acumuladas ate o proximo evento
        al_ant <= s_al; deg_ant <= s_deg; f_ant <= s_f;
        ev_al  <= ev_al  or (s_al  and not al_ant);
        ev_deg <= ev_deg or (s_deg and not deg_ant);
        ev_f   <= ev_f   or (s_f   and not f_ant);

        if s_deg /= "0000" or s_hab /= "1111" then modo_deg := '1'; else modo_deg := '0'; end if;
        if s_est = "010" or s_est = EST_ATRASO or s_est = EST_DISPARO then armada := '1';
        else armada := '0'; end if;
        if s_est = EST_ATRASO or s_est = EST_DISPARO then alarme := '1'; else alarme := '0'; end if;
        byte_est := "00000" & s_est;

        st_agora := armada & alarme & s_sirene & modo_deg & s_al & s_deg & s_hab & "0000" & s_f;
        -- zonas: d0 d1 d2 | central: d0 d1 d2
        zc_agora := s_teste(1) & s_estz(5 downto 3) & s_teste(0) & s_estz(2 downto 0)
                  & s_teste(3) & s_estz(11 downto 9) & s_teste(2) & s_estz(8 downto 6)
                  & s_f & iso_reg
                  & s_est & s_orig & s_sirene & modo_deg
                  & '0' & s_atraso
                  & "000000" & bool_bit(DESARME_REMOTO) & s_remoto;

        -- prioridade: resposta > evento > par zonas/central > status > diag
        if tx_and = '0' then
          if resp_pend = '1' then
            q_tx <= monta(T_RESPOSTA, resp_id, resp_res, resp_mot, byte_est);
            resp_pend <= '0';
            tx_and <= '1'; tx_idx <= 0;

          elsif zc_central_pend = '1' then
            q_tx <= monta(T_CENTRAL, std_logic_vector(seq_zc), zc_foto(23 downto 16),
                          zc_foto(15 downto 8), zc_foto(7 downto 0));
            seq_zc <= seq_zc + 1;
            zc_central_pend <= '0';
            tx_and <= '1'; tx_idx <= 0;

          elsif ev_al /= "0000" or ev_deg /= "0000" or ev_f /= "0000" then
            q_tx <= monta(T_EVENTO, std_logic_vector(seq_ev), ev_deg & ev_al, s_sens, "0000" & ev_f);
            seq_ev <= seq_ev + 1;
            ev_al  <= s_al  and not al_ant;
            ev_deg <= s_deg and not deg_ant;
            ev_f   <= s_f   and not f_ant;
            tx_and <= '1'; tx_idx <= 0;

          elsif forcar = '1' or ms_zc >= STATUS_MS or (zc_agora /= ult_zc and ms_envio >= 5) then
            zc_foto <= zc_agora;
            ult_zc  <= zc_agora;
            q_tx <= monta(T_ZONAS, std_logic_vector(seq_zc), zc_agora(47 downto 40),
                          zc_agora(39 downto 32), zc_agora(31 downto 24));
            zc_central_pend <= '1';
            forcar <= '0';
            ms_zc <= 0; ms_envio <= 0;
            tx_and <= '1'; tx_idx <= 0;

          elsif ms_status >= STATUS_MS or (st_agora /= ult_status and ms_envio >= 5) then
            q_tx <= monta(T_STATUS, std_logic_vector(seq_st), st_agora(23 downto 16),
                          st_agora(15 downto 8), st_agora(7 downto 0));
            seq_st <= seq_st + 1;
            ult_status <= st_agora;
            ms_status <= 0; ms_envio <= 0;
            tx_and <= '1'; tx_idx <= 0;

          elsif ms_diag >= 2000 or (s_diag /= ult_diag and ms_envio >= 5) then
            q_tx <= monta(T_DIAG, std_logic_vector(seq_dg), s_diag(7 downto 0), s_diag(15 downto 8),
                          "0000" & s_diag(19 downto 16));
            seq_dg <= seq_dg + 1;
            ult_diag <= s_diag;
            ms_diag <= 0; ms_envio <= 0;
            tx_and <= '1'; tx_idx <= 0;
          end if;
        else
          if tx_ocupada = '0' and tx_go = '0' then
            if tx_idx < 7 then
              tx_byte <= q_tx(tx_idx);
              tx_go   <= '1';
              tx_idx  <= tx_idx + 1;
            else
              tx_and <= '0';
            end if;
          end if;
        end if;

        -- comandos
        nova := false;
        n_id := (others => '0'); n_res := R_OK; n_mot := M_NENHUM;

        if cmd_andando = '1' then
          if (cmd_alvo = '1' and s_est /= EST_DESARMADA) or (cmd_alvo = '0' and s_est = EST_DESARMADA) then
            nova := true; n_id := cmd_id; n_res := R_OK; n_mot := M_NENHUM;
            cmd_andando <= '0';
          elsif cmd_ms >= CMD_TOUT_MS then
            nova := true; n_id := cmd_id; n_res := R_REC; n_mot := M_SEM_EFEITO;
            cmd_andando <= '0';
          end if;
        end if;

        if quadro_ok = '1' and rx_tipo = T_COMANDO then
          if ult_valido = '1' and rx_id = ult_id then
            -- reenvio do mesmo cmd_id: repete a resposta, nao executa de novo
            resp_pend <= '1';
            resp_id <= ult_id; resp_res <= ult_res; resp_mot <= ult_mot;
          elsif cmd_andando = '1' then
            nova := true; n_id := rx_id; n_res := R_REC; n_mot := M_OCUPADO;
          else
            n_id := rx_id;
            nova := true;
            case rx_d0 is
              when C_ARMAR =>
                if s_remoto = '0' then
                  n_res := R_REC; n_mot := M_LOCAL;
                elsif s_est /= EST_DESARMADA then
                  n_res := R_OK;                       -- ja armada: nada a fazer
                else
                  ped_armar_r <= '1';
                  cmd_alvo <= '1'; cmd_id <= rx_id; cmd_ms <= 0; cmd_andando <= '1';
                  nova := false;                       -- responde quando a central mudar
                end if;

              when C_DESARMAR =>
                if not DESARME_REMOTO then
                  n_res := R_REC; n_mot := M_PROIBIDO;
                elsif s_remoto = '0' then
                  n_res := R_REC; n_mot := M_LOCAL;
                elsif s_est = EST_DESARMADA then
                  n_res := R_OK;
                else
                  ped_desarmar_r <= '1';
                  cmd_alvo <= '0'; cmd_id <= rx_id; cmd_ms <= 0; cmd_andando <= '1';
                  nova := false;
                end if;

              when C_ISO_MASC =>
                if s_est /= EST_DESARMADA then
                  n_res := R_REC; n_mot := M_ARMADA;
                else
                  iso_reg <= rx_d1(3 downto 0);
                  forcar <= '1';
                end if;

              when C_ISO_ZONA | C_REINTEGRAR =>
                if unsigned(rx_d1) < 1 or unsigned(rx_d1) > 4 then
                  n_res := R_REC; n_mot := M_INVALIDO;
                elsif s_est /= EST_DESARMADA then
                  n_res := R_REC; n_mot := M_ARMADA;
                else
                  z := to_integer(unsigned(rx_d1(2 downto 0))) - 1;
                  if rx_d0 = C_ISO_ZONA then
                    iso_reg(z) <= '1';
                    forcar <= '1';
                  elsif hab_in(z) = '0' then
                    n_res := R_REC; n_mot := M_CHAVE;    -- a chave da placa manda
                  else
                    iso_reg(z) <= '0';
                    forcar <= '1';
                  end if;
                end if;

              when C_ESTADO =>
                forcar <= '1';

              when others =>
                n_res := R_REC; n_mot := M_INVALIDO;
            end case;
          end if;
        end if;

        if nova then
          resp_pend <= '1';
          resp_id <= n_id; resp_res <= n_res; resp_mot <= n_mot;
          ult_valido <= '1';
          ult_id <= n_id; ult_res <= n_res; ult_mot <= n_mot;
        end if;

        -- esp reiniciou ou sumiu: o proximo cmd_id e de outra "sessao"
        if esp_caiu = '1' then
          ult_valido <= '0';
        end if;
      end if;
    end if;
  end process;

  ped_armar    <= ped_armar_r;
  ped_desarmar <= ped_desarmar_r;

  -- supervisao da esp (watchdog externo)
  process(clk) begin
    if rising_edge(clk) then
      if rst = '1' then
        est_esp <= ESP_AGUARDA_BOOT; ms_estado <= 0; tentativas <= 0;
      else
        if pulso_1ms = '1' and ms_estado < 100_000 then ms_estado <= ms_estado + 1; end if;
        case est_esp is
          when ESP_AGUARDA_BOOT =>
            if ms_estado >= BOOT_MS then
              ms_estado <= 0;
              if tentativas < MAX_TRIES then
                est_esp <= ESP_RESETANDO; tentativas <= tentativas + 1;
              else
                est_esp <= ESP_DESISTIU;
              end if;
            end if;
          when ESP_OK =>
            if ms_estado >= WD_MS then
              est_esp <= ESP_RESETANDO; ms_estado <= 0; tentativas <= 1;
            end if;
          when ESP_RESETANDO =>
            if ms_estado >= RST_MS then
              est_esp <= ESP_AGUARDA_BOOT; ms_estado <= 0;
            end if;
          when ESP_DESISTIU =>
            null;
        end case;
        if quadro_ok = '1' then
          est_esp <= ESP_OK; ms_estado <= 0; tentativas <= 0;
        end if;
      end if;
    end if;
  end process;

  esp_caiu   <= '1' when est_esp = ESP_RESETANDO else '0';
  link_ok    <= '1' when est_esp = ESP_OK else '0';
  esp_indisp <= '0' when est_esp = ESP_OK else '1';
  esp_giveup <= '1' when est_esp = ESP_DESISTIU else '0';
  -- push-pull com resistor de 330 R em serie (o ip nao tem buffer tri-state)
  esp_en_pin <= '0' when est_esp = ESP_RESETANDO else '1';
end rtl;
