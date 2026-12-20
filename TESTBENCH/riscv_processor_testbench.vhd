-- ============================================================================
-- Testbench: riscv_processor_testbench.vhd
-- Description: Complete Single-Cycle RISC-V Processor Testbench
-- Executes the predefined instruction sequence in instruction_memory.vhd,
-- verifies PC, instruction execution, LW, ADD, SW, BEQ (not taken & taken),
-- and x0 hardwired-to-zero behavior. Terminates automatically (finite runtime).
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity riscv_processor_testbench is
end riscv_processor_testbench;

architecture Behavioral of riscv_processor_testbench is
    constant CLK_PERIOD : time := 10 ns;

    signal clk              : STD_LOGIC := '0';
    signal rst              : STD_LOGIC := '1';
    signal sim_done         : boolean   := false;

    -- Observation signals from processor
    signal pc_dbg           : STD_LOGIC_VECTOR(31 downto 0);
    signal instr_dbg        : STD_LOGIC_VECTOR(31 downto 0);
    signal rs1_data_dbg     : STD_LOGIC_VECTOR(31 downto 0);
    signal rs2_data_dbg     : STD_LOGIC_VECTOR(31 downto 0);
    signal imm_dbg          : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_result_dbg   : STD_LOGIC_VECTOR(31 downto 0);
    signal mem_data_dbg     : STD_LOGIC_VECTOR(31 downto 0);
    signal wb_data_dbg      : STD_LOGIC_VECTOR(31 downto 0);
    signal reg_write_dbg    : STD_LOGIC;
    signal mem_read_dbg     : STD_LOGIC;
    signal mem_write_dbg    : STD_LOGIC;
    signal branch_dbg       : STD_LOGIC;
    signal branch_taken_dbg : STD_LOGIC;
