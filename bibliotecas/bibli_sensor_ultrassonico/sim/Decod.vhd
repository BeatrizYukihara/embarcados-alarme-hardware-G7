


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Decod is
    Port ( e : in STD_LOGIC_VECTOR (1 downto 0);
           an : out STD_LOGIC_VECTOR (3 downto 0));
end Decod;

architecture Behavioral of Decod is

begin

with e select
    an <= "1110" when "00",
          "1101" when "01",
          "1011" when "10",
          "0111" when "11",
          "1111" when others;

end Behavioral;
