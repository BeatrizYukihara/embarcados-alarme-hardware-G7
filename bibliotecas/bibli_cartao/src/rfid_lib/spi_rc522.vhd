-- Mestre SPI modo 0 para MFRC522: 1 acesso = 16 bits (endereco + dado), ~500 kHz
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity spi_rc522 is
    Port (
        clk      : in  std_logic;
        start    : in  std_logic;
        read_reg : in  std_logic;                      -- '1' = leitura
        reg_addr : in  std_logic_vector(5 downto 0);
        data_in  : in  std_logic_vector(7 downto 0);
        data_out : out std_logic_vector(7 downto 0);
        done     : out std_logic;                      -- pulso de 1 clk, SPI ja em IDLE
        sck      : out std_logic;
        mosi     : out std_logic;
        miso     : in  std_logic;
        cs_n     : out std_logic
    );
end spi_rc522;

architecture rtl of spi_rc522 is
    constant HALF : integer := 100;   -- 100 MHz / (2*100) = 500 kHz
    type state_t is (IDLE, SETUP, LOW, HIGH, HOLD, GAP);
    signal state    : state_t := IDLE;
    signal cnt      : integer range 0 to HALF := 0;
    signal bit_idx  : integer range 0 to 15 := 0;
    signal tx_shift : std_logic_vector(15 downto 0) := (others => '0');
    signal rx_shift : std_logic_vector(15 downto 0) := (others => '0');
    signal sck_i    : std_logic := '0';
    signal mosi_i   : std_logic := '0';
    signal cs_i     : std_logic := '1';
    signal done_i   : std_logic := '0';
    signal dout_i   : std_logic_vector(7 downto 0) := (others => '0');
begin
    sck      <= sck_i;
    mosi     <= mosi_i;
    cs_n     <= cs_i;
    done     <= done_i;
    data_out <= dout_i;

    process(clk)
        variable addr_byte : std_logic_vector(7 downto 0);
    begin
        if rising_edge(clk) then
            done_i <= '0';
            case state is
                when IDLE =>
                    sck_i <= '0';
                    cs_i  <= '1';
                    cnt   <= 0;
                    if start = '1' then
                        addr_byte := read_reg & reg_addr & '0';
                        tx_shift <= addr_byte & data_in;
                        mosi_i   <= addr_byte(7);
                        rx_shift <= (others => '0');
                        bit_idx  <= 0;
                        cs_i     <= '0';
                        state    <= SETUP;
                    end if;

                when SETUP =>                      -- CS baixo, SCK baixo
                    if cnt = HALF - 1 then
                        cnt   <= 0;
                        sck_i <= '1';
                        state <= HIGH;
                    else
                        cnt <= cnt + 1;
                    end if;

                when HIGH =>                       -- SCK alto; amostra MISO no fim
                    if cnt = HALF - 1 then
                        cnt      <= 0;
                        sck_i    <= '0';
                        rx_shift <= rx_shift(14 downto 0) & miso;
                        if bit_idx = 15 then
                            state <= HOLD;
                        else
                            bit_idx  <= bit_idx + 1;
                            tx_shift <= tx_shift(14 downto 0) & '0';
                            mosi_i   <= tx_shift(14);
                            state    <= LOW;
                        end if;
                    else
                        cnt <= cnt + 1;
                    end if;

                when LOW =>                        -- SCK baixo
                    if cnt = HALF - 1 then
                        cnt   <= 0;
                        sck_i <= '1';
                        state <= HIGH;
                    else
                        cnt <= cnt + 1;
                    end if;

                when HOLD =>
                    if cnt = HALF - 1 then
                        cnt    <= 0;
                        cs_i   <= '1';
                        dout_i <= rx_shift(7 downto 0);
                        state  <= GAP;
                    else
                        cnt <= cnt + 1;
                    end if;

                when GAP =>                        -- CS alto entre acessos
                    if cnt = HALF - 1 then
                        cnt    <= 0;
                        done_i <= '1';
                        state  <= IDLE;
                    else
                        cnt <= cnt + 1;
                    end if;
            end case;
        end if;
    end process;
end rtl;