begin
    DUT : entity work.riscv_processor
        port map (
            clk              => clk,
            rst              => rst,
            pc_dbg           => pc_dbg,
            instr_dbg        => instr_dbg,
            rs1_data_dbg     => rs1_data_dbg,
            rs2_data_dbg     => rs2_data_dbg,
            imm_dbg          => imm_dbg,
            alu_result_dbg   => alu_result_dbg,
            mem_data_dbg     => mem_data_dbg,
            wb_data_dbg      => wb_data_dbg,
            reg_write_dbg    => reg_write_dbg,
            mem_read_dbg     => mem_read_dbg,
            mem_write_dbg    => mem_write_dbg,
            branch_dbg       => branch_dbg,
            branch_taken_dbg => branch_taken_dbg
        );

    -- Finite clock generator (stops cleanly when sim_done = true)
    clk_proc : process
    begin
        while not sim_done loop
            clk <= '0';
            wait for CLK_PERIOD / 2;
            clk <= '1';
            wait for CLK_PERIOD / 2;
        end loop;
        wait;
    end process;

    -- Main verification stimulus (checks each cycle right before rising edge)
    stim_proc : process
        variable pass_count : integer := 0;
        variable fail_count : integer := 0;

        procedure expect_eq(
            label_str : in string;
            actual    : in STD_LOGIC_VECTOR(31 downto 0);
            expected  : in STD_LOGIC_VECTOR(31 downto 0)
        ) is
        begin
            if actual = expected then
                report "PASS: " & label_str & " = 0x" & to_hstring(actual) severity note;
                pass_count := pass_count + 1;
            else
                report "FAIL: " & label_str &
                       " | got 0x" & to_hstring(actual) &
                       " expected 0x" & to_hstring(expected)
                       severity error;
                fail_count := fail_count + 1;
            end if;
        end procedure;

        procedure expect_bit(
            label_str : in string;
            actual    : in STD_LOGIC;
            expected  : in STD_LOGIC
        ) is
        begin
            if actual = expected then
                report "PASS: " & label_str & " = " & std_logic'image(actual) severity note;
                pass_count := pass_count + 1;
            else
                report "FAIL: " & label_str &
                       " | got " & std_logic'image(actual) &
                       " expected " & std_logic'image(expected)
                       severity error;
                fail_count := fail_count + 1;
            end if;
        end procedure;

    begin
        report "========== RISC-V PROCESSOR TESTBENCH START ==========" severity note;

        -- Hold reset for 2 clock cycles
        rst <= '1';
        wait until falling_edge(clk);
        wait until falling_edge(clk);
        rst <= '0';

        -- Cycle 0 (PC=0x00): LW x1, 0(x0) -> Mem[0] = 10 (0x0A)
        wait for 1 ns;
        expect_eq("Cycle 0 PC", pc_dbg, x"00000000");
        expect_eq("Cycle 0 LW x1 wb_data", wb_data_dbg, x"0000000A");
        expect_bit("Cycle 0 reg_write", reg_write_dbg, '1');
        expect_bit("Cycle 0 mem_read", mem_read_dbg, '1');

        -- Cycle 1 (PC=0x04): LW x2, 4(x0) -> Mem[4] = 20 (0x14)
        wait until falling_edge(clk);
        expect_eq("Cycle 1 PC", pc_dbg, x"00000004");
        expect_eq("Cycle 1 LW x2 wb_data", wb_data_dbg, x"00000014");

        -- Cycle 2 (PC=0x08): ADD x3, x1, x2 -> 10 + 20 = 30 (0x1E)
        wait until falling_edge(clk);
        expect_eq("Cycle 2 PC", pc_dbg, x"00000008");
        expect_eq("Cycle 2 ADD x3 alu_result", alu_result_dbg, x"0000001E");
        expect_eq("Cycle 2 ADD x3 wb_data", wb_data_dbg, x"0000001E");

        -- Cycle 3 (PC=0x0C): SW x3, 12(x0) -> Mem[12] = 30 (0x1E)
        wait until falling_edge(clk);
        expect_eq("Cycle 3 PC", pc_dbg, x"0000000C");
        expect_eq("Cycle 3 SW addr", alu_result_dbg, x"0000000C");
        expect_eq("Cycle 3 SW data (rs2=x3)", rs2_data_dbg, x"0000001E");
        expect_bit("Cycle 3 mem_write", mem_write_dbg, '1');

        -- Cycle 4 (PC=0x10): LW x4, 8(x0) -> Mem[8] = 30 (0x1E)
        wait until falling_edge(clk);
        expect_eq("Cycle 4 PC", pc_dbg, x"00000010");
        expect_eq("Cycle 4 LW x4 wb_data", wb_data_dbg, x"0000001E");

        -- Cycle 5 (PC=0x14): BEQ x1, x2, +8 (10 != 20 -> NOT taken)
        wait until falling_edge(clk);
        expect_eq("Cycle 5 PC", pc_dbg, x"00000014");
        expect_bit("Cycle 5 BEQ branch ctrl", branch_dbg, '1');
        expect_bit("Cycle 5 BEQ not taken", branch_taken_dbg, '0');

        -- Cycle 6 (PC=0x18): ADD x5, x1, x1 -> 10 + 10 = 20 (0x14)
        wait until falling_edge(clk);
        expect_eq("Cycle 6 PC (fall-through)", pc_dbg, x"00000018");
        expect_eq("Cycle 6 ADD x5 result", alu_result_dbg, x"00000014");

        -- Cycle 7 (PC=0x1C): BEQ x3, x4, +8 (30 == 30 -> TAKEN, skip 0x20)
        wait until falling_edge(clk);
        expect_eq("Cycle 7 PC", pc_dbg, x"0000001C");
        expect_bit("Cycle 7 BEQ branch ctrl", branch_dbg, '1');
        expect_bit("Cycle 7 BEQ taken", branch_taken_dbg, '1');
        expect_eq("Cycle 7 BEQ imm offset", imm_dbg, x"00000008");

        -- Cycle 8 (PC=0x24): ADD x7, x3, x1 -> 30 + 10 = 40 (0x28)
        -- Confirms 0x20 (ADD x6, x3, x4) was skipped!
        wait until falling_edge(clk);
        expect_eq("Cycle 8 PC (branch target)", pc_dbg, x"00000024");
        expect_eq("Cycle 8 ADD x7 result", alu_result_dbg, x"00000028");

        -- Cycle 9 (PC=0x28): SW x7, 16(x0) -> Mem[16] = 40 (0x28)
        wait until falling_edge(clk);
        expect_eq("Cycle 9 PC", pc_dbg, x"00000028");
        expect_eq("Cycle 9 SW addr", alu_result_dbg, x"00000010");
        expect_eq("Cycle 9 SW data (rs2=x7)", rs2_data_dbg, x"00000028");
        expect_bit("Cycle 9 mem_write", mem_write_dbg, '1');

        -- Cycle 10 (PC=0x2C): ADD x0, x1, x2 (attempt to overwrite x0)
        wait until falling_edge(clk);
        expect_eq("Cycle 10 PC", pc_dbg, x"0000002C");
        expect_eq("Cycle 10 ADD x0 ALU result", alu_result_dbg, x"0000001E");

        -- Cycle 11 (PC=0x30): BEQ x0, x0, 0 (halt loop & verify x0 is still 0)
        wait until falling_edge(clk);
        expect_eq("Cycle 11 PC (halt)", pc_dbg, x"00000030");
        expect_eq("Cycle 11 x0 rs1 still zero", rs1_data_dbg, x"00000000");
        expect_eq("Cycle 11 x0 rs2 still zero", rs2_data_dbg, x"00000000");
        expect_bit("Cycle 11 halt branch taken", branch_taken_dbg, '1');

        -- One extra cycle to confirm PC stays at halt 0x30
        wait until falling_edge(clk);
        expect_eq("Cycle 12 PC still at halt", pc_dbg, x"00000030");

        report "========== PROCESSOR SUMMARY: " &
               integer'image(pass_count) & " PASSED, " &
               integer'image(fail_count) & " FAILED =========="
               severity note;

        assert fail_count = 0
            report "PROCESSOR TESTBENCH FAILED!" severity failure;

        sim_done <= true;
        wait;
    end process;
end Behavioral;
