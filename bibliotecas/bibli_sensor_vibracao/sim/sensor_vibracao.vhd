-- sensor_vibracao - teste de bancada do sensor da Z4 (G7)
-- SW-420 gera pulsos curtos. Usa detector_pulsos: 1 pulso valida (N_PULSOS=1) e retem 1 s. Confira a polaridade do DO no seu modulo (LED do modulo) e ajuste NIVEL_ATIVO. Alimentado em 5 V o DO sai em 5 V: alimente em 3,3 V.
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/detector_pulsos.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_vibracao is
    port (
        clk : in  std_logic;   -- 100 MHz
        vibracao : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_vibracao;

architecture Behavioral of sensor_vibracao is
    signal det_i : std_logic;
begin
    U0: entity work.detector_pulsos
        generic map (NIVEL_ATIVO => '1', N_PULSOS => 1,
                     JANELA => 20_000_000, RETENCAO => 100_000_000)
        port map (clk => clk, entrada => vibracao, det => det_i);
    led <= det_i;
end Behavioral;
