-- =============================================================================
-- uart_tx.vhd : transmissor UART (8 bits de dados, sem paridade, 1 stop bit = 8N1)
-- =============================================================================
-- Como usar: coloque o byte em `dado` e dê um pulso de 1 ciclo de clock em `inicia`.
-- Enquanto transmite, `ocupada` fica em 1. Só mande o próximo byte quando ela voltar a 0.
--
-- Forma de onda na linha `tx` (LSB primeiro):
--   repouso(1) | START(0) | d0 d1 d2 d3 d4 d5 d6 d7 | STOP(1) | repouso(1)
-- Cada bit dura CICLOS_POR_BIT ciclos de clock (ex.: 100 MHz / 115200 = 868).
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity uart_tx is
  generic (
    CICLOS_POR_BIT : positive := 868);          -- duração de 1 bit, em ciclos de clock
  port (
    clk     : in  std_logic;
    inicia  : in  std_logic;                    -- pulso de 1 ciclo: começa a enviar `dado`
    dado    : in  std_logic_vector(7 downto 0); -- byte a transmitir
    tx      : out std_logic;                    -- linha serial de saída
    ocupada : out std_logic);                   -- 1 = transmitindo
end uart_tx;

architecture rtl of uart_tx is
  signal ocupada_reg : std_logic := '0';        -- 1 enquanto o byte está saindo
  signal linha_tx    : std_logic := '1';        -- valor atual da linha (repouso = 1)
  signal contador_ciclos : integer range 0 to CICLOS_POR_BIT - 1 := 0;  -- tempo dentro do bit atual
  signal indice_bit  : integer range 0 to 9 := 0;  -- 0 = start, 1..8 = dados, 9 = stop
  -- Quadro de 10 bits: [9]=stop, [8:1]=dados, [0]=start. Vai deslocando para a direita.
  signal registrador_deslocamento : std_logic_vector(9 downto 0) := (others => '1');
begin
  tx      <= linha_tx;
  ocupada <= ocupada_reg;

  process(clk)
  begin
    if rising_edge(clk) then
      if ocupada_reg = '0' then
        -- Ocioso: linha em repouso, esperando um pedido de envio.
        linha_tx <= '1';
        if inicia = '1' then
          registrador_deslocamento <= '1' & dado & '0';   -- stop, dados, start
          ocupada_reg     <= '1';
          contador_ciclos <= 0;
          indice_bit      <= 0;
          linha_tx        <= '0';                         -- já começa o bit de START
        end if;
      else
        -- Transmitindo: a cada CICLOS_POR_BIT ciclos passa para o próximo bit.
        if contador_ciclos = CICLOS_POR_BIT - 1 then
          contador_ciclos <= 0;
          if indice_bit = 9 then                          -- terminou o bit de STOP
            ocupada_reg <= '0';
            linha_tx    <= '1';
          else
            registrador_deslocamento <= '1' & registrador_deslocamento(9 downto 1);
            linha_tx   <= registrador_deslocamento(1);    -- próximo bit a sair
            indice_bit <= indice_bit + 1;
          end if;
        else
          contador_ciclos <= contador_ciclos + 1;
        end if;
      end if;
    end if;
  end process;
end rtl;
