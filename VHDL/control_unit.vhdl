-- ============================================================================
-- Module: control_unit.vhd
-- Description: Control Unit for simplified 32-bit Single-Cycle RV32I subset
-- Decodes:
--   ADD (R-type): opcode=0110011, funct3=000, funct7=0000000
--   LW  (I-type): opcode=0000011, funct3=010
--   SW  (S-type): opcode=0100011, funct3=010
--   BEQ (B-type): opcode=1100011, funct3=000
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity control_unit is
    Port (
        opcode    : in  STD_LOGIC_VECTOR(6 downto 0);
        funct3    : in  STD_LOGIC_VECTOR(2 downto 0);
        funct7    : in  STD_LOGIC_VECTOR(6 downto 0);
        reg_write : out STD_LOGIC;
        alu_src   : out STD_LOGIC;
        mem_read  : out STD_LOGIC;
        mem_write : out STD_LOGIC;
        mem_to_reg: out STD_LOGIC;
        branch    : out STD_LOGIC;
        alu_ctrl  : out STD_LOGIC_VECTOR(2 downto 0)
    );
end control_unit;

architecture Behavioral of control_unit is
begin
    process(opcode, funct3, funct7)
    begin
        -- Safe defaults (NOP behavior)
        reg_write  <= '0';
        alu_src    <= '0';
        mem_read   <= '0';
        mem_write  <= '0';
        mem_to_reg <= '0';
        branch     <= '0';
        alu_ctrl   <= "000";

        case opcode is
            -- R-type: ADD (rd = rs1 + rs2)
            when "0110011" =>
                if funct3 = "000" and funct7 = "0000000" then
                    reg_write  <= '1';
                    alu_src    <= '0';   -- Second operand from rs2
                    mem_read   <= '0';
                    mem_write  <= '0';
                    mem_to_reg <= '0';   -- Write ALU result to rd
                    branch     <= '0';
                    alu_ctrl   <= "000"; -- ADD
                end if;

            -- I-type: LW (rd = Mem[rs1 + imm])
            when "0000011" =>
                if funct3 = "010" then
                    reg_write  <= '1';
                    alu_src    <= '1';   -- Second operand from immediate
                    mem_read   <= '1';
                    mem_write  <= '0';
                    mem_to_reg <= '1';   -- Write memory data to rd
                    branch     <= '0';
                    alu_ctrl   <= "000"; -- ADD for address calculation
                end if;

            -- S-type: SW (Mem[rs1 + imm] = rs2)
            when "0100011" =>
                if funct3 = "010" then
                    reg_write  <= '0';
                    alu_src    <= '1';   -- Second operand from immediate
                    mem_read   <= '0';
                    mem_write  <= '1';
                    mem_to_reg <= '0';
                    branch     <= '0';
                    alu_ctrl   <= "000"; -- ADD for address calculation
                end if;

            -- B-type: BEQ (if rs1 == rs2 then PC = PC + imm)
            when "1100011" =>
                if funct3 = "000" then
                    reg_write  <= '0';
                    alu_src    <= '0';   -- Compare rs1 and rs2
                    mem_read   <= '0';
                    mem_write  <= '0';
                    mem_to_reg <= '0';
                    branch     <= '1';
                    alu_ctrl   <= "001"; -- SUB (zero='1' when rs1 == rs2)
                end if;

            when others =>
                -- Unsupported opcode: keep safe defaults
                null;
        end case;
    end process;
end Behavioral;
