-- Entidade principal da biblioteca: RC522 + leitor de UID + desarme de alarme.
-- Instancie com:  entity rfid_lib.rfid_alarm_disarm generic map (...) port map (...)
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity rfid_alarm_disarm is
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
        clk         : in  std_logic;                       -- 100 MHz
        -- RC522
        rc522_cs_n  : out std_logic;
        rc522_sck   : out std_logic;
        rc522_mosi  : out std_logic;
        rc522_miso  : in  std_logic;
        rc522_rst_n : out std_logic;
        -- alarme
        alarm_in    : in  std_logic;
        alarm_out   : out std_logic;
        learn       : in  std_logic_vector(3 downto 0) := (others => '0');
        -- status
        uid         : out std_logic_vector(31 downto 0);
        uid_valid   : out std_logic;
        authorized  : out std_logic;
        denied      : out std_logic;
        init_done   : out std_logic;
        card_seen   : out std_logic;
        heartbeat   : out std_logic;
        dbg0        : out std_logic_vector(15 downto 0);
        dbg1        : out std_logic_vector(15 downto 0);
        dbg2        : out std_logic_vector(15 downto 0)
    );
end rfid_alarm_disarm;

architecture rtl of rfid_alarm_disarm is
    signal uid_s   : std_logic_vector(31 downto 0);
    signal valid_s : std_logic;
begin
    uid       <= uid_s;
    uid_valid <= valid_s;

    READER: entity work.mfrc522_uid_reader
        port map (
            clk => clk, rst_n => rc522_rst_n,
            spi_sck => rc522_sck, spi_mosi => rc522_mosi,
            spi_miso => rc522_miso, spi_cs_n => rc522_cs_n,
            uid => uid_s, uid_valid => valid_s, init_done => init_done,
            card_seen => card_seen, heartbeat => heartbeat,
            dbg0 => dbg0, dbg1 => dbg1, dbg2 => dbg2);

    GUARD: entity work.uid_alarm_guard
        generic map (
            N_UIDS => N_UIDS,
            UID_0 => UID_0, UID_1 => UID_1, UID_2 => UID_2, UID_3 => UID_3,
            LATCH_ALARM => LATCH_ALARM, REQUIRE_NEW_TAP => REQUIRE_NEW_TAP)
        port map (
            clk => clk, alarm_in => alarm_in,
            uid => uid_s, uid_valid => valid_s, learn => learn,
            alarm_out => alarm_out, authorized => authorized, denied => denied);
end rtl;
