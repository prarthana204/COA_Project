-- ============================================================================
-- Testbench: alu_testbench.vhd
-- Description: Verifies 32-bit ALU operations (ADD, SUB, AND, OR, EQ)
-- Uses assertions and reports clear PASS/FAIL messages. Stops automatically.
-- ============================================================================

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu_testbench is
end alu_testbench;

architecture Behavioral of alu_testbench is
    signal a        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal b        : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
    signal alu_ctrl : STD_LOGIC_VECTOR(2 downto 0)  := "000";
    signal result   : STD_LOGIC_VECTOR(31 downto 0);
    signal zero     : STD_LOGIC;
begin
    DUT : entity work.alu
        port map (
            a        => a,
            b        => b,
            alu_ctrl => alu_ctrl,
            result   => result,
            zero     => zero
        );

    stim_proc : process
        variable pass_count : integer := 0;
        variable fail_count : integer := 0;

        procedure check_alu(
            test_name : in string;
            in_a      : in STD_LOGIC_VECTOR(31 downto 0);
            in_b      : in STD_LOGIC_VECTOR(31 downto 0);
            ctrl      : in STD_LOGIC_VECTOR(2 downto 0);
            exp_res   : in STD_LOGIC_VECTOR(31 downto 0);
            exp_zero  : in STD_LOGIC
        ) is
        begin
            a        <= in_a;
            b        <= in_b;
            alu_ctrl <= ctrl;
            wait for 10 ns;

            if result = exp_res and zero = exp_zero then
                report "PASS: " & test_name severity note;
                pass_count := pass_count + 1;
            else
                report "FAIL: " & test_name &
                       " | got result=" & to_hstring(result) &
                       " zero=" & std_logic'image(zero) &
                       " | expected result=" & to_hstring(exp_res) &
                       " zero=" & std_logic'image(exp_zero)
                       severity error;
                fail_count := fail_count + 1;
            end if;
        end procedure;
    begin
        report "========== ALU TESTBENCH START ==========" severity note;

        -- Addition tests
        check_alu("ADD positive (10 + 20 = 30)",
                  x"0000000A", x"00000014", "000", x"0000001E", '0');
        check_alu("ADD negative (-5 + 5 = 0, zero=1)",
                  x"FFFFFFFB", x"00000005", "000", x"00000000", '1');
        check_alu("ADD zero (0 + 0 = 0, zero=1)",
                  x"00000000", x"00000000", "000", x"00000000", '1');

        -- Subtraction tests
        check_alu("SUB different (30 - 10 = 20, zero=0)",
                  x"0000001E", x"0000000A", "001", x"00000014", '0');
        check_alu("SUB equal (25 - 25 = 0, zero=1)",
                  x"00000019", x"00000019", "001", x"00000000", '1');
        check_alu("SUB negative result (10 - 20 = -10)",
                  x"0000000A", x"00000014", "001", x"FFFFFFF6", '0');

        -- Logical tests
        check_alu("AND (0x0F0F & 0x00FF = 0x000F)",
                  x"00000F0F", x"000000FF", "010", x"0000000F", '0');
        check_alu("OR  (0x0F00 | 0x000F = 0x0F0F)",
                  x"00000F00", x"0000000F", "011", x"00000F0F", '0');

        -- Equality comparison tests
        check_alu("EQ equal (42 == 42 -> 1, zero=0)",
                  x"0000002A", x"0000002A", "100", x"00000001", '0');
        check_alu("EQ not equal (42 == 99 -> 0, zero=1)",
                  x"0000002A", x"00000063", "100", x"00000000", '1');

        report "========== ALU SUMMARY: " &
               integer'image(pass_count) & " PASSED, " &
               integer'image(fail_count) & " FAILED =========="
               severity note;

        assert fail_count = 0
            report "ALU TESTBENCH FAILED!" severity failure;

        wait;
    end process;
end Behavioral;
