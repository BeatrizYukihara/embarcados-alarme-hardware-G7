-- =====================================================================
-- condicionador_entrada - modulo UNICO para sensores de nivel
-- (PIR, barreira optica, forca/comparador, reed, capacitivo).
--  1. Sincroniza a entrada assincrona (2 FF, evita metastabilidade).
--  2. Normaliza a polaridade (NIVEL_ATIVO) -> det = 1 sempre = evento.
--  3. Filtro de persistencia: det sobe so apos TEMPO_FILTRO ciclos
--     estaveis no nivel ativo; cai assim que o nivel sai.
-- Antes havia 7 copias deste codigo, uma por sensor.
-- =====================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity condicionador_entrada is
    generic (
        NIVEL_ATIVO  : std_logic := '1';     -- nivel eletrico de deteccao
        TEMPO_FILTRO : positive  := 100_000  -- ciclos (100 MHz: 1 ms)
    );
    port (
        clk     : in  std_logic;
        entrada : in  std_logic;             -- pino do sensor (3,3 V!)
        det     : out std_logic              -- 1 = evento valido
    );
end condicionador_entrada;

architecture Behavioral of condicionador_entrada is
    signal s1, s2   : std_logic := not NIVEL_ATIVO;
    signal contador : natural range 0 to TEMPO_FILTRO := 0;
    signal det_r    : std_logic := '0';
begin
    process(clk)
    begin
        if rising_edge(clk) then
            s1 <= entrada;
            s2 <= s1;
            if s2 = NIVEL_ATIVO then
                if contador < TEMPO_FILTRO then
                    contador <= contador + 1;
                else
                    det_r <= '1';
                end if;
            else
                contador <= 0;
                det_r    <= '0';
            end if;
        end if;
    end process;
    det <= det_r;
end Behavioral;
