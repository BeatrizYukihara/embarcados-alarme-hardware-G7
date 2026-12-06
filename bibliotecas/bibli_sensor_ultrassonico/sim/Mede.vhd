----------------------------------------------------------------------------------
-- Mede - mede a duracao do pulso ECHO do HC-SR04 contando ciclos de clock.
--
-- Versao sincrona (substitui a versao v8 que usava "clk and echo" como clock).
--   cont2  : duracao do ultimo pulso, em ciclos de clock (10 ns a 100 MHz)
--   valido : pulso de 1 ciclo, no mesmo instante em que cont2 recebe um valor novo
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Mede is
    Port ( clk    : in  STD_LOGIC;
           echo   : in  STD_LOGIC;
           cont2  : out STD_LOGIC_VECTOR (31 downto 0);
           valido : out STD_LOGIC );
end Mede;

architecture Behavioral of Mede is
    signal echo_s1, echo_s2, echo_s3 : std_logic := '0';
    signal cont     : unsigned(31 downto 0) := (others => '0');
    signal cont_reg : unsigned(31 downto 0) := (others => '0');
    signal valido_r : std_logic := '0';
begin

    process(clk)
    begin
        if rising_edge(clk) then
            -- sincroniza o echo (entrada assincrona) e guarda a amostra anterior
            echo_s1 <= echo;
            echo_s2 <= echo_s1;
            echo_s3 <= echo_s2;

            valido_r <= '0';

            if echo_s2 = '1' and echo_s3 = '0' then        -- borda de subida
                cont <= to_unsigned(1, 32);
            elsif echo_s2 = '1' then                        -- echo em nivel alto: conta
                if cont(31) = '0' then                      -- trava antes de estourar
                    cont <= cont + 1;
                end if;
            elsif echo_s3 = '1' then                        -- borda de descida: fim da medida
                cont_reg <= cont;
                valido_r <= '1';
            end if;
        end if;
    end process;

    cont2  <= std_logic_vector(cont_reg);
    valido <= valido_r;

end Behavioral;
