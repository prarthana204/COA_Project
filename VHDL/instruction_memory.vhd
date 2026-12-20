-- ============================================================================
-- Module: instruction_memory.vhd
-- Description: 32-bit word-addressed Instruction Memory (ROM) for RV32I subset
-- Preloaded with a verification program exercising LW, ADD, SW, and BEQ.
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity instruction_memory is
    Port (
        addr        : in  STD_LOGIC_VECTOR(31 downto 0);
        instruction : out STD_LOGIC_VECTOR(31 downto 0)
    );
end instruction_memory;

architecture Behavioral of instruction_memory is
    type mem_array is array (0 to 31) of STD_LOGIC_VECTOR(31 downto 0);

    -- Predefined program demonstrating LW, ADD, SW, BEQ (not taken & taken),
    -- and x0 hardwired-to-zero protection:
    --   0x00: LW  x1, 0(x0)     -> x1 = Mem[0]  = 10 (0x0A)
    --   0x04: LW  x2, 4(x0)     -> x2 = Mem[4]  = 20 (0x14)
    --   0x08: ADD x3, x1, x2    -> x3 = 10 + 20 = 30 (0x1E)
    --   0x0C: SW  x3, 12(x0)    -> Mem[12] = 30 (0x1E)
    --   0x10: LW  x4, 8(x0)     -> x4 = Mem[8]  = 30 (0x1E)
    --   0x14: BEQ x1, x2, +8    -> 10 != 20 (not taken -> PC = 0x18)
    --   0x18: ADD x5, x1, x1    -> x5 = 10 + 10 = 20 (0x14)
    --   0x1C: BEQ x3, x4, +8    -> 30 == 30 (taken     -> PC = 0x24)
    --   0x20: ADD x6, x3, x4    -> SKIPPED (x6 must remain 0)
    --   0x24: ADD x7, x3, x1    -> x7 = 30 + 10 = 40 (0x28)
    --   0x28: SW  x7, 16(x0)    -> Mem[16] = 40 (0x28)
    --   0x2C: ADD x0, x1, x2    -> Attempted write to x0 (x0 must remain 0)
    --   0x30: BEQ x0, x0, 0     -> Halt loop at 0x30
    constant IMEM : mem_array := (
        0  => x"00002083", -- 0x00: LW  x1, 0(x0)
        1  => x"00402103", -- 0x04: LW  x2, 4(x0)
        2  => x"002081B3", -- 0x08: ADD x3, x1, x2
        3  => x"00302623", -- 0x0C: SW  x3, 12(x0)
        4  => x"00802203", -- 0x10: LW  x4, 8(x0)
        5  => x"00208463", -- 0x14: BEQ x1, x2, +8
        6  => x"001082B3", -- 0x18: ADD x5, x1, x1
        7  => x"00418463", -- 0x1C: BEQ x3, x4, +8
        8  => x"00418333", -- 0x20: ADD x6, x3, x4 (skipped)
        9  => x"001183B3", -- 0x24: ADD x7, x3, x1
        10 => x"00702823", -- 0x28: SW  x7, 16(x0)
        11 => x"00208033", -- 0x2C: ADD x0, x1, x2
        12 => x"00000063", -- 0x30: BEQ x0, x0, 0 (halt)
        others => x"00000063"
    );
begin
    -- Word-aligned access using addr(6 downto 2)
    process(addr)
        variable word_index : integer;
    begin
        word_index := to_integer(unsigned(addr(6 downto 2)));
        if word_index >= 0 and word_index <= 31 then
            instruction <= IMEM(word_index);
        else
            instruction <= x"00000063";
        end if;
    end process;
end Behavioral;
