----------------------------------------------------------------------------------
-- Ultrassom_Top - top-level (substitui o Block Design design_ultra da v8)
--
--  Entradas : clk, echo (sensor), btn_reset (BTNC), sw_mostra_base (SW0)
--  Saidas   : trigger (sensor), display 7 seg, LEDs de status, sinal de alerta
--
--  Display  : SW0 = 0 -> distancia ao vivo (cm)
--             SW0 = 1 -> distancia do comodo medida na calibracao (cm)
--  LEDs     : led0..led2 = rodadas concluidas (1, 2, 3)   led3 = calibrado
--             led15 = ALERTA (alguem passou na frente)
--  Alerta   : 'alerta' (pino JA1, ativo em 1) para buzzer/LED externo
--             'sensor' (ponto decimal do display, ativo em 0 como na v8)
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Ultrassom_Top is
    generic (
        G_PERIODO  : integer := 10000000;   -- ciclos entre disparos (0,1 s)
        G_DEBOUNCE : natural := 2000000;    -- 20 ms
        G_HOLD     : natural := 100000000   -- alerta ligado por 1 s
    );
    Port (
        clk            : in  STD_LOGIC;
        echo           : in  STD_LOGIC;
        btn_reset      : in  STD_LOGIC;
        sw_mostra_base : in  STD_LOGIC;
        trigger        : out STD_LOGIC;
        clkout         : out STD_LOGIC;
        led            : out STD_LOGIC_VECTOR (15 downto 0);
        seg            : out STD_LOGIC_VECTOR (6 downto 0);
        an             : out STD_LOGIC_VECTOR (3 downto 0);
        sensor         : out STD_LOGIC;
        alerta         : out STD_LOGIC
    );
end Ultrassom_Top;

architecture Structural of Ultrassom_Top is
    signal trig       : std_logic;
    signal clk_med    : std_logic;
    signal cont2_s    : std_logic_vector(31 downto 0);
    signal valido_s   : std_logic;
    signal base_s     : std_logic_vector(31 downto 0);
    signal disp_val   : std_logic_vector(31 downto 0);
    signal rodada_s   : std_logic_vector(1 downto 0);
    signal calib_s    : std_logic;
    signal alerta_s   : std_logic;
    signal rst_pulso  : std_logic;
    signal q0, q1, q2, q3 : std_logic_vector(3 downto 0);
begin

    u_disparo : entity work.disparo
        generic map ( PERIODO => G_PERIODO )
        port map ( clk => clk, trigger => trig, clkout => clk_med );

    u_mede : entity work.Mede
        port map ( clk => clk, echo => echo, cont2 => cont2_s, valido => valido_s );

    u_botao : entity work.Debounce_Botao
        generic map ( CICLOS => G_DEBOUNCE )
        port map ( clk => clk, btn => btn_reset, pulso => rst_pulso );

    u_comodo : entity work.Medidor_Comodo
        generic map ( HOLD_CICLOS => G_HOLD )
        port map ( clk => clk, reset => rst_pulso,
                   cont2 => cont2_s, valido => valido_s,
                   base => base_s, rodada => rodada_s,
                   calibrado => calib_s, alerta => alerta_s );

    -- o que vai para o display: leitura ao vivo ou distancia do comodo
    disp_val <= base_s when sw_mostra_base = '1' else cont2_s;

    u_gerador : entity work.gerador_cte
        port map ( clk => clk_med, cont2 => disp_val,
                   q3 => q3, q2 => q2, q1 => q1, q0 => q0 );

    u_disp : entity work.DISP
        port map ( q0 => q0, q1 => q1, q2 => q2, q3 => q3,
                   an => an, seg => seg, clk => clk );

    trigger <= trig;
    clkout  <= clk_med;

    led(0)           <= '1' when unsigned(rodada_s) >= 1 else '0';
    led(1)           <= '1' when unsigned(rodada_s) >= 2 else '0';
    led(2)           <= '1' when unsigned(rodada_s) >= 3 else '0';
    led(3)           <= calib_s;
    led(14 downto 4) <= (others => '0');
    led(15)          <= alerta_s;

    alerta <= alerta_s;
    sensor <= not alerta_s;

end Structural;
