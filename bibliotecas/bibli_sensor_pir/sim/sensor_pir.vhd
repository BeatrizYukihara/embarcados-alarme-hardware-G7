-- sensor_pir - teste de bancada do sensor da Z1 (G7)
-- PIR HC-SR501: OUT alto durante movimento (fica alto alguns segundos). Saida 3,3 V, pode ligar direto.
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/condicionador_entrada.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_pir is
    port (
        clk : in  std_logic;   -- 100 MHz
        pir      : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_pir;

architecture Behavioral of sensor_pir is
    signal det_i : std_logic;
begin
    U0: entity work.condicionador_entrada
        generic map (NIVEL_ATIVO => '1', TEMPO_FILTRO => 100_000)
        port map (clk => clk, entrada => pir, det => det_i);
    led <= det_i;
end Behavioral;
