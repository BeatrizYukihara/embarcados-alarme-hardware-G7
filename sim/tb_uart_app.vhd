-- tb do conjunto: 4 MEF_ZONA + juncao_zonas + central_alarme + esp_link2 + "esp" falando uart
-- grava cada quadro que o fpga manda em quadros_fpga.txt (usado no teste do firmware)
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.textio.all;

entity tb_uart_app is end;

architecture sim of tb_uart_app is
  constant CLK_HZ : positive := 1_000_000;
  constant BAUD   : positive := 100_000;
  constant TCLK   : time := 1 us;
  constant TBIT   : time := 10 us;

  subtype byte is std_logic_vector(7 downto 0);
  type q_t is array (0 to 6) of byte;

  signal clk, rst : std_logic := '0';
  signal fim : boolean := false;

  -- placa
  signal sw_arme, btn_des, btn_casa_n, reconhece, remoto : std_logic := '0';
  signal sel_atraso : std_logic_vector(1 downto 0) := "00";
  signal hab        : std_logic_vector(3 downto 0) := "1111";
  signal sens_r, sens_u, falha : std_logic_vector(3 downto 0) := "0000";
  signal modo_teste, inj_r, inj_u, inj_f : std_logic := '0';

  -- internos
  signal hab_ef, al, deg, tst : std_logic_vector(3 downto 0);
  signal al_z, al_central, deg_z, teste_z : std_logic_vector(3 downto 0);
  signal estado_z : std_logic_vector(11 downto 0);
  type est_arr is array (0 to 3) of std_logic_vector(2 downto 0);
  signal est : est_arr;
  signal armada, sirene, ped_armar, ped_desarmar, esp_indisp, link_ok, giveup : std_logic;
  signal central_est, origem : std_logic_vector(2 downto 0);
  signal atraso_s : std_logic_vector(6 downto 0);
  signal iso_mask : std_logic_vector(3 downto 0);

  signal esp_rx, esp_tx, esp_en : std_logic;
  signal esp_linha : std_logic := '1';   -- esp -> fpga

  -- o que a "esp" recebeu
  signal r_resp_id, r_resp_res, r_resp_mot, r_resp_est : byte := (others => '0');
  signal n_resp : integer := 0;
  signal z_d0, z_d1, z_d2, c_d0, c_d1, c_d2 : byte := (others => '0');
  signal n_par : integer := 0;
  signal n_ped_armar : integer := 0;

  signal erros, erros_rx : integer := 0;
  signal mt : std_logic_vector(3 downto 0);

  function crc8(t, i, a, b, c : byte) return byte is
    variable r : byte := x"00";
    variable v : q_t := (t, i, a, b, c, x"00", x"00");
  begin
    for k in 0 to 4 loop
      r := r xor v(k);
      for j in 0 to 7 loop
        if r(7) = '1' then r := (r(6 downto 0) & '0') xor x"07"; else r := r(6 downto 0) & '0'; end if;
      end loop;
    end loop;
    return r;
  end function;
