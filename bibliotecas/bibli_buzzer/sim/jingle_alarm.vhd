
--------------------------------------------------------------------------------
-- Alarme com Jingle Bells
-- Placa: Basys 3 (Artix-7 XC7A35T-1CPG236C)
-- Clock: 100 MHz
-- Entrada alarme = '1' -> buzzer toca em loop
-- Entrada alarme = '0' -> buzzer silencioso e musica reinicia
-- Andamento: semicolcheia = 125 ms
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity jingle_alarm is
    Port (
        clk    : in  STD_LOGIC;
        alarme : in  STD_LOGIC;
        buzzer : out STD_LOGIC
    );
end jingle_alarm;

architecture rtl of jingle_alarm is

    constant CLK_HZ      : natural := 100_000_000;
    constant TICK_CYCLES : natural := 12_500_000;
    constant GAP_CYCLES  : natural := 2_000_000;

    ----------------------------------------------------------------------------
    -- Notas musicais
    ----------------------------------------------------------------------------

    type note_t is (
        N_REST, D4, E4, FS4, G4, A4, B4, C5, D5, E5
    );

    -- Meio periodo de cada nota em ciclos de clock
    type half_t is array (note_t) of natural;

    constant HALF_PERIODS : half_t := (
        N_REST => 0,
        D4     => 170260,
        E4     => 151687,
        FS4    => 135139,
        G4     => 127551,
        A4     => 113636,
        B4     => 101239,
        C5     => 95556,
        D5     => 85179,
        E5     => 75872
    );

    ----------------------------------------------------------------------------
    -- Estrutura da partitura
    ----------------------------------------------------------------------------

    type step_t is record
        n : note_t;
        d : natural range 1 to 8;
    end record;

    type song_t is array (natural range <>) of step_t;

    constant C01 : song_t := ((D4,2),(B4,2),(A4,2),(G4,2));
    constant C02 : song_t := ((D4,6),(D4,1),(D4,1));
    constant C04 : song_t := (0 => (E4,8));
    constant C05 : song_t := ((E4,2),(C5,2),(B4,2),(A4,2));
    constant C06 : song_t := (0 => (FS4,8));
    constant C07 : song_t := ((D5,2),(D5,2),(C5,2),(A4,2));
    constant C08 : song_t := (0 => (B4,8));
    constant C10 : song_t := (0 => (D4,8));
    constant C12 : song_t := ((E4,6),(E4,2));

    constant C14 : song_t := ((D5,2),(D5,2),(D5,2),(D5,2));
    constant C15 : song_t := ((E5,2),(D5,2),(C5,2),(A4,2));
    constant C16 : song_t := ((G4,4),(D5,4));

    constant C17 : song_t := ((B4,3),(B4,1),(B4,4));
    constant C19 : song_t := ((B4,2),(D5,2),(G4,3),(A4,1));
    constant C20 : song_t := (0 => (B4,8));

    constant C21 : song_t := ((C5,2),(C5,2),(C5,3),(C5,1));
    constant C22 : song_t := ((C5,2),(B4,2),(B4,2),(B4,1),(B4,1));
    constant C23 : song_t := ((B4,2),(A4,2),(A4,2),(B4,2));
    constant C24 : song_t := ((A4,4),(D5,4));

    constant C32 : song_t := (0 => (G4,8));

    constant PAUSA : song_t := (0 => (N_REST,8));

    ----------------------------------------------------------------------------
    -- Musica completa
    ----------------------------------------------------------------------------

    constant SONG : song_t :=
        C01 & C02 & C01 & C04 & C05 & C06 & C07 & C08 &
        C01 & C10 & C01 & C12 & C05 &
        C14 & C15 & C16 &
        C17 & C17 & C19 & C20 &
        C21 & C22 & C23 & C24 &
        C17 & C17 & C19 & C20 &
        C21 & C22 & C07 & C32 &
        PAUSA;

    constant N_STEPS : natural := SONG'length;

    ----------------------------------------------------------------------------
    -- Sinais internos
    ----------------------------------------------------------------------------

    signal idx : natural range 0 to N_STEPS-1 := 0;

    signal unit_cnt : natural range 1 to 8 := 1;

    signal tick_cnt : natural range 0 to TICK_CYCLES-1 := 0;

    signal tone_cnt : natural range 0 to 262143 := 0;

    signal tone : STD_LOGIC := '0';

    signal half_period : natural range 0 to 262143 := 0;

    signal gate : STD_LOGIC;

    signal cur : step_t;

begin

    ----------------------------------------------------------------------------
    -- Seleciona a nota atual
    ----------------------------------------------------------------------------

    cur <= SONG(idx);

    half_period <= HALF_PERIODS(cur.n);

    ----------------------------------------------------------------------------
    -- Controle do silencio entre notas
    ----------------------------------------------------------------------------

    gate <= '0' when
        (unit_cnt = cur.d and tick_cnt >= TICK_CYCLES-GAP_CYCLES)
        else '1';

    ----------------------------------------------------------------------------
    -- Processo principal
    ----------------------------------------------------------------------------

    process(clk)
    begin

        if rising_edge(clk) then

            if alarme = '0' then

                -- Reinicia musica
                idx      <= 0;
                unit_cnt <= 1;
                tick_cnt <= 0;
                tone_cnt <= 0;
                tone     <= '0';

            else

                ------------------------------------------------------------
                -- Sequenciador musical
                ------------------------------------------------------------

                if tick_cnt = TICK_CYCLES-1 then

                    tick_cnt <= 0;

                    if unit_cnt = cur.d then

                        unit_cnt <= 1;

                        if idx = N_STEPS-1 then
                            idx <= 0;
                        else
                            idx <= idx + 1;
                        end if;

                    else

                        unit_cnt <= unit_cnt + 1;

                    end if;

                else

                    tick_cnt <= tick_cnt + 1;

                end if;

                ------------------------------------------------------------
                -- Gerador de onda quadrada do buzzer
                ------------------------------------------------------------

                if half_period = 0 or gate = '0' then

                    tone     <= '0';
                    tone_cnt <= 0;

                elsif tone_cnt >= half_period-1 then

                    tone_cnt <= 0;
                    tone     <= not tone;

                else

                    tone_cnt <= tone_cnt + 1;

                end if;

            end if;

        end if;

    end process;

    ----------------------------------------------------------------------------
    -- Saida do buzzer
    ----------------------------------------------------------------------------

    buzzer <= tone;

end rtl;
