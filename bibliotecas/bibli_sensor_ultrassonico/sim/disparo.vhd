library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity disparo is
    generic ( PERIODO : integer := 10000000 ); -- ciclos entre disparos (10M = 0,1 s a 100 MHz)
    Port ( clk : in STD_LOGIC;
           trigger : out STD_LOGIC:='0';
           clkout : out STD_LOGIC);

signal cont: integer :=0;
signal clk2: std_logic :='0'; -- inverte o relogio a cada 10000000 de pulsos (1s)

end disparo;

architecture Behavioral of disparo is

begin

process(clk)
begin
if rising_edge(clk)then
    cont <= cont+1;
    if cont = PERIODO then -- 10 milhoes ou 0,1s ou 10hz
        cont <=0;
        clk2 <=not(clk2);
    end if;

    if cont>0 and cont <500 then
    trigger <='0';
    end if;

    if cont>500 and cont <1500 then
    trigger <='1';
    end if;

    if cont>1500 and  cont <3000 then
    trigger <='0';
    end if;
end if;
end process;
clkout <= clk2;
end Behavioral;
