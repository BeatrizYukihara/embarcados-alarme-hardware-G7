-- sensor_forca - teste de bancada do sensor da Z2 (G7)
-- FSR402 e ANALOGICO: ligar num comparador (ex.: LM393 + trimpot) e trazer a saida digital ate a Basys 3. Filtro de 10 ms para pressao estavel. Sensor ainda NAO comprado.
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/condicionador_entrada.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_forca is
    port (
        clk : in  std_logic;   -- 100 MHz
        pressao  : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_forca;

architecture Behavioral of sensor_forca is
    signal det_i : std_logic;
begin
    U0: entity work.condicionador_entrada
        generic map (NIVEL_ATIVO => '1', TEMPO_FILTRO => 1_000_000)
        port map (clk => clk, entrada => pressao, det => det_i);
    led <= det_i;
end Behavioral;
