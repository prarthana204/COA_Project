@echo off
setlocal enabledelayedexpansion

REM Move to the directory containing this batch file
cd /d "%~dp0"

echo ============================================================================
echo  32-bit Single-Cycle RISC-V Processor - Automated GHDL Simulation
echo ============================================================================
echo.

REM Verify GHDL is accessible
where ghdl >nul 2>nul
if errorlevel 1 (
    echo [ERROR] GHDL was not found in PATH. Please install GHDL and retry.
    pause
    exit /b 1
)

REM Ensure waveform output directory exists
if not exist "REPORT\output_screenshots" (
    mkdir "REPORT\output_screenshots"
)

echo [1/6] Analyzing VHDL source files in dependency order (VHDL-2008)...
for %%F in (
    "VHDL\program_counter.vhdl"
    "VHDL\instruction_memory.vhdl"
    "VHDL\register_file.vhdl"
    "VHDL\immediate_generator.vhdl"
    "VHDL\alu.vhdl"
    "VHDL\control_unit.vhdl"
    "VHDL\data_memory.vhdl"
    "VHDL\riscv_processor.vhdl"
) do (
    echo   - Analyzing %%~F
    ghdl -a --std=08 %%F
    if errorlevel 1 (
        echo [ERROR] Failed to analyze %%~F
        pause
        exit /b 1
    )
)

echo.
echo [2/6] Analyzing testbench files...
for %%F in (
    "TESTBENCH\alu_testbench.vhdl"
    "TESTBENCH\riscv_processor_testbench.vhdl"
) do (
    echo   - Analyzing %%~F
    ghdl -a --std=08 %%F
    if errorlevel 1 (
        echo [ERROR] Failed to analyze %%~F
        pause
        exit /b 1
    )
)

echo.
echo [3/6] Elaborating alu_testbench...
ghdl -e --std=08 alu_testbench
if errorlevel 1 (
    echo [ERROR] Failed to elaborate alu_testbench
    pause
    exit /b 1
)

echo.
echo [4/6] Running alu_testbench and generating alu.vcd...
ghdl -r --std=08 alu_testbench --vcd=REPORT\output_screenshots\alu.vcd
if errorlevel 1 (
    echo [ERROR] alu_testbench simulation failed
    pause
    exit /b 1
)

echo.
echo [5/6] Elaborating riscv_processor_testbench...
ghdl -e --std=08 riscv_processor_testbench
if errorlevel 1 (
    echo [ERROR] Failed to elaborate riscv_processor_testbench
    pause
    exit /b 1
)

echo.
echo [6/6] Running riscv_processor_testbench and generating riscv_processor.vcd...
ghdl -r --std=08 riscv_processor_testbench --vcd=REPORT\output_screenshots\riscv_processor.vcd
if errorlevel 1 (
    echo [ERROR] riscv_processor_testbench simulation failed
    pause
    exit /b 1
)

echo.
echo ============================================================================
echo  SUCCESS: All compilations and simulations completed without errors!
echo  Waveforms saved to:
echo    - REPORT\output_screenshots\alu.vcd
echo    - REPORT\output_screenshots\riscv_processor.vcd
echo ============================================================================
echo.
echo To view waveforms in GTKWave, run:
echo   gtkwave REPORT\output_screenshots\riscv_processor.vcd
echo   gtkwave REPORT\output_screenshots\alu.vcd
echo.
exit /b 0
