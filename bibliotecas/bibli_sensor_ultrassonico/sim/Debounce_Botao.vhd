----------------------------------------------------------------------------------
-- Debounce_Botao - sincroniza e filtra o botao; gera 1 pulso de clock ao APERTAR.
-- CICLOS = tempo que o botao precisa ficar estavel (2.000.000 = 20 ms a 100 MHz)
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Debounce_Botao is
    generic ( CICLOS : natural := 2000000 );
    Port ( clk   : in  STD_LOGIC;
           btn   : in  STD_LOGIC;
           pulso : out STD_LOGIC );
end Debounce_Botao;

architecture Behavioral of Debounce_Botao is
    signal s1, s2  : std_logic := '0';
    signal estavel : std_logic := '0';
    signal cnt     : natural range 0 to CICLOS := 0;
    signal pulso_r : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then
            s1 <= btn;
            s2 <= s1;
            pulso_r <= '0';

            if s2 = estavel then
                cnt <= 0;
            elsif cnt >= CICLOS - 1 then
                estavel <= s2;
                cnt <= 0;
                if s2 = '1' then
                    pulso_r <= '1';
                end if;
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;

    pulso <= pulso_r;

end Behavioral;
