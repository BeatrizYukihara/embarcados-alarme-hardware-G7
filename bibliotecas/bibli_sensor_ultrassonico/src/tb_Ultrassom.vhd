----------------------------------------------------------------------------------
-- Testbench do Ultrassom_Top com modelo comportamental do HC-SR04.
-- Temporizacoes reduzidas por generic (disparo a cada 10 ms, hold de 30 ms).
-- Distancias do teste ficam abaixo de 150 cm para o echo caber no periodo de 10 ms.
-- Rode com "Run All" (ou: run -all). Procure "TESTE CONCLUIDO" e erros "ERRO:".
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_Ultrassom is
end tb_Ultrassom;

architecture sim of tb_Ultrassom is

    constant T_CLK      : time    := 10 ns;
    constant PERIODO    : integer := 1000000;          -- 10 ms entre disparos
    constant NS_POR_CM  : time    := 58824 ns;         -- ida e volta de 1 cm (c = 340 m/s)
    constant CHECA_DISP : boolean := true;             -- false = pula checagem do display

    signal clk, echo, btn_reset, sw_mostra : std_logic := '0';
    signal trigger, clkout, sensor, alerta : std_logic;
    signal led : std_logic_vector(15 downto 0);
    signal seg : std_logic_vector(6 downto 0);
    signal an  : std_logic_vector(3 downto 0);

    signal dist_cm : integer := 120;                   -- obstaculo simulado
    signal fim     : boolean := false;

    type dig_t is array (0 to 3) of integer;
    signal dig : dig_t := (0, 0, 0, 0);

    function seg_to_int(s : std_logic_vector(6 downto 0)) return integer is
    begin
        case s is
            when "1000000" => return 0;
            when "1111001" => return 1;
            when "0100100" => return 2;
            when "0110000" => return 3;
            when "0011001" => return 4;
            when "0010010" => return 5;
            when "0000010" => return 6;
            when "1111000" => return 7;
            when "0000000" => return 8;
            when "0010000" => return 9;
            when others    => return -1;
        end case;
    end function;

begin

    dut : entity work.Ultrassom_Top
        generic map ( G_PERIODO => PERIODO, G_DEBOUNCE => 50, G_HOLD => 3000000 )
        port map ( clk => clk, echo => echo, btn_reset => btn_reset,
                   sw_mostra_base => sw_mostra, trigger => trigger, clkout => clkout,
                   led => led, seg => seg, an => an, sensor => sensor, alerta => alerta );

    -- clock 100 MHz
    clk_gen : process
    begin
        while not fim loop
            clk <= '0'; wait for T_CLK / 2;
            clk <= '1'; wait for T_CLK / 2;
        end loop;
        wait;
    end process;

    -- modelo do HC-SR04: apos o trigger, ~500 us depois sobe o echo por dist*58,8 us
    sensor_model : process
    begin
        wait until rising_edge(trigger);
        wait until falling_edge(trigger);
        wait for 500 us;
        echo <= '1';
        wait for dist_cm * NS_POR_CM;
        echo <= '0';
    end process;

    -- decodifica o display multiplexado
    disp_mon : process
        variable d : integer;
    begin
        wait on an;
        wait for 1 us;
        d := seg_to_int(seg);
        if    an = "1110" then dig(0) <= d;
        elsif an = "1101" then dig(1) <= d;
        elsif an = "1011" then dig(2) <= d;
        elsif an = "0111" then dig(3) <= d;
        end if;
    end process;

    -- roteiro do teste
    estimulo : process
        variable v : integer;
    begin
        sw_mostra <= '0';

        ------------------------------------------------------------------
        report "1) Calibracao com o comodo a 120 cm (3 rodadas)";
        dist_cm <= 120;
        wait until led(3) = '1' for 300 ms;
        assert led(3) = '1' and led(2 downto 0) = "111"
            report "ERRO: calibracao nao concluiu" severity error;
        assert alerta = '0' report "ERRO: alerta ligado sem ninguem" severity error;

        if CHECA_DISP then
            sw_mostra <= '1';
            wait for 150 ms;
            v := dig(3) * 1000 + dig(2) * 100 + dig(1) * 10 + dig(0);
            report "   distancia do comodo no display = " & integer'image(v) & " cm";
            assert v >= 119 and v <= 120
                report "ERRO: base deveria ser ~120 cm" severity error;
            sw_mostra <= '0';
        end if;

        ------------------------------------------------------------------
        report "2) Alguem passa na frente (50 cm)";
        dist_cm <= 50;
        wait for 80 ms;
        assert alerta = '1' and sensor = '0' and led(15) = '1'
            report "ERRO: alerta nao disparou" severity error;

        report "3) Pessoa sai - alerta deve apagar apos o hold";
        dist_cm <= 120;
        wait for 100 ms;
        assert alerta = '0' and sensor = '1' and led(15) = '0'
            report "ERRO: alerta nao apagou" severity error;

        ------------------------------------------------------------------
        report "4) Reset da distancia com calibracao instavel (60 cm e depois 90 cm)";
        dist_cm <= 60;
        btn_reset <= '1';
        wait for 10 us;
        assert led(3) = '0' and led(2 downto 0) = "000"
            report "ERRO: reset nao apagou a distancia" severity error;
        wait for 1 ms;
        btn_reset <= '0';
        wait for 15 ms;                                 -- no maximo 2 leituras a 60 cm
        dist_cm <= 90;                                  -- comodo "novo" = 90 cm
        wait until led(3) = '1' for 300 ms;
        assert led(3) = '1' report "ERRO: nao recalibrou" severity error;

        if CHECA_DISP then
            sw_mostra <= '1';
            wait for 150 ms;
            v := dig(3) * 1000 + dig(2) * 100 + dig(1) * 10 + dig(0);
            report "   nova distancia do comodo = " & integer'image(v) & " cm";
            assert v >= 89 and v <= 90
                report "ERRO: nova base deveria ser ~90 cm (leituras instaveis nao podem entrar na media)"
                severity error;
            sw_mostra <= '0';
        end if;

        ------------------------------------------------------------------
        report "5) Passagem com a nova base (40 cm)";
        dist_cm <= 40;
        wait for 80 ms;
        assert alerta = '1' report "ERRO: alerta nao disparou na nova base" severity error;

        report "TESTE CONCLUIDO";
        fim <= true;
        wait;
    end process;

end sim;
