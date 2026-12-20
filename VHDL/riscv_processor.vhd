-- ============================================================================
-- Module: riscv_processor.vhd
-- Description: Top-Level 32-bit Single-Cycle RISC-V Processor (RV32I subset)
-- Connects PC, Instruction Memory, Register File, Control Unit, Immediate
-- Generator, ALU, Data Memory, and required multiplexers.
-- Observation ports are exposed for clean testbench verification & waveforms.
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity riscv_processor is
    Port (
        clk            : in  STD_LOGIC;
        rst            : in  STD_LOGIC;
        -- Observation outputs for testbench & GTKWave inspection
        pc_dbg         : out STD_LOGIC_VECTOR(31 downto 0);
        instr_dbg      : out STD_LOGIC_VECTOR(31 downto 0);
        rs1_data_dbg   : out STD_LOGIC_VECTOR(31 downto 0);
        rs2_data_dbg   : out STD_LOGIC_VECTOR(31 downto 0);
        imm_dbg        : out STD_LOGIC_VECTOR(31 downto 0);
        alu_result_dbg : out STD_LOGIC_VECTOR(31 downto 0);
        mem_data_dbg   : out STD_LOGIC_VECTOR(31 downto 0);
        wb_data_dbg    : out STD_LOGIC_VECTOR(31 downto 0);
        reg_write_dbg  : out STD_LOGIC;
        mem_read_dbg   : out STD_LOGIC;
        mem_write_dbg  : out STD_LOGIC;
        branch_dbg     : out STD_LOGIC;
        branch_taken_dbg : out STD_LOGIC
    );
end riscv_processor;

architecture Structural of riscv_processor is
    -- Program Counter signals
    signal pc_current    : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_plus4      : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_branch     : STD_LOGIC_VECTOR(31 downto 0);
    signal pc_next       : STD_LOGIC_VECTOR(31 downto 0);

    -- Instruction & decoded fields
    signal instruction   : STD_LOGIC_VECTOR(31 downto 0);
    signal opcode        : STD_LOGIC_VECTOR(6 downto 0);
    signal rd            : STD_LOGIC_VECTOR(4 downto 0);
    signal funct3        : STD_LOGIC_VECTOR(2 downto 0);
    signal rs1           : STD_LOGIC_VECTOR(4 downto 0);
    signal rs2           : STD_LOGIC_VECTOR(4 downto 0);
    signal funct7        : STD_LOGIC_VECTOR(6 downto 0);

    -- Control signals
    signal reg_write     : STD_LOGIC;
    signal alu_src       : STD_LOGIC;
    signal mem_read      : STD_LOGIC;
    signal mem_write     : STD_LOGIC;
        signal mem_to_reg    : STD_LOGIC;
    signal branch        : STD_LOGIC;
    signal alu_ctrl      : STD_LOGIC_VECTOR(2 downto 0);
    signal branch_taken  : STD_LOGIC;

    -- Datapath signals
    signal read_data1    : STD_LOGIC_VECTOR(31 downto 0);
    signal read_data2    : STD_LOGIC_VECTOR(31 downto 0);
    signal imm_ext       : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_operand_b : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_result    : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_zero      : STD_LOGIC;
    signal mem_read_data : STD_LOGIC_VECTOR(31 downto 0);
    signal write_back    : STD_LOGIC_VECTOR(31 downto 0);

begin
    -- ------------------------------------------------------------------------
    -- Instruction Field Slicing
    -- ------------------------------------------------------------------------
    opcode <= instruction(6 downto 0);
    rd     <= instruction(11 downto 7);
    funct3 <= instruction(14 downto 12);
    rs1    <= instruction(19 downto 15);
    rs2    <= instruction(24 downto 20);
    funct7 <= instruction(31 downto 25);

    -- ------------------------------------------------------------------------
    -- Next-PC Logic & Multiplexer
    -- ------------------------------------------------------------------------
    pc_plus4     <= std_logic_vector(unsigned(pc_current) + 4);
    pc_branch    <= std_logic_vector(unsigned(pc_current) + unsigned(imm_ext));
    branch_taken <= branch and alu_zero;
    pc_next      <= pc_branch when branch_taken = '1' else pc_plus4;

    -- ------------------------------------------------------------------------
    -- ALU Operand B Multiplexer (rs2 vs sign-extended immediate)
    -- ------------------------------------------------------------------------
    alu_operand_b <= imm_ext when alu_src = '1' else read_data2;

    -- ------------------------------------------------------------------------
    -- Write-Back Multiplexer (ALU result vs Data Memory read data)
    -- ------------------------------------------------------------------------
    write_back <= mem_read_data when mem_to_reg = '1' else alu_result;

    -- ------------------------------------------------------------------------
    -- Component Instantiations
    -- ------------------------------------------------------------------------
    U_PC : entity work.program_counter
        port map (
            clk     => clk,
            rst     => rst,
            pc_next => pc_next,
            pc_out  => pc_current
        );

    U_IMEM : entity work.instruction_memory
        port map (
            addr        => pc_current,
            instruction => instruction
        );

    U_CONTROL : entity work.control_unit
        port map (
            opcode     => opcode,
            funct3     => funct3,
            funct7     => funct7,
            reg_write  => reg_write,
            alu_src    => alu_src,
            mem_read   => mem_read,
            mem_write  => mem_write,
            mem_to_reg => mem_to_reg,
            branch     => branch,
            alu_ctrl   => alu_ctrl
        );

    U_REGFILE : entity work.register_file
        port map (
            clk        => clk,
            rst        => rst,
            reg_write  => reg_write,
            rs1        => rs1,
            rs2        => rs2,
            rd         => rd,
            write_data => write_back,
            read_data1 => read_data1,
            read_data2 => read_data2
        );

    U_IMMGEN : entity work.immediate_generator
        port map (
            instruction => instruction,
            imm_out     => imm_ext
        );

    U_ALU : entity work.alu
        port map (
            a        => read_data1,
            b        => alu_operand_b,
            alu_ctrl => alu_ctrl,
            result   => alu_result,
            zero     => alu_zero
        );

    U_DMEM : entity work.data_memory
        port map (
            clk        => clk,
            rst        => rst,
            mem_read   => mem_read,
            mem_write  => mem_write,
            addr       => alu_result,
            write_data => read_data2,
            read_data  => mem_read_data
        );

    -- ------------------------------------------------------------------------
    -- Observation Port Assignments
    -- ------------------------------------------------------------------------
    pc_dbg           <= pc_current;
    instr_dbg        <= instruction;
    rs1_data_dbg     <= read_data1;
    rs2_data_dbg     <= read_data2;
    imm_dbg          <= imm_ext;
    alu_result_dbg   <= alu_result;
    mem_data_dbg     <= mem_read_data;
    wb_data_dbg      <= write_back;
    reg_write_dbg    <= reg_write;
    mem_read_dbg     <= mem_read;
    mem_write_dbg    <= mem_write;
    branch_dbg       <= branch;
    branch_taken_dbg <= branch_taken;

end Structural;
