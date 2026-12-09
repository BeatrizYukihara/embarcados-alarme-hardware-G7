-- Top de demonstracao (Basys 3): usa a biblioteca rfid_lib.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library rfid_lib;

entity top_rfid_display is
    Port (
        clk         : in  std_logic;
        btnU        : in  std_logic;                      -- alterna metade do UID no display
        btnD        : in  std_logic;                      -- ATIVA O ALARME (teste)
        btnL        : in  std_logic;                      -- segurar + cartao: cadastra o CARTAO
        btnR        : in  std_logic;                      -- segurar + chaveiro: cadastra o CHAVEIRO
        sw          : in  std_logic_vector(1 downto 0);
        rc522_cs_n  : out std_logic;
        rc522_sck   : out std_logic;
        rc522_mosi  : out std_logic;
        rc522_miso  : in  std_logic;
        rc522_rst_n : out std_logic;
        seg         : out std_logic_vector(6 downto 0);
        an          : out std_logic_vector(3 downto 0);
        dp          : out std_logic;
        led         : out std_logic_vector(7 downto 0);
        alarm_pin   : out std_logic                       -- JB1: sirene / buzzer
    );
end top_rfid_display;

architecture rtl of top_rfid_display is
    -- >>> UIDs AUTORIZADOS (troque aqui) <<<
    constant UID_CARTAO   : std_logic_vector(31 downto 0) := x"7B8B7193";
    constant UID_CHAVEIRO : std_logic_vector(31 downto 0) := x"1F20D948";

    signal uid        : std_logic_vector(31 downto 0);
    signal uid_valid, authorized, denied, init_done, card_seen, heartbeat : std_logic;
    signal dbg0, dbg1, dbg2 : std_logic_vector(15 downto 0);
    signal alarm_in, alarm_out : std_logic;
    signal btnU_rise, btnC_level, btnC_rise_unused, btnU_level_unused : std_logic;
    signal btnL_level, btnL_rise_unused, btnR_level, btnR_rise_unused : std_logic;
    signal learn : std_logic_vector(3 downto 0);
    signal ver_ok     : std_logic;
    signal page       : std_logic := '0';

    signal scan_count : integer range 0 to 99999 := 0;
    signal digit      : integer range 0 to 3 := 0;
    signal selected   : std_logic_vector(15 downto 0);
    signal nibble     : std_logic_vector(3 downto 0);

    function hex7(v : std_logic_vector(3 downto 0)) return std_logic_vector is
    begin
        case v is
            when x"0" => return "1000000";
            when x"1" => return "1111001";
            when x"2" => return "0100100";
            when x"3" => return "0110000";
            when x"4" => return "0011001";
            when x"5" => return "0010010";
            when x"6" => return "0000010";
            when x"7" => return "1111000";
            when x"8" => return "0000000";
            when x"9" => return "0010000";
            when x"A" => return "0001000";
            when x"B" => return "0000011";
            when x"C" => return "1000110";
            when x"D" => return "0100001";
            when x"E" => return "0000110";
            when others => return "0001110";
        end case;
    end function;
begin
    DB_U: entity rfid_lib.btn_debounce
        port map (clk => clk, btn_in => btnU, level => btnU_level_unused, rise => btnU_rise);

    DB_C: entity rfid_lib.btn_debounce
        port map (clk => clk, btn_in => btnD, level => btnC_level, rise => btnC_rise_unused);

    DB_L: entity rfid_lib.btn_debounce
        port map (clk => clk, btn_in => btnL, level => btnL_level, rise => btnL_rise_unused);

    DB_R: entity rfid_lib.btn_debounce
        port map (clk => clk, btn_in => btnR, level => btnR_level, rise => btnR_rise_unused);

    alarm_in <= btnC_level;
    learn    <= "00" & btnR_level & btnL_level;   -- slot 0 = cartao, slot 1 = chaveiro

    RFID: entity rfid_lib.rfid_alarm_disarm
        generic map (
            N_UIDS => 2, UID_0 => UID_CARTAO, UID_1 => UID_CHAVEIRO,
            LATCH_ALARM => true, REQUIRE_NEW_TAP => false)
        port map (
            clk => clk,
            rc522_cs_n => rc522_cs_n, rc522_sck => rc522_sck,
            rc522_mosi => rc522_mosi, rc522_miso => rc522_miso, rc522_rst_n => rc522_rst_n,
            alarm_in => alarm_in, alarm_out => alarm_out, learn => learn,
            uid => uid, uid_valid => uid_valid, authorized => authorized, denied => denied,
            init_done => init_done, card_seen => card_seen, heartbeat => heartbeat,
            dbg0 => dbg0, dbg1 => dbg1, dbg2 => dbg2);

    alarm_pin <= alarm_out;
    ver_ok <= '0' when (dbg0(15 downto 8) = x"00" or dbg0(15 downto 8) = x"FF") else '1';

    -- LD0 UID valido | LD1 RC522 init | LD2 versao ok | LD3 cartao respondeu
    -- LD4 ALARME ATIVO | LD5 UID autorizado | LD6 UID negado | LD7 heartbeat
    led <= heartbeat & denied & authorized & alarm_out & card_seen & ver_ok & init_done & uid_valid;
    dp  <= '1';

    process(clk)
    begin
        if rising_edge(clk) then
            if btnU_rise = '1' then
                page <= not page;
            end if;
            if scan_count = 99999 then
                scan_count <= 0;
                if digit = 3 then digit <= 0; else digit <= digit + 1; end if;
            else
                scan_count <= scan_count + 1;
            end if;
        end if;
    end process;

    process(sw, page, uid, dbg0, dbg1, dbg2)
    begin
        case sw is
            when "01" => selected <= dbg0;
            when "10" => selected <= dbg1;
            when "11" => selected <= dbg2;
            when others =>
                if page = '0' then selected <= uid(31 downto 16);
                else               selected <= uid(15 downto 0);
                end if;
        end case;
    end process;

    process(digit, selected)
    begin
        case digit is
            when 0 => nibble <= selected(3 downto 0);   an <= "1110";
            when 1 => nibble <= selected(7 downto 4);   an <= "1101";
            when 2 => nibble <= selected(11 downto 8);  an <= "1011";
            when others => nibble <= selected(15 downto 12); an <= "0111";
        end case;
    end process;

    seg <= hex7(nibble);
end rtl;
