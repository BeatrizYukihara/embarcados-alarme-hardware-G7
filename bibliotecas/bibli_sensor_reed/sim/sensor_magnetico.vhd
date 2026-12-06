-- sensor_magnetico - teste de bancada do sensor da Z3 (G7)
-- Reed: 1 = porta aberta (ima afastado). Com pull-up, a ampola fechada da 0. Filtro de 10 ms elimina o bounce mecanico. Para detectar fio cortado, use ligacao supervisionada (resistor de fim de linha) - ainda nao implementado.
-- No projeto final o modulo de ../comum vai direto para R ou U da MEF_ZONA.
-- Depende de ../comum/condicionador_entrada.vhd
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity sensor_magnetico is
    port (
        clk : in  std_logic;   -- 100 MHz
        reed     : in  std_logic;   -- Pmod JA1 (J1), somente 3,3 V
        led : out std_logic    -- LD0 aceso = evento valido
    );
end sensor_magnetico;

architecture Behavioral of sensor_magnetico is
    signal det_i : std_logic;
begin
    U0: entity work.condicionador_entrada
        generic map (NIVEL_ATIVO => '1', TEMPO_FILTRO => 1_000_000)
        port map (clk => clk, entrada => reed, det => det_i);
    led <= det_i;
end Behavioral;
