-- =====================================================================
-- detector_pulsos - sensores que geram PULSOS CURTOS (vibracao SW-420,
-- microfone KY-038). Um filtro de nivel estavel de 1 ms descartaria o
-- proprio evento, entao aqui:
--  1. Sincroniza (2 FF) e detecta a borda de entrada no nivel ativo.
--  2. Conta pulsos dentro de uma janela de JANELA ciclos.
--  3. Com N_PULSOS ou mais na janela, det = 1 e fica retido por
--     RETENCAO ciclos (renova a cada novo pulso). Assim a MEF ve um
--     nivel estavel, e pulsos isolados (ruido) sao ignorados.
-- =====================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity detector_pulsos is
    generic (
        NIVEL_ATIVO : std_logic := '1';
        N_PULSOS    : positive  := 2;            -- pulsos para validar
        JANELA      : positive  := 20_000_000;   -- 200 ms a 100 MHz
        RETENCAO    : positive  := 100_000_000   -- 1 s a 100 MHz
    );
    port (
        clk     : in  std_logic;
        entrada : in  std_logic;
        det     : out std_logic
    );
end detector_pulsos;

architecture Behavioral of detector_pulsos is
    signal s1, s2, s3 : std_logic := not NIVEL_ATIVO;
    signal borda      : std_logic;
    signal n          : natural range 0 to N_PULSOS := 0;
    signal t_jan      : natural range 0 to JANELA := 0;
    signal t_ret      : natural range 0 to RETENCAO := 0;
begin
    borda <= '1' when s2 = NIVEL_ATIVO and s3 /= NIVEL_ATIVO else '0';

    process(clk)
    begin
        if rising_edge(clk) then
            s1 <= entrada; s2 <= s1; s3 <= s2;

            -- janela de contagem: abre no 1o pulso, fecha apos JANELA
            if borda = '1' then
                if n = 0 then
                    t_jan <= JANELA;
                end if;
                if n < N_PULSOS then
                    n <= n + 1;
                end if;
            elsif t_jan > 0 then
                t_jan <= t_jan - 1;
            else
                n <= 0;
            end if;

            -- retencao: recarrega quando a contagem atinge N_PULSOS
            if (n = N_PULSOS - 1 and borda = '1') or (n = N_PULSOS and borda = '1') then
                t_ret <= RETENCAO;
            elsif t_ret > 0 then
                t_ret <= t_ret - 1;
            end if;
        end if;
    end process;

    det <= '1' when t_ret > 0 else '0';
end Behavioral;
