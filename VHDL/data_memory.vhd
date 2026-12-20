-- ============================================================================
-- Module: data_memory.vhd
-- Description: 32-bit word-addressed Data Memory (RAM) for RISC-V Processor
-- Combinational read (when mem_read = '1') and synchronous write (on rising
-- clock edge when mem_write = '1'). Preloaded with test words at 0x00..0x08.
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity data_memory is
    Port (
        clk        : in  STD_LOGIC;
        rst        : in  STD_LOGIC;
        mem_read   : in  STD_LOGIC;
        mem_write  : in  STD_LOGIC;
        addr       : in  STD_LOGIC_VECTOR(31 downto 0);
        write_data : in  STD_LOGIC_VECTOR(31 downto 0);
        read_data  : out STD_LOGIC_VECTOR(31 downto 0)
    );
end data_memory;

architecture Behavioral of data_memory is
    type ram_array is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);

    constant INIT_MEM : ram_array := (
        0 => x"0000000A", -- Addr 0x00 = 10
        1 => x"00000014", -- Addr 0x04 = 20
        2 => x"0000001E", -- Addr 0x08 = 30
        others => (others => '0')
    );

    signal memory : ram_array := INIT_MEM;
begin
    -- Synchronous write on rising clock edge
    process(clk)
        variable word_idx : integer;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                memory <= INIT_MEM;
            elsif mem_write = '1' then
                word_idx := to_integer(unsigned(addr(6 downto 2)));
                if word_idx >= 0 and word_idx <= 31 then
                    memory(word_idx) <= write_data;
                end if;
            end if;
        end if;
    end process;

    -- Combinational read when mem_read is asserted
    process(addr, mem_read, memory)
        variable word_idx : integer;
    begin
        if mem_read = '1' then
            word_idx := to_integer(unsigned(addr(6 downto 2)));
            if word_idx >= 0 and word_idx <= 31 then
                read_data <= memory(word_idx);
            else
                read_data <= (others => '0');
            end if;
        else
            read_data <= (others => '0');
        end if;
    end process;
end Behavioral;
