-- sensor_microfone - teste de bancada do sensor da Z4 (G7)
-- KY-038 (D0): antes era so led <= som, sem clock. Agora usa detector_pulsos: 2 pulsos em 200 ms validam, retem 1 s (evita disparo por um estalo). Ajuste o trimpot e confira a polaridade. Alimente em 3,3 V.
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/detector_pulsos.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_microfone is
    port (
        clk : in  std_logic;   -- 100 MHz
        som      : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_microfone;

architecture Behavioral of sensor_microfone is
    signal det_i : std_logic;
begin
    U0: entity work.detector_pulsos
        generic map (NIVEL_ATIVO => '1', N_PULSOS => 2,
                     JANELA => 20_000_000, RETENCAO => 100_000_000)
        port map (clk => clk, entrada => som, det => det_i);
    led <= det_i;
end Behavioral;
