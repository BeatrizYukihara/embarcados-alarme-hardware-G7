-- junta as saidas das 4 MEF_zonas em vetores (bit 0 = z1)
-- zona em modo teste nao dispara a central, mas continua aparecendo no app
library ieee;
use ieee.std_logic_1164.all;

entity juncao_zonas is
  port (
    alarme_1, alarme_2, alarme_3, alarme_4 : in std_logic;
    deg_1, deg_2, deg_3, deg_4             : in std_logic;
    teste_1, teste_2, teste_3, teste_4     : in std_logic;
    estado_1, estado_2, estado_3, estado_4 : in std_logic_vector(2 downto 0);
    al_z       : out std_logic_vector(3 downto 0);
    al_central : out std_logic_vector(3 downto 0);
    deg_z      : out std_logic_vector(3 downto 0);
    teste_z    : out std_logic_vector(3 downto 0);
    estado_z   : out std_logic_vector(11 downto 0));
end juncao_zonas;

architecture rtl of juncao_zonas is
  signal al, te : std_logic_vector(3 downto 0);
begin
  al <= alarme_4 & alarme_3 & alarme_2 & alarme_1;
  te <= teste_4 & teste_3 & teste_2 & teste_1;
  al_z       <= al;
  al_central <= al and not te;
  deg_z      <= deg_4 & deg_3 & deg_2 & deg_1;
  teste_z    <= te;
  estado_z   <= estado_4 & estado_3 & estado_2 & estado_1;
end rtl;