begin
  clk <= not clk after TCLK / 2 when not fim;
  mt <= modo_teste & "000";  -- teste so na zona 4

  g_z : for i in 0 to 3 generate
    u_z : entity work.MEF_ZONA
      generic map (Tcorr_CYCLES => 20000)
      port map (CLK => clk, RESET => rst, ZONA_HABILITADA => hab_ef(i), CENTRAL => armada,
                ARM_ACEITO => armada, DIAGNOSTICO_OK => '1', SENSOR_R => sens_r(i), SENSOR_U => sens_u(i),
                FALHA => falha(i), RECONHECE_DEG => reconhece, MODO_TESTE => mt(i),
                INJECAO_R => inj_r, INJECAO_U => inj_u, INJECAO_F => inj_f,
                ALARME => al(i), DEGRADACAO => deg(i), EM_MODO_TESTE => tst(i), ESTADO_ZONA => est(i));
  end generate;

  u_j : entity work.juncao_zonas
    port map (alarme_1 => al(0), alarme_2 => al(1), alarme_3 => al(2), alarme_4 => al(3),
              deg_1 => deg(0), deg_2 => deg(1), deg_3 => deg(2), deg_4 => deg(3),
              teste_1 => tst(0), teste_2 => tst(1), teste_3 => tst(2), teste_4 => tst(3),
              estado_1 => est(0), estado_2 => est(1), estado_3 => est(2), estado_4 => est(3),
              al_z => al_z, al_central => al_central, deg_z => deg_z, teste_z => teste_z, estado_z => estado_z);

  u_c : entity work.central_alarme
    generic map (CLK_HZ => 10_000, T_SAIDA_S => 2, DEBOUNCE_MS => 2)
    port map (clk => clk, rst => rst, SW_ARME => sw_arme, BTN_DESARME => btn_des, BTN_DESARME_N => btn_casa_n,
              PED_ARMAR => ped_armar, PED_DESARMAR => ped_desarmar, AL_Z => al_central, SEL_ATRASO => sel_atraso,
              ESP_INDISP => esp_indisp, CENTRAL_ARMADA => armada, CENTRAL_EST => central_est, ORIGEM => origem,
              ATRASO_S => atraso_s, SIRENE => sirene, CM_CERCA => open, CM_ESTROBO => open, LED_ARMANDO => open,
              seg => open, dp => open, an => open);

  u_e : entity work.esp_link2
    generic map (CLK_HZ => CLK_HZ, BAUD => BAUD, WD_MS => 60, BOOT_MS => 100, RST_MS => 5,
                 MAX_TRIES => 3, CMD_TOUT_MS => 20, STATUS_MS => 10)
    port map (clk => clk, rst => rst, central_est => central_est, origem => origem, atraso_s => atraso_s,
              sirene_in => sirene, ped_armar => ped_armar, ped_desarmar => ped_desarmar,
              al_z => al_z, deg_z => deg_z, f_z => falha, estado_z => estado_z, teste_z => teste_z,
              sens_in => x"00", motivo_z => x"0000", diag_ok_z => "1111",
              remoto_in => remoto, hab_in => hab, hab_ef => hab_ef, iso_mask => iso_mask,
              link_ok => link_ok, esp_indisp => esp_indisp, esp_giveup => giveup,
              esp_rx_pin => esp_linha, esp_tx_pin => esp_tx, esp_en_pin => esp_en);

  process(clk) begin
    if rising_edge(clk) and ped_armar = '1' then n_ped_armar <= n_ped_armar + 1; end if;
  end process;

  -- "esp" recebendo: monta quadros, confere crc, grava no arquivo
  rx : process
    file f : text open write_mode is "quadros_fpga.txt";
    variable l : line;
    variable b : byte;
    variable q : q_t;
    variable pos : integer := 0;
  begin
    wait until esp_tx = '0';
    wait for TBIT / 2;
    for i in 0 to 7 loop
      wait for TBIT; b(i) := esp_tx;
    end loop;
    wait for TBIT;
    if pos = 0 then
      if b = x"AA" then q(0) := b; pos := 1; end if;
    else
      q(pos) := b; pos := pos + 1;
      if pos = 7 then
        pos := 0;
        for k in 0 to 6 loop hwrite(l, q(k)); write(l, string'(" ")); end loop;
        writeline(f, l);
        if q(6) /= crc8(q(1), q(2), q(3), q(4), q(5)) then
          report "crc errado vindo do fpga" severity error;
          erros_rx <= erros_rx + 1;
        elsif q(1) = x"12" then
          r_resp_id <= q(2); r_resp_res <= q(3); r_resp_mot <= q(4); r_resp_est <= q(5);
          n_resp <= n_resp + 1;
        elsif q(1) = x"14" then
          z_d0 <= q(3); z_d1 <= q(4); z_d2 <= q(5);
        elsif q(1) = x"15" then
          c_d0 <= q(3); c_d1 <= q(4); c_d2 <= q(5);
          n_par <= n_par + 1;
        end if;
      end if;
    end if;
  end process;

  estimulo : process
    variable hb_ligado : boolean := true;

    procedure manda_byte(b : byte) is
    begin
      esp_linha <= '0'; wait for TBIT;
      for i in 0 to 7 loop esp_linha <= b(i); wait for TBIT; end loop;
      esp_linha <= '1'; wait for TBIT;
    end procedure;

    procedure manda(t, i, a, b, c : byte; crc_ruim : boolean := false) is
      variable k : byte;
    begin
      k := crc8(t, i, a, b, c);
      if crc_ruim then k := not k; end if;
      manda_byte(x"AA"); manda_byte(t); manda_byte(i); manda_byte(a); manda_byte(b); manda_byte(c);
      manda_byte(k);
    end procedure;

    procedure espera_ms(n : natural) is
    begin
      wait for n * 1 ms;
    end procedure;

    procedure confere(cond : boolean; msg : string) is
    begin
      if cond then
        report "ok   " & msg;
      else
        report "FALHA " & msg severity error;
        erros <= erros + 1;
      end if;
    end procedure;

    -- manda comando e espera a resposta
    procedure comando(id, cmd, arg : byte) is
      variable antes : integer;
    begin
      antes := n_resp;
      manda(x"01", id, cmd, arg, x"00");
      for k in 0 to 60 loop
        exit when n_resp /= antes;
        wait for 1 ms;
      end loop;
      wait for 1 us;
    end procedure;

    procedure hb is begin manda(x"02", x"00", x"00", x"00", x"00"); end procedure;

    procedure espera_par is
      variable antes : integer;
    begin
      antes := n_par;
      for k in 0 to 40 loop
        exit when n_par /= antes;
        wait for 1 ms;
      end loop;
      wait for 1 us;
    end procedure;

    impure function zona_est(z : integer) return integer is
    begin
      case z is
        when 1 => return to_integer(unsigned(z_d0(2 downto 0)));
        when 2 => return to_integer(unsigned(z_d0(6 downto 4)));
        when 3 => return to_integer(unsigned(z_d1(2 downto 0)));
        when others => return to_integer(unsigned(z_d1(6 downto 4)));
      end case;
    end function;
    impure function c_est return integer is begin return to_integer(unsigned(c_d0(7 downto 5))); end;
    impure function c_orig return integer is begin return to_integer(unsigned(c_d0(4 downto 2))); end;

    variable n0 : integer;
  begin
    btn_casa_n <= '1';
    rst <= '1'; wait for 20 us; rst <= '0';
    wait for 2 ms;
    hb; espera_ms(3); hb;
    espera_par; espera_par;
    confere(link_ok = '1', "esp viva (link_ok) depois do heartbeat");
    confere(c_est = 0, "central desarmada no quadro central");
    confere(zona_est(1) = 1 and zona_est(4) = 1, "zonas em MONITORA no quadro zonas");

    -- 1. arme pelo app com a chave remoto em 0
    comando(x"05", x"01", x"00");
    confere(r_resp_id = x"05" and r_resp_res = x"01" and r_resp_mot = x"02", "armar com remoto=0 recusado (motivo 2)");
    hb;

    -- 2. arme pelo app
    remoto <= '1'; espera_ms(1);
    comando(x"06", x"01", x"00");
    confere(r_resp_id = x"06" and r_resp_res = x"00", "armar confirmado");
    confere(r_resp_est = x"01", "resposta traz central ARMANDO");
    n0 := n_ped_armar;
    -- 3. mesmo cmd_id de novo: repete a resposta sem pedir arme de novo
    comando(x"06", x"01", x"00");
    confere(r_resp_id = x"06" and r_resp_res = x"00" and n_ped_armar = n0, "cmd_id repetido nao executa de novo");
    hb;
    espera_ms(25); hb; espera_par;
    confere(c_est = 2, "central ARMADA depois do tempo de saida");
    confere(c_orig = 4, "origem = temporizacao");
    confere(zona_est(1) = 2 and zona_est(2) = 2, "zonas em VIGIA");

    -- 4. desarme pelo app proibido
    comando(x"07", x"02", x"00");
    confere(r_resp_res = x"01" and r_resp_mot = x"04", "desarmar pelo app recusado (motivo 4)");
    confere(central_est = "010", "central continua armada");
    -- 5. isolar com a central armada
    comando(x"08", x"05", x"02");
    confere(r_resp_res = x"01" and r_resp_mot = x"06", "isolar com central armada recusado (motivo 6)");
    -- 6. quadro com crc errado e ignorado
    n0 := n_resp;
    manda(x"01", x"09", x"02", x"00", x"00", true);
    espera_ms(3);
    confere(n_resp = n0, "quadro com crc errado ignorado");
    hb;

    -- 7. invasao na zona 1 (2 sensores), atraso 0 -> disparo
    sens_r(0) <= '1';
    espera_ms(1); espera_par; espera_par;
    confere(zona_est(1) = 3 and c_est = 4, "1 sensor (1a evidencia): zona 1 em CONFIRMA e, com atraso 0, DISPARO");
    sens_u(0) <= '1';
    espera_ms(2); hb; espera_par;
    sens_r(0) <= '0'; sens_u(0) <= '0';
    confere(zona_est(1) = 4, "zona 1 em AL_NORMAL no quadro");
    confere(c_est = 4 and c_d0(1) = '1', "central em DISPARO com sirene");

    -- 8. esp para de mandar: fpga reseta a esp e a central NAO desarma
    espera_ms(70);
    confere(esp_en = '0' or link_ok = '0', "watchdog do fpga derrubou o link / pulsou EN");
    confere(central_est = "100", "central continua em DISPARO com a esp fora");
    espera_ms(10);
    hb; espera_ms(2);
    confere(link_ok = '1', "esp volta e link ok");

    -- 9. desarme pelo botao da casa (sem rede)
    btn_casa_n <= '0'; espera_ms(5); btn_casa_n <= '1'; espera_ms(2);
    hb; espera_par;
    confere(c_est = 0 and c_orig = 2, "desarme pelo botao da casa, origem 2");
    confere(zona_est(1) = 1, "zona 1 volta a MONITORA");

    -- 10. arme pela chave: zona 1 (porta) espera o atraso, zona 3 dispara na hora
    sel_atraso <= "01";
    sw_arme <= '1'; espera_ms(30); hb; espera_par;
    confere(c_est = 2 and c_orig = 4, "armada pela chave");
    sens_r(0) <= '1'; espera_ms(2); sens_r(0) <= '0'; hb; espera_par;
    confere(c_est = 3 and to_integer(unsigned(c_d1)) = 15, "zona 1 abre o atraso de 15 s");
    falha(2) <= '1'; sens_r(2) <= '1'; espera_ms(2);
    sens_r(2) <= '0'; falha(2) <= '0';
    hb; espera_par;
    confere(zona_est(3) = 5, "zona 3 em AL_DEG");
    confere(c_est = 4, "zona 3 durante o atraso dispara na hora");
    sw_arme <= '0'; espera_ms(5); hb; espera_par;
    confere(c_est = 0 and c_orig = 3, "desarme pela chave, origem 3");
    confere(zona_est(3) = 5, "zona 3 continua AL_DEG (DEG retido)");
    reconhece <= '1'; espera_ms(1); reconhece <= '0'; hb; espera_par;
    confere(zona_est(3) = 1, "reconhecimento libera a zona 3");
    reconhece <= '1'; espera_ms(1); reconhece <= '0'; hb;
    -- zona 2 com a central armada dispara direto, sem atraso
    sw_arme <= '1'; espera_ms(30); hb; espera_par;
    sens_r(1) <= '1'; espera_ms(1); sens_r(1) <= '0'; hb; espera_par;
    confere(c_est = 4, "zona 2 dispara sem atraso");
    sw_arme <= '0'; espera_ms(5); hb;
    reconhece <= '1'; espera_ms(1); reconhece <= '0'; hb; espera_par;

    -- 11. isolar e reintegrar pelo app (central desarmada)
    comando(x"0A", x"05", x"02");
    confere(r_resp_res = x"00", "isolar zona 2 confirmado");
    espera_par;
    confere(zona_est(2) = 0 and z_d2(1) = '1', "zona 2 ISOLADA e bit de isolamento");
    comando(x"0B", x"06", x"02");
    espera_par;
    confere(r_resp_res = x"00" and zona_est(2) = 1, "reintegrar zona 2");
    hab(3) <= '0'; espera_ms(1);
    comando(x"0C", x"06", x"04");
    confere(r_resp_res = x"01" and r_resp_mot = x"07", "reintegrar zona isolada pela chave recusado (motivo 7)");
    hab(3) <= '1';
    hb;

    -- 12. modo teste na zona 4: aparece no app e nao dispara a central
    sel_atraso <= "00";
    comando(x"0D", x"01", x"00");
    espera_ms(25); hb; espera_par;
    modo_teste <= '1'; espera_ms(1);
    inj_r <= '1'; inj_u <= '1'; espera_ms(2); hb; espera_par;
    confere(zona_est(4) = 4 and z_d1(7) = '1', "zona 4 em alarme e marcada como teste");
    confere(c_est = 2 and sirene = '0', "central nao dispara por zona em teste");
    inj_r <= '0'; inj_u <= '0'; modo_teste <= '0';
    btn_des <= '1'; espera_ms(5); btn_des <= '0'; espera_ms(2); hb;

    espera_ms(2);
    report "fim: " & integer'image(erros + erros_rx) & " falha(s)";
    fim <= true;
    wait;
  end process;
end sim;
