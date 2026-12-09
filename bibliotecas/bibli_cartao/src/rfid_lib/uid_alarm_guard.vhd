-- Desarma um alarme quando um UID autorizado e apresentado.
--   LATCH_ALARM = true : a subida de alarm_in liga o alarme (travado) ate um UID autorizado.
--   LATCH_ALARM = false: alarm_out = alarm_in, mas e silenciado por um UID autorizado
--                        ate alarm_in voltar a '0'.
--   REQUIRE_NEW_TAP = true: exige tirar e reaproximar o cartao (cartao esquecido na antena
--                        nao desarma). false: cartao presente desarma na hora.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity uid_alarm_guard is
    generic (
        N_UIDS          : integer range 1 to 4 := 2;
        UID_0           : std_logic_vector(31 downto 0) := (others => '0');
        UID_1           : std_logic_vector(31 downto 0) := (others => '0');
        UID_2           : std_logic_vector(31 downto 0) := (others => '0');
        UID_3           : std_logic_vector(31 downto 0) := (others => '0');
        LATCH_ALARM     : boolean := true;
        REQUIRE_NEW_TAP : boolean := false
    );
    port (
        clk        : in  std_logic;
        alarm_in   : in  std_logic;
        uid        : in  std_logic_vector(31 downto 0);
        uid_valid  : in  std_logic;
        learn      : in  std_logic_vector(3 downto 0) := (others => '0');  -- '1' grava o UID lido no slot i
        alarm_out  : out std_logic;
        authorized : out std_logic;   -- UID autorizado presente
        denied     : out std_logic    -- UID valido, mas nao autorizado
    );
end uid_alarm_guard;

architecture rtl of uid_alarm_guard is
    type uid_array_t is array (0 to 3) of std_logic_vector(31 downto 0);
    signal auth_uid   : uid_array_t := (UID_0, UID_1, UID_2, UID_3);
    signal match      : std_logic := '0';
    signal auth_prev  : std_logic := '0';
    signal alarm_prev : std_logic := '0';
    signal active     : std_logic := '0';
    signal silenced   : std_logic := '0';
begin
    process(uid, uid_valid, auth_uid)
        variable m : boolean;
    begin
        m := false;
        if uid_valid = '1' then
            if N_UIDS >= 1 and uid = auth_uid(0) then m := true; end if;
            if N_UIDS >= 2 and uid = auth_uid(1) then m := true; end if;
            if N_UIDS >= 3 and uid = auth_uid(2) then m := true; end if;
            if N_UIDS >= 4 and uid = auth_uid(3) then m := true; end if;
        end if;
        if m then match <= '1'; else match <= '0'; end if;
    end process;

    authorized <= match;
    denied     <= uid_valid and not match;

    process(clk)
        variable ev : std_logic;
    begin
        if rising_edge(clk) then
            alarm_prev <= alarm_in;
            auth_prev  <= match;

            -- Cadastro: segurando learn(i) com um cartao na antena, o UID vira o autorizado i
            for i in 0 to 3 loop
                if learn(i) = '1' and uid_valid = '1' then
                    auth_uid(i) <= uid;
                end if;
            end loop;

            if REQUIRE_NEW_TAP then
                ev := match and not auth_prev;
            else
                ev := match;
            end if;

            if LATCH_ALARM then
                if ev = '1' then
                    active <= '0';
                elsif alarm_in = '1' and alarm_prev = '0' then
                    active <= '1';
                end if;
            else
                if alarm_in = '0' then
                    silenced <= '0';
                elsif ev = '1' then
                    silenced <= '1';
                end if;
            end if;
        end if;
    end process;

    alarm_out <= active when LATCH_ALARM else (alarm_in and not silenced);
end rtl;
