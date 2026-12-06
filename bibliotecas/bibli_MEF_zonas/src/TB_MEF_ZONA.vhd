-- =====================================================================
-- TB_MEF_ZONA - testbench autoverificavel da MEF_ZONA
-- Cobre o slide 15 (injecao de falhas) e o roteiro de aceitacao:
--  T1 reset -> ISOLADA          T7  RU=11 direto em VIGIA
--  T2 so R: AL imediato, DEG     T8  F=1 com evidencia: AL_DEG sem espera
--     exatamente apos Tcorr      T9  EN=0 em AL_NORMAL -> ISOLADA
--  T3 01->10->00 nao reinicia t  T10 desarme em VIGIA e em CONFIRMA
--  T4 RU=11 antes do limite      T11 saida de AL_DEG (ACK + DIAG_OK)
--  T5 RU=11 no limite            T12 modo TESTE (INJ_R) sem tocar R
--  T6 RU=11 depois do limite
-- Tcorr reduzido para 10 ciclos. Rodar ate "FIM" sem nenhum ERRO.
-- =====================================================================
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use std.env.all;

entity TB_MEF_ZONA is
end TB_MEF_ZONA;

architecture Simulation of TB_MEF_ZONA is
    constant N : positive := 10;          -- Tcorr em ciclos
    constant T : time := 10 ns;           -- 100 MHz

    signal CLK, RESET : std_logic := '0';
    signal EN, DESARM, ARM, DIAG, R, U, F, ACK : std_logic := '0';
    signal TESTE, INJ_R, INJ_U, INJ_F : std_logic := '0';
    signal AL, DEG, EM_TESTE : std_logic;
    signal ESTADO : std_logic_vector(2 downto 0);

    constant S_ISO : std_logic_vector(2 downto 0) := "000";
    constant S_MON : std_logic_vector(2 downto 0) := "001";
    constant S_VIG : std_logic_vector(2 downto 0) := "010";
    constant S_CNF : std_logic_vector(2 downto 0) := "011";
    constant S_ALN : std_logic_vector(2 downto 0) := "100";
    constant S_ALD : std_logic_vector(2 downto 0) := "101";

    signal erros : natural := 0;
