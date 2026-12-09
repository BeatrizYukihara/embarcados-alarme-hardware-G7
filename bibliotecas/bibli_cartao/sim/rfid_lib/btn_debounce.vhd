-- Sincroniza e filtra um botao. level = estado estavel; rise = pulso de 1 clk ao apertar.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity btn_debounce is
    generic ( STABLE_CYCLES : integer := 1_000_000 );   -- 10 ms @ 100 MHz
    port (
        clk    : in  std_logic;
        btn_in : in  std_logic;
        level  : out std_logic;
        rise   : out std_logic
    );
end btn_debounce;

architecture rtl of btn_debounce is
    signal meta, sync, stable, prev : std_logic := '0';
    signal cnt : integer range 0 to STABLE_CYCLES := 0;
begin
    process(clk)
    begin
        if rising_edge(clk) then
            meta <= btn_in;
            sync <= meta;
            prev <= stable;
            if sync = stable then
                cnt <= 0;
            elsif cnt = STABLE_CYCLES - 1 then
                cnt    <= 0;
                stable <= sync;
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;

    level <= stable;
    rise  <= stable and not prev;
end rtl;
