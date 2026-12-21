-- ============================================================================
-- Module: register_file.vhd
-- Description: 32 x 32-bit Register File for RISC-V Processor
-- Two combinational read ports, one synchronous write port.
-- Register x0 is hardwired to zero (reads return 0, writes are ignored).
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity register_file is
    Port (
        clk        : in  STD_LOGIC;
        rst        : in  STD_LOGIC;
        reg_write  : in  STD_LOGIC;
        rs1        : in  STD_LOGIC_VECTOR(4 downto 0);
        rs2        : in  STD_LOGIC_VECTOR(4 downto 0);
        rd         : in  STD_LOGIC_VECTOR(4 downto 0);
        write_data : in  STD_LOGIC_VECTOR(31 downto 0);
        read_data1 : out STD_LOGIC_VECTOR(31 downto 0);
        read_data2 : out STD_LOGIC_VECTOR(31 downto 0)
    );
end register_file;

architecture Behavioral of register_file is
    type reg_array is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);
    signal regs : reg_array := (others => (others => '0'));
begin
    -- Synchronous write on rising clock edge; x0 is never written
    process(clk)
        variable rd_idx : integer;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                regs <= (others => (others => '0'));
            elsif reg_write = '1' then
                rd_idx := to_integer(unsigned(rd));
                if rd_idx /= 0 then
                    regs(rd_idx) <= write_data;
                end if;
            end if;
        end if;
    end process;

    -- Combinational read ports; x0 always returns zero
    read_data1 <= (others => '0') when to_integer(unsigned(rs1)) = 0
                  else regs(to_integer(unsigned(rs1)));

    read_data2 <= (others => '0') when to_integer(unsigned(rs2)) = 0
                  else regs(to_integer(unsigned(rs2)));
end Behavioral;
