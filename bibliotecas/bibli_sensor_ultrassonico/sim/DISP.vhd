
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity DISP is
    Port ( q0 : in STD_LOGIC_VECTOR (3 downto 0);
           q1 : in STD_LOGIC_VECTOR (3 downto 0);
           q2 : in STD_LOGIC_VECTOR (3 downto 0);
           q3 : in STD_LOGIC_VECTOR (3 downto 0);
           an : out STD_LOGIC_VECTOR (3 downto 0);
           seg : out STD_LOGIC_VECTOR (6 downto 0);
           clk : in STD_LOGIC);
           
     signal e: STD_LOGIC_VECTOR (1 downto 0);
     
     
end DISP;

architecture Behavioral of DISP is

begin

MUX_inst: entity work.MUX
    Port map (
        q0 => q0,
        q1 => q1,
        q2 => q2,
        q3 => q3,
        seg => seg,
        e => e
        );
        
Cont_inst: entity work.Cont
    Port map(
        clk => clk,
        e => e
        );
       
Decod_inst: entity work.Decod
    Port map (
        e => e,
        an => an
        ); 

end Behavioral;
