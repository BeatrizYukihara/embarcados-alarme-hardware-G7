library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity MUX is
    Port ( e : in STD_LOGIC_VECTOR (1 downto 0);
           q0, q1, q2, q3 : in STD_LOGIC_VECTOR (3 downto 0);
           seg : out STD_LOGIC_VECTOR (6 downto 0));
           
    signal num: std_logic_vector (3 downto 0);    
end MUX;

architecture Behavioral of MUX is

begin
with e select
    
    num <= q0 when "00",
           q1 when "01",
           q2 when "10",
           q3 when "11",
           q0 when others;
           
with num select
        seg <= "1000000" when "0000",
               "1111001" when "0001",
               "0100100" when "0010",
               "0110000" when "0011",
               "0011001" when "0100",
               "0010010" when "0101",
               "0000010" when "0110",
               "1111000" when "0111",
               "0000000" when "1000",
               "0010000" when "1001",
--               "0001000" when "1010",
--               "0000011" when "1011",
--               "1000110" when "1100",
--               "0100001" when "1101",
--               "0000110" when "1110",
--               "0001110" when "1111",
               "1000000" when others;
end Behavioral;
