-- ============================================================================
-- Module: immediate_generator.vhd
-- Description: Sign-extended Immediate Generator for RV32I subset
-- Supports:
--   I-type (LW):  opcode = "0000011"
--   S-type (SW):  opcode = "0100011"
--   B-type (BEQ): opcode = "1100011"
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity immediate_generator is
    Port (
        instruction : in  STD_LOGIC_VECTOR(31 downto 0);
        imm_out     : out STD_LOGIC_VECTOR(31 downto 0)
    );
end immediate_generator;

architecture Behavioral of immediate_generator is
begin
    process(instruction)
        variable opcode : STD_LOGIC_VECTOR(6 downto 0);
        variable imm_i  : STD_LOGIC_VECTOR(11 downto 0);
        variable imm_s  : STD_LOGIC_VECTOR(11 downto 0);
        variable imm_b  : STD_LOGIC_VECTOR(12 downto 0);
    begin
        opcode := instruction(6 downto 0);

        case opcode is
            -- I-type (LW): imm[11:0] = inst[31:20]
            when "0000011" =>
                imm_i   := instruction(31 downto 20);
                imm_out <= std_logic_vector(resize(signed(imm_i), 32));

            -- S-type (SW): imm[11:0] = inst[31:25] & inst[11:7]
            when "0100011" =>
                imm_s   := instruction(31 downto 25) & instruction(11 downto 7);
                imm_out <= std_logic_vector(resize(signed(imm_s), 32));

            -- B-type (BEQ): imm[12:0] = inst[31] & inst[7] & inst[30:25] & inst[11:8] & '0'
            when "1100011" =>
                imm_b   := instruction(31) & instruction(7) &
                           instruction(30 downto 25) & instruction(11 downto 8) & '0';
                imm_out <= std_logic_vector(resize(signed(imm_b), 32));

            -- Default (including R-type ADD)
            when others =>
                imm_out <= (others => '0');
        end case;
    end process;
end Behavioral;
