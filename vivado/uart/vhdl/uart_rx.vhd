-- =============================================================================
-- uart_rx.vhd : receptor UART (8N1)
-- =============================================================================
-- Fica de olho na linha `rx`. Ao detectar um START (queda para 0), espera meio bit
-- para confirmar, depois lê cada bit no MEIO do seu intervalo (mais seguro contra ruído).
-- Quando recebe um byte completo com STOP válido, entrega em `dado` e dá um pulso
-- de 1 ciclo em `valido`.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;

entity uart_rx is
  generic (
    CICLOS_POR_BIT : positive := 868);          -- duração de 1 bit, em ciclos de clock
  port (
    clk    : in  std_logic;
    rx     : in  std_logic;                     -- linha serial de entrada (assíncrona)
    dado   : out std_logic_vector(7 downto 0);  -- último byte recebido
    valido : out std_logic);                    -- pulso de 1 ciclo: `dado` acabou de chegar
end uart_rx;

architecture rtl of uart_rx is
  type estado_t is (OCIOSO, CONFIRMA_START, LE_BITS, CONFIRMA_STOP);
  signal estado : estado_t := OCIOSO;

  -- A linha `rx` vem de fora e não tem relação com o clock: passa por 2 flip-flops
  -- (sincronizador) para evitar metaestabilidade.
  signal rx_meio, rx_sinc : std_logic := '1';

  signal contador_ciclos : integer range 0 to CICLOS_POR_BIT - 1 := 0;
  signal indice_bit      : integer range 0 to 7 := 0;          -- bit de dados em leitura (0..7)
  signal byte_em_montagem : std_logic_vector(7 downto 0) := (others => '0');
begin
  process(clk)
  begin
    if rising_edge(clk) then
      rx_meio <= rx;
      rx_sinc <= rx_meio;
      valido  <= '0';                                          -- por padrão, sem byte novo

      case estado is
        when OCIOSO =>
          if rx_sinc = '0' then                                -- possível START
            contador_ciclos <= 0;
            estado <= CONFIRMA_START;
          end if;

        when CONFIRMA_START =>                                 -- vai até o meio do bit de START
          if contador_ciclos = CICLOS_POR_BIT / 2 - 1 then
            contador_ciclos <= 0;
            if rx_sinc = '0' then                              -- ainda em 0: START verdadeiro
              indice_bit <= 0;
              estado <= LE_BITS;
            else                                               -- foi só um glitch
              estado <= OCIOSO;
            end if;
          else
            contador_ciclos <= contador_ciclos + 1;
          end if;

        when LE_BITS =>                                        -- amostra no meio de cada bit
          if contador_ciclos = CICLOS_POR_BIT - 1 then
            contador_ciclos <= 0;
            byte_em_montagem <= rx_sinc & byte_em_montagem(7 downto 1);   -- LSB chega primeiro
            if indice_bit = 7 then
              estado <= CONFIRMA_STOP;
            else
              indice_bit <= indice_bit + 1;
            end if;
          else
            contador_ciclos <= contador_ciclos + 1;
          end if;

        when CONFIRMA_STOP =>                                  -- bit de STOP deve ser 1
          if contador_ciclos = CICLOS_POR_BIT - 1 then
            contador_ciclos <= 0;
            estado <= OCIOSO;
            if rx_sinc = '1' then                              -- quadro de bits válido
              dado   <= byte_em_montagem;
              valido <= '1';
            end if;                                            -- STOP inválido: descarta o byte
          else
            contador_ciclos <= contador_ciclos + 1;
          end if;
      end case;
    end if;
  end process;
end rtl;
