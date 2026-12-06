-- sensor_barreira - teste de bancada do sensor da Z2 (G7)
-- Barreira optica (laser/IR + receptor): receptor em nivel baixo com o feixe interrompido; confira no modulo e troque NIVEL_ATIVO se for o contrario. Sensor ainda NAO comprado.
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/condicionador_entrada.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_barreira is
    port (
        clk : in  std_logic;   -- 100 MHz
        feixe    : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_barreira;

architecture Behavioral of sensor_barreira is
    signal det_i : std_logic;
begin
    U0: entity work.condicionador_entrada
        generic map (NIVEL_ATIVO => '0', TEMPO_FILTRO => 100_000)
        port map (clk => clk, entrada => feixe, det => det_i);
    led <= det_i;
end Behavioral;
