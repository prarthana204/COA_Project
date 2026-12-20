-- ============================================================================
-- Module: alu.vhd
-- Description: 32-bit Arithmetic Logic Unit (ALU) for Single-Cycle RISC-V
-- Supported ALU Control Codes:
--   "000" : ADD (a + b)
--   "001" : SUB (a - b)
--   "010" : AND (a and b)
--   "011" : OR  (a or b)
--   "100" : EQ  (1 if a = b else 0)
-- Output 'zero' is '1' when result is 0x00000000 (used by BEQ with SUB).
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    Port (
        a        : in  STD_LOGIC_VECTOR(31 downto 0);
        b        : in  STD_LOGIC_VECTOR(31 downto 0);
        alu_ctrl : in  STD_LOGIC_VECTOR(2 downto 0);
        result   : out STD_LOGIC_VECTOR(31 downto 0);
        zero     : out STD_LOGIC
    );
end alu;

architecture Behavioral of alu is
begin
    process(a, b, alu_ctrl)
        variable res : STD_LOGIC_VECTOR(31 downto 0);
    begin
        case alu_ctrl is
            when "000" => -- ADD
                res := std_logic_vector(signed(a) + signed(b));

            when "001" => -- SUB (also used for BEQ equality check via zero flag)
                res := std_logic_vector(signed(a) - signed(b));

            when "010" => -- AND
                res := a and b;

            when "011" => -- OR
                res := a or b;

            when "100" => -- Equality comparison (returns 1 if equal, else 0)
                if a = b then
                    res := x"00000001";
                else
                    res := x"00000000";
                end if;

            when others =>
                res := (others => '0');
        end case;

        result <= res;
        if res = x"00000000" then
            zero <= '1';
        else
            zero <= '0';
        end if;
    end process;
end Behavioral;