begin
    CLK <= not CLK after T/2;

    DUT: entity work.MEF_ZONA
        generic map (Tcorr_CYCLES => N)
        port map (CLK => CLK, RESET => RESET, EN => EN,
                  CENTRAL_DESARMADA => DESARM, ARM_ACEITO => ARM,
                  DIAG_OK => DIAG, R => R, U => U, F => F, ACK_DEG => ACK,
                  TESTE => TESTE, INJ_R => INJ_R, INJ_U => INJ_U, INJ_F => INJ_F,
                  AL => AL, DEG => DEG, EM_TESTE => EM_TESTE, ESTADO => ESTADO);

    process
        -- espera n bordas de subida e mais 1 ns para ler as saidas
        procedure tick(k : natural := 1) is
        begin
            for i in 1 to k loop wait until rising_edge(CLK); end loop;
            wait for 1 ns;
        end procedure;

        procedure confere(nome : string; e : std_logic_vector(2 downto 0);
                          al_e, deg_e : std_logic) is
        begin
            if ESTADO /= e or AL /= al_e or DEG /= deg_e then
                report "ERRO " & nome & ": estado=" & to_string(ESTADO) &
                       " AL=" & std_logic'image(AL) & " DEG=" & std_logic'image(DEG) &
                       " (esperado " & to_string(e) & " " & std_logic'image(al_e) &
                       " " & std_logic'image(deg_e) & ")" severity error;
                erros <= erros + 1;
            else
                report "ok   " & nome;
            end if;
        end procedure;

        -- leva a zona do reset ate VIGIA (armada, sensores em repouso)
        procedure arma is
        begin
            R <= '0'; U <= '0'; F <= '0'; ACK <= '0'; TESTE <= '0';
            RESET <= '1'; tick; RESET <= '0';
            EN <= '1'; DESARM <= '1'; DIAG <= '1'; tick;         -- MONITORA
            DESARM <= '0'; ARM <= '1'; tick; ARM <= '0';         -- VIGIA
        end procedure;

        variable ciclos : natural;
    begin
        -- T1 ---------------------------------------------------------
        RESET <= '1'; tick(2); RESET <= '0'; tick;
        confere("T1 reset em ISOLADA", S_ISO, '0', '1');

        -- T2: so R -> AL imediato, DEG exatamente Tcorr depois --------
        arma; confere("T2 armou (VIGIA)", S_VIG, '0', '0');
        R <= '1'; tick;
        confere("T2 so R: AL imediato", S_CNF, '1', '0');
        ciclos := 0;
        while DEG = '0' and ciclos < 3*N loop tick; ciclos := ciclos + 1; end loop;
        if ciclos /= N then
            report "ERRO T2: DEG subiu " & integer'image(ciclos) &
                   " ciclos apos AL (esperado " & integer'image(N) & ")" severity error;
            erros <= erros + 1;
        else
            report "ok   T2 DEG exatamente Tcorr apos AL";
        end if;
        confere("T2 AL_DEG", S_ALD, '1', '1');
        R <= '0';

        -- T3: 01 -> 10 -> 00 nao reinicia o contador -----------------
        arma;
        R <= '0'; U <= '1'; tick;            -- 1a evidencia (t = 0)
        R <= '1'; U <= '0'; tick;
        R <= '0'; U <= '0'; tick(N-2);       -- total N-1 bordas apos AL
        confere("T3 ainda em CONFIRMA em t=Tcorr-1", S_CNF, '1', '0');
        tick;                                 -- t = Tcorr
        confere("T3 DEG em t=Tcorr mesmo com troca 01->10->00", S_ALD, '1', '1');

        -- T4: RU = 11 antes do limite --------------------------------
        arma; R <= '1'; tick; tick(N/2); U <= '1'; tick;
        confere("T4 RU=11 antes de Tcorr", S_ALN, '1', '0');
        R <= '0'; U <= '0';

        -- T5: RU = 11 exatamente no limite (t = Tcorr) ----------------
        arma; R <= '1'; tick; tick(N-1); U <= '1'; tick;   -- 11 na borda t = Tcorr
        confere("T5 RU=11 no limite confirma", S_ALN, '1', '0');
        R <= '0'; U <= '0';

        -- T6: RU = 11 depois do limite -> DEG retido ------------------
        arma; R <= '1'; tick; tick(N+2); U <= '1'; tick(2);
        confere("T6 RU=11 apos Tcorr: DEG retido", S_ALD, '1', '1');
        R <= '0'; U <= '0';

        -- T7: RU = 11 direto em VIGIA --------------------------------
        arma; R <= '1'; U <= '1'; tick;
        confere("T7 RU=11 em VIGIA -> AL_NORMAL", S_ALN, '1', '0');
        R <= '0'; U <= '0';

        -- T8: F = 1 com evidencia -> AL_DEG sem esperar ---------------
        arma; F <= '1'; tick;
        confere("T8a F=1 sem evidencia: VIGIA com DEG=F", S_VIG, '0', '1');
        U <= '1'; tick;
        confere("T8b F=1 + evidencia: AL_DEG imediato", S_ALD, '1', '1');
        F <= '0'; U <= '0';

        -- T9: EN = 0 em AL_NORMAL -> ISOLADA --------------------------
        arma; R <= '1'; U <= '1'; tick; R <= '0'; U <= '0';
        EN <= '0'; tick;
        confere("T9 EN=0 em AL_NORMAL -> ISOLADA", S_ISO, '0', '1');
        EN <= '1';

        -- T10: desarme em VIGIA e em CONFIRMA -------------------------
        arma; DESARM <= '1'; tick;
        confere("T10a desarme em VIGIA -> MONITORA", S_MON, '0', '0');
        R <= '1'; tick(N+2);
        confere("T10b desarmada ignora sensor", S_MON, '0', '0');
        R <= '0';
        arma; R <= '1'; tick; R <= '0'; DESARM <= '1'; tick;
        confere("T10c desarme em CONFIRMA -> MONITORA", S_MON, '0', '0');

        -- T11: saida de AL_DEG ----------------------------------------
        arma; F <= '1'; R <= '1'; tick; R <= '0'; F <= '0';
        DESARM <= '1'; tick(3);
        confere("T11a desarmou mas sem ACK: DEG retido", S_ALD, '1', '1');
        ACK <= '1'; DIAG <= '0'; tick(2);
        confere("T11b ACK sem teste valido: DEG retido", S_ALD, '1', '1');
        DIAG <= '1'; tick;
        confere("T11c ACK + DIAG_OK -> MONITORA", S_MON, '0', '0');
        ACK <= '0';

        -- T12: modo TESTE ---------------------------------------------
        arma; TESTE <= '1'; INJ_R <= '1'; tick;
        confere("T12 TESTE: INJ_R dispara sem tocar R", S_CNF, '1', '0');
        if EM_TESTE /= '1' then
            report "ERRO T12: EM_TESTE nao sinalizado" severity error;
            erros <= erros + 1;
        end if;
        TESTE <= '0'; INJ_R <= '0';

        tick;
        if erros = 0 then
            report "FIM: todos os testes passaram";
        else
            report "FIM: " & integer'image(erros) & " erro(s)" severity failure;
        end if;
        stop;
        wait;
    end process;
end Simulation;
