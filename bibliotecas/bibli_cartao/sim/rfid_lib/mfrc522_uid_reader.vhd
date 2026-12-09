-- Leitor de UID MFRC522 (ISO14443-A, anticollision nivel 1), sequencia identica a da
-- biblioteca Arduino MFRC522, com verificacao de IRQ, ErrorReg, FIFOLevel e BCC.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity mfrc522_uid_reader is
    Port (
        clk       : in  std_logic;
        rst_n     : out std_logic;
        spi_sck   : out std_logic;
        spi_mosi  : out std_logic;
        spi_miso  : in  std_logic;
        spi_cs_n  : out std_logic;
        uid       : out std_logic_vector(31 downto 0);
        uid_valid : out std_logic;
        init_done : out std_logic;
        card_seen : out std_logic;
        heartbeat : out std_logic;
        dbg0      : out std_logic_vector(15 downto 0);  -- VersionReg & TxControlReg
        dbg1      : out std_logic_vector(15 downto 0);  -- ultimo ComIrqReg & ultimo ErrorReg
        dbg2      : out std_logic_vector(15 downto 0)   -- ultimo FIFOLevelReg & contador de WUPA ok
    );
end mfrc522_uid_reader;

architecture rtl of mfrc522_uid_reader is

    type state_t is (
        S_RST_LOW, S_RST_HIGH, S_SOFT_WR, S_SOFT_WAIT,
        S_INIT_WR, S_INIT_NEXT,
        S_VER_RD, S_VER_STORE, S_TXC_RD, S_TXC_STORE,
        S_GAP,
        S_TX_WR, S_TX_NEXT,
        S_IRQ_RD, S_IRQ_EVAL,
        S_ERR_RD, S_ERR_EVAL,
        S_LVL_RD, S_LVL_EVAL,
        S_FIFO_RD, S_FIFO_STORE,
        S_RESULT, S_FAIL,
        S_SPI_GO, S_SPI_WAIT
    );

    type byte_array_t is array (natural range <>) of std_logic_vector(7 downto 0);
    type addr_array_t is array (natural range <>) of std_logic_vector(5 downto 0);

    -- Inicializacao: Command, TMode, TPrescaler, TReloadH, TReloadL, TxASK, Mode, RFCfg, Coll, TxControl
    constant INIT_ADDR : addr_array_t(0 to 9) := (
        "000001", "101010", "101011", "101100", "101101",
        "010101", "010001", "100110", "001110", "010100");
    constant INIT_DATA : byte_array_t(0 to 9) := (
        x"00", x"80", x"A9", x"03", x"E8",
        x"40", x"3D", x"70", x"00", x"83");

    -- WUPA (0x52, 7 bits): Command, ComIrq, FIFOLevel, FIFOData, BitFraming, Command, BitFraming
    constant TXW_ADDR : addr_array_t(0 to 6) := (
        "000001", "000100", "001010", "001001", "001101", "000001", "001101");
    constant TXW_DATA : byte_array_t(0 to 6) := (
        x"00", x"7F", x"80", x"52", x"07", x"0C", x"87");

    -- ANTICOLLISION CL1 (93 20): idem, com dois bytes na FIFO e 8 bits completos
    constant TXA_ADDR : addr_array_t(0 to 7) := (
        "000001", "000100", "001010", "001001", "001001", "001101", "000001", "001101");
    constant TXA_DATA : byte_array_t(0 to 7) := (
        x"00", x"7F", x"80", x"93", x"20", x"00", x"0C", x"80");

    signal state     : state_t := S_RST_LOW;
    signal after_spi : state_t := S_RST_LOW;

    signal spi_start : std_logic := '0';
    signal spi_read  : std_logic := '0';
    signal spi_addr  : std_logic_vector(5 downto 0) := (others => '0');
    signal spi_tx    : std_logic_vector(7 downto 0) := (others => '0');
    signal spi_rx    : std_logic_vector(7 downto 0);
    signal spi_done  : std_logic;

    signal rst_n_i   : std_logic := '0';
    signal wait_count: unsigned(23 downto 0) := (others => '0');

    signal mode      : std_logic := '0';   -- '0' = WUPA, '1' = anticollision
    signal init_idx  : integer range 0 to 9 := 0;
    signal tx_idx    : integer range 0 to 7 := 0;
    signal fifo_idx  : integer range 0 to 4 := 0;
    signal irq_tries : integer range 0 to 4095 := 0;
    signal missed    : integer range 0 to 15 := 0;
    signal rxbuf     : byte_array_t(0 to 4) := (others => (others => '0'));

    signal uid_i     : std_logic_vector(31 downto 0) := (others => '0');
    signal valid_i   : std_logic := '0';
    signal init_i    : std_logic := '0';
    signal seen_cnt  : unsigned(25 downto 0) := (others => '0');
    signal poll_cnt  : unsigned(7 downto 0) := (others => '0');

    signal d_ver, d_tx, d_irq, d_err, d_lvl : std_logic_vector(7 downto 0) := (others => '0');
    signal d_hits    : unsigned(7 downto 0) := (others => '0');

