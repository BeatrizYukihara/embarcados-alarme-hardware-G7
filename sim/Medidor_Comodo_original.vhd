----------------------------------------------------------------------------------
-- Medidor_Comodo_orig
--
--  CALIBRANDO  : faz 3 rodadas de medicao (3 leituras validas do sensor).
--                Se as 3 leituras diferirem mais que 1/2^TOL_SHIFT (12,5 %),
--                alguem se mexeu durante a calibracao -> descarta e recomeca.
--  DIVIDINDO   : base = soma / 3  (divisao serial, 24 ciclos de clock)
--  MONITORANDO : compara cada leitura com o limiar (base - base/2^LIM_SHIFT).
--                CONFIRMA leituras seguidas abaixo do limiar = alguem passou
--                na frente -> alerta fica ligado por HOLD_CICLOS.
--
--  reset (pulso de 1 ciclo) apaga a distancia e volta para CALIBRANDO.
--
--  Unidade das leituras: ciclos de clock do echo (10 ns a 100 MHz).
--  Conversao usada no projeto (igual ao gerador_cte): cm = ciclos * 17 / 100000.
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Medidor_Comodo_orig is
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
end Medidor_Comodo_orig;

architecture Behavioral of Medidor_Comodo_orig is

    type estado_t is (CALIBRANDO, DIVIDINDO, MONITORANDO);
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

    signal hits   : natural range 0 to 7 := 0;
    signal hold   : natural range 0 to HOLD_CICLOS := 0;

begin

    process(clk)
        variable leit  : unsigned(23 downto 0);
        variable nmin  : unsigned(23 downto 0);
        variable nmax  : unsigned(23 downto 0);
        variable nsoma : unsigned(23 downto 0);
        variable rv    : unsigned(2 downto 0);
        variable qn    : unsigned(23 downto 0);
        variable ok    : boolean;
    begin
        if rising_edge(clk) then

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
                        if valido = '1' then
                            ok := (unsigned(cont2) >= MIN_CICLOS) and
                                  (unsigned(cont2) <= MAX_CICLOS);
                            if ok then
                                leit := unsigned(cont2(23 downto 0));

                                if rod = 0 then
                                    nmin := leit;  nmax := leit;  nsoma := leit;
                                else
                                    if leit < vmin then nmin := leit; else nmin := vmin; end if;
                                    if leit > vmax then nmax := leit; else nmax := vmax; end if;
                                    nsoma := soma + leit;
                                end if;

                                if rod = 2 then
                                    -- terceira rodada: confere se as 3 leituras concordam
                                    if (nmax - nmin) > shift_right(nmax, TOL_SHIFT) then
                                        rod  <= (others => '0');          -- instavel: recomeca
                                        soma <= (others => '0');
                                    else
                                        soma   <= nsoma;
                                        rod    <= "11";
                                        quoc   <= (others => '0');
                                        resto  <= (others => '0');
                                        idx    <= 23;
                                        estado <= DIVIDINDO;
                                    end if;
                                else
                                    vmin <= nmin;
                                    vmax <= nmax;
                                    soma <= nsoma;
                                    rod  <= rod + 1;
                                end if;
                            end if;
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
                        if valido = '1' then
                            ok := (unsigned(cont2) >= MIN_CICLOS) and
                                  (unsigned(cont2) <= MAX_CICLOS);
                            if ok then
                                leit := unsigned(cont2(23 downto 0));
                                if leit < limiar then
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
