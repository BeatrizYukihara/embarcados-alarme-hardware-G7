-- sensor_capacitivo - teste de bancada do sensor da Z3 (G7)
-- TTP223: saida alta enquanto tocado (modo padrao). Antes so tinha os 2 FF; agora usa o mesmo filtro dos outros. Removida do XDC a linha CLOCK_DEDICATED_ROUTE de echo_IBUF (net inexistente).
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/condicionador_entrada.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_capacitivo is
    port (
        clk : in  std_logic;   -- 100 MHz
        touch    : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_capacitivo;

architecture Behavioral of sensor_capacitivo is
    signal det_i : std_logic;
begin
    U0: entity work.condicionador_entrada
        generic map (NIVEL_ATIVO => '1', TEMPO_FILTRO => 100_000)
        port map (clk => clk, entrada => touch, det => det_i);
    led <= det_i;
end Behavioral;
