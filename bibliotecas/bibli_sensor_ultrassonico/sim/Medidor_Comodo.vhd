----------------------------------------------------------------------------------
-- Medidor_Comodo
--
--  CALIBRANDO  : faz 3 rodadas de medicao (3 leituras validas do sensor).
--  VERIFICA    : se as 3 leituras diferirem mais que 1/2^TOL_SHIFT (12,5 %),
--                alguem se mexeu durante a calibracao -> descarta e recomeca.
--  DIVIDINDO   : base = soma / 3  (divisao serial, 24 ciclos de clock)
--  MONITORANDO : compara cada leitura com o limiar (base - base/2^LIM_SHIFT).
--                CONFIRMA leituras seguidas abaixo do limiar = alguem passou
--                na frente -> alerta fica ligado por HOLD_CICLOS.
--
--  reset (pulso de 1 ciclo) apaga a distancia e volta para CALIBRANDO.
--
--  A leitura e a checagem de faixa passam por um registrador (leit_r/novo_r)
--  antes da MEF, para fechar o timing a 100 MHz (atraso de 1 ciclo).
--
--  Unidade das leituras: ciclos de clock do echo (10 ns a 100 MHz).
--  Conversao usada no projeto (igual ao gerador_cte): cm = ciclos * 17 / 100000.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Medidor_Comodo is
    generic (
        MIN_CICLOS  : natural := 11765;      -- leitura minima valida  (~2 cm)
        MAX_CICLOS  : natural := 2352941;    -- leitura maxima valida  (~400 cm)
        TOL_SHIFT   : natural := 3;          -- tolerancia entre rodadas (12,5 %)
        LIM_SHIFT   : natural := 3;          -- alerta se leitura < 87,5 % da base
        CONFIRMA    : natural := 2;          -- leituras seguidas para confirmar (1 a 7)
        HOLD_CICLOS : natural := 100000000   -- alerta ligado por 1 s (100 MHz)
    );
    Port (
        clk       : in  STD_LOGIC;
        reset     : in  STD_LOGIC;                        -- pulso de 1 ciclo
        cont2     : in  STD_LOGIC_VECTOR (31 downto 0);   -- do bloco Mede
        valido    : in  STD_LOGIC;                        -- do bloco Mede
        base      : out STD_LOGIC_VECTOR (31 downto 0);   -- distancia do comodo (ciclos)
        rodada    : out STD_LOGIC_VECTOR (1 downto 0);    -- rodadas concluidas (0 a 3)
        calibrado : out STD_LOGIC;                        -- '1' = monitorando
        alerta    : out STD_LOGIC                         -- '1' = alguem passou na frente
    );
end Medidor_Comodo;

architecture Behavioral of Medidor_Comodo is

    type estado_t is (CALIBRANDO, VERIFICA, DIVIDINDO, MONITORANDO);
    signal estado : estado_t := CALIBRANDO;

    signal rod    : unsigned(1 downto 0)  := (others => '0');
    signal soma   : unsigned(23 downto 0) := (others => '0');
    signal vmin   : unsigned(23 downto 0) := (others => '0');
    signal vmax   : unsigned(23 downto 0) := (others => '0');

    -- divisao serial por 3
    signal quoc   : unsigned(23 downto 0) := (others => '0');
    signal resto  : unsigned(1 downto 0)  := (others => '0');
    signal idx    : integer range 0 to 23 := 23;

    signal base_r : unsigned(23 downto 0) := (others => '0');
    signal limiar : unsigned(23 downto 0) := (others => '0');

    -- leitura registrada (quebra o caminho Mede -> MEF)
    signal leit_r : unsigned(23 downto 0) := (others => '0');
    signal novo_r : std_logic := '0';

    signal hits   : natural range 0 to 7 := 0;
    signal hold   : natural range 0 to HOLD_CICLOS := 0;

begin

    process(clk)
        variable rv    : unsigned(2 downto 0);
        variable qn    : unsigned(23 downto 0);
    begin
        if rising_edge(clk) then

            -- estagio 1: guarda a leitura e se ela esta na faixa valida
            leit_r <= unsigned(cont2(23 downto 0));
            if valido = '1' and unsigned(cont2) >= MIN_CICLOS
                            and unsigned(cont2) <= MAX_CICLOS then
                novo_r <= '1';
            else
                novo_r <= '0';
            end if;

            if reset = '1' then
                estado <= CALIBRANDO;
                rod    <= (others => '0');
                soma   <= (others => '0');
                vmin   <= (others => '0');
                vmax   <= (others => '0');
                base_r <= (others => '0');
                limiar <= (others => '0');
                hits   <= 0;
                hold   <= 0;
            else

                -- temporizador do alerta (recarregado mais abaixo se houver nova deteccao)
                if hold > 0 then
                    hold <= hold - 1;
                end if;

                case estado is

                    ------------------------------------------------------------
                    when CALIBRANDO =>
                        if novo_r = '1' then
                            if rod = 0 then
                                vmin <= leit_r;
                                vmax <= leit_r;
                                soma <= leit_r;
                            else
                                if leit_r < vmin then vmin <= leit_r; end if;
                                if leit_r > vmax then vmax <= leit_r; end if;
                                soma <= soma + leit_r;
                            end if;

                            if rod = 2 then
                                rod    <= "11";
                                estado <= VERIFICA;
                            else
                                rod <= rod + 1;
                            end if;
                        end if;

                    ------------------------------------------------------------
                    when VERIFICA =>
                        -- confere se as 3 leituras concordam
                        if (vmax - vmin) > shift_right(vmax, TOL_SHIFT) then
                            rod    <= (others => '0');            -- instavel: recomeca
                            soma   <= (others => '0');
                            estado <= CALIBRANDO;
                        else
                            quoc   <= (others => '0');
                            resto  <= (others => '0');
                            idx    <= 23;
                            estado <= DIVIDINDO;
                        end if;

                    ------------------------------------------------------------
                    when DIVIDINDO =>
                        rv := resto & soma(idx);
                        qn := quoc;
                        if rv >= 3 then
                            rv := rv - 3;
                            qn(idx) := '1';
                        else
                            qn(idx) := '0';
                        end if;
                        resto <= rv(1 downto 0);
                        quoc  <= qn;

                        if idx = 0 then
                            base_r <= qn;
                            limiar <= qn - shift_right(qn, LIM_SHIFT);
                            hits   <= 0;
                            estado <= MONITORANDO;
                        else
                            idx <= idx - 1;
                        end if;

                    ------------------------------------------------------------
                    when MONITORANDO =>
                        if novo_r = '1' then
                            if leit_r < limiar then
                                if hits + 1 >= CONFIRMA then
                                    hold <= HOLD_CICLOS;              -- alguem passou!
                                end if;
                                if hits < 7 then
                                    hits <= hits + 1;
                                end if;
                            else
                                hits <= 0;
                            end if;
                        end if;

                end case;
            end if;
        end if;
    end process;

    base      <= std_logic_vector(resize(base_r, 32));
    rodada    <= std_logic_vector(rod);
    calibrado <= '1' when estado = MONITORANDO else '0';
    alerta    <= '1' when hold > 0 else '0';

end Behavioral;