begin
    rst_n     <= rst_n_i;
    uid       <= uid_i;
    uid_valid <= valid_i;
    init_done <= init_i;
    card_seen <= '1' when seen_cnt /= 0 else '0';
    heartbeat <= poll_cnt(5);
    dbg0      <= d_ver & d_tx;
    dbg1      <= d_irq & d_err;
    dbg2      <= d_lvl & std_logic_vector(d_hits);

    SPI_IF: entity work.spi_rc522
        port map (
            clk => clk, start => spi_start, read_reg => spi_read,
            reg_addr => spi_addr, data_in => spi_tx, data_out => spi_rx,
            done => spi_done, sck => spi_sck, mosi => spi_mosi,
            miso => spi_miso, cs_n => spi_cs_n);

    process(clk)
    begin
        if rising_edge(clk) then
            spi_start <= '0';
            if seen_cnt /= 0 then
                seen_cnt <= seen_cnt - 1;
            end if;

            case state is

                ---------------- Reset de hardware e software ----------------
                when S_RST_LOW =>
                    rst_n_i <= '0';
                    if wait_count = to_unsigned(5_000_000, wait_count'length) then   -- 50 ms
                        wait_count <= (others => '0');
                        rst_n_i <= '1';
                        state <= S_RST_HIGH;
                    else
                        wait_count <= wait_count + 1;
                    end if;

                when S_RST_HIGH =>
                    if wait_count = to_unsigned(5_000_000, wait_count'length) then   -- 50 ms
                        wait_count <= (others => '0');
                        state <= S_SOFT_WR;
                    else
                        wait_count <= wait_count + 1;
                    end if;

                when S_SOFT_WR =>
                    spi_addr <= "000001"; spi_tx <= x"0F"; spi_read <= '0';
                    after_spi <= S_SOFT_WAIT;
                    state <= S_SPI_GO;

                when S_SOFT_WAIT =>
                    if wait_count = to_unsigned(5_000_000, wait_count'length) then   -- 50 ms
                        wait_count <= (others => '0');
                        init_idx <= 0;
                        state <= S_INIT_WR;
                    else
                        wait_count <= wait_count + 1;
                    end if;

                ---------------- Configuracao ----------------
                when S_INIT_WR =>
                    spi_addr <= INIT_ADDR(init_idx); spi_tx <= INIT_DATA(init_idx); spi_read <= '0';
                    after_spi <= S_INIT_NEXT;
                    state <= S_SPI_GO;

                when S_INIT_NEXT =>
                    if init_idx = 9 then
                        state <= S_VER_RD;
                    else
                        init_idx <= init_idx + 1;
                        state <= S_INIT_WR;
                    end if;

                when S_VER_RD =>
                    spi_addr <= "110111"; spi_tx <= x"00"; spi_read <= '1';   -- VersionReg 0x37
                    after_spi <= S_VER_STORE;
                    state <= S_SPI_GO;

                when S_VER_STORE =>
                    d_ver <= spi_rx;
                    state <= S_TXC_RD;

                when S_TXC_RD =>
                    spi_addr <= "010100"; spi_tx <= x"00"; spi_read <= '1';   -- TxControlReg 0x14
                    after_spi <= S_TXC_STORE;
                    state <= S_SPI_GO;

                when S_TXC_STORE =>
                    d_tx <= spi_rx;
                    init_i <= '1';
                    mode <= '0';
                    state <= S_GAP;

                ---------------- Polling ----------------
                when S_GAP =>
                    if wait_count = to_unsigned(200_000, wait_count'length) then     -- 2 ms
                        wait_count <= (others => '0');
                        poll_cnt <= poll_cnt + 1;
                        tx_idx <= 0;
                        state <= S_TX_WR;
                    else
                        wait_count <= wait_count + 1;
                    end if;

                when S_TX_WR =>
                    if mode = '0' then
                        spi_addr <= TXW_ADDR(tx_idx); spi_tx <= TXW_DATA(tx_idx);
                    else
                        spi_addr <= TXA_ADDR(tx_idx); spi_tx <= TXA_DATA(tx_idx);
                    end if;
                    spi_read <= '0';
                    after_spi <= S_TX_NEXT;
                    state <= S_SPI_GO;

                when S_TX_NEXT =>
                    if (mode = '0' and tx_idx = 6) or (mode = '1' and tx_idx = 7) then
                        irq_tries <= 0;
                        state <= S_IRQ_RD;
                    else
                        tx_idx <= tx_idx + 1;
                        state <= S_TX_WR;
                    end if;

                when S_IRQ_RD =>
                    spi_addr <= "000100"; spi_tx <= x"00"; spi_read <= '1';   -- ComIrqReg
                    after_spi <= S_IRQ_EVAL;
                    state <= S_SPI_GO;

                when S_IRQ_EVAL =>
                    d_irq <= spi_rx;
                    if spi_rx(5) = '1' then                    -- RxIRq: recebeu resposta
                        state <= S_ERR_RD;
                    elsif spi_rx(0) = '1' or spi_rx(1) = '1' then   -- Timer ou ErrIRq: sem cartao
                        state <= S_FAIL;
                    elsif irq_tries = 4095 then
                        state <= S_FAIL;
                    else
                        irq_tries <= irq_tries + 1;
                        state <= S_IRQ_RD;
                    end if;

                when S_ERR_RD =>
                    spi_addr <= "000110"; spi_tx <= x"00"; spi_read <= '1';   -- ErrorReg
                    after_spi <= S_ERR_EVAL;
                    state <= S_SPI_GO;

                when S_ERR_EVAL =>
                    d_err <= spi_rx;
                    if (spi_rx and x"1B") /= x"00" then        -- BufferOvfl, CollErr, ParityErr, ProtocolErr
                        state <= S_FAIL;
                    else
                        state <= S_LVL_RD;
                    end if;

                when S_LVL_RD =>
                    spi_addr <= "001010"; spi_tx <= x"00"; spi_read <= '1';   -- FIFOLevelReg
                    after_spi <= S_LVL_EVAL;
                    state <= S_SPI_GO;

                when S_LVL_EVAL =>
                    d_lvl <= spi_rx;
                    fifo_idx <= 0;
                    if (mode = '0' and spi_rx(6 downto 0) = "0000010") or
                       (mode = '1' and spi_rx(6 downto 0) = "0000101") then
                        state <= S_FIFO_RD;
                    else
                        state <= S_FAIL;
                    end if;

                when S_FIFO_RD =>
                    spi_addr <= "001001"; spi_tx <= x"00"; spi_read <= '1';   -- FIFODataReg
                    after_spi <= S_FIFO_STORE;
                    state <= S_SPI_GO;

                when S_FIFO_STORE =>
                    rxbuf(fifo_idx) <= spi_rx;
                    if (mode = '0' and fifo_idx = 1) or (mode = '1' and fifo_idx = 4) then
                        state <= S_RESULT;
                    else
                        fifo_idx <= fifo_idx + 1;
                        state <= S_FIFO_RD;
                    end if;

                when S_RESULT =>
                    if mode = '0' then
                        -- ATQA recebido (2 bytes): cartao presente, segue para anticollision
                        d_hits   <= d_hits + 1;
                        seen_cnt <= (others => '1');
                        missed   <= 0;
                        mode     <= '1';
                        tx_idx   <= 0;
                        state    <= S_TX_WR;
                    else
                        -- UID + BCC (5 bytes)
                        if (rxbuf(0) xor rxbuf(1) xor rxbuf(2) xor rxbuf(3)) = rxbuf(4) then
                            uid_i   <= rxbuf(0) & rxbuf(1) & rxbuf(2) & rxbuf(3);
                            valid_i <= '1';
                            missed  <= 0;
                            mode    <= '0';
                            state   <= S_GAP;
                        else
                            state <= S_FAIL;
                        end if;
                    end if;

                when S_FAIL =>
                    mode <= '0';
                    -- Cartao em READY ignora um WUPA e responde no seguinte, entao
                    -- so declara ausencia apos 8 falhas seguidas.
                    if missed >= 7 then
                        missed  <= 0;
                        valid_i <= '0';
                        uid_i   <= (others => '0');
                    else
                        missed <= missed + 1;
                    end if;
                    state <= S_GAP;

                ---------------- Acesso SPI ----------------
                when S_SPI_GO =>
                    spi_start <= '1';
                    state <= S_SPI_WAIT;

                when S_SPI_WAIT =>
                    if spi_done = '1' then
                        state <= after_spi;
                    end if;

            end case;
        end if;
    end process;
end rtl;
