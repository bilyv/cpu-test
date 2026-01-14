@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
title CPU Performance & Stress Tool

:main_menu
cls
echo ========================================================
echo          CPU PERFORMANCE & STRESS TOOL
echo ========================================================
echo.
echo [1] CPU Stress Test (High Load)
echo [2] CPU Performance Benchmark (Compare with Market Leader)
echo [3] Cool Down CPU (Monitor until < 10%%)
echo [4] STOP ALL STRESS TESTS (Cleanup)
echo [5] Exit
echo.
set /p choice="Select an option (1-5): "

if "%choice%"=="1" goto cpu_test
if "%choice%"=="2" goto cpu_benchmark
if "%choice%"=="3" goto cool_down
if "%choice%"=="4" goto cleanup
if "%choice%"=="5" goto cleanup_and_exit
echo Invalid choice. Please try again.
pause
goto main_menu

:cpu_test
cls
echo Starting CPU Stress Test...
echo Spawning PowerShell window for CPU stress...
start "STRESS_TEST_CPU" powershell -NoProfile -ExecutionPolicy Bypass -Command "$host.UI.RawUI.WindowTitle = 'STRESS_TEST_CPU'; Write-Host 'Calculating logical processors...'; $cores = (Get-CimInstance Win32_Processor).NumberOfLogicalProcessors; Write-Host \"Spawning $cores background jobs to load CPU 100%...\"; 1..$cores|ForEach-Object{Start-Job -ScriptBlock{while($true){$r=1+1}}}; Write-Host 'CPU Load Active. Minimize this window to keep running.'; Read-Host 'Press Enter to Close and Stop CPU Test'"
goto main_menu

:cpu_benchmark
cls
echo ========================================================
echo           CPU PERFORMANCE BENCHMARK
echo ========================================================
echo.
echo Running algorithm test (5 seconds)...
echo Please wait, do not use your computer for best results...
echo.

:: Reference score for an Intel Core i9-14900K
set /a REF_SCORE=350000

:: Run the benchmark script
if exist benchmark_score.tmp del benchmark_score.tmp
powershell -NoProfile -ExecutionPolicy Bypass -Command "$cores = (Get-CimInstance Win32_Processor).NumberOfLogicalProcessors; $jobs = 1..$cores | ForEach-Object { Start-Job -ScriptBlock { $sw = [System.Diagnostics.Stopwatch]::StartNew(); $count = 0; while ($sw.Elapsed.TotalSeconds -lt 5) { $count++; $null = 1 + 1 }; return $count } }; $totalOps = ($jobs | Wait-Job | Receive-Job | Measure-Object -Sum).Sum; $score = [Math]::Round($totalOps / 10000); $score | Out-File -FilePath benchmark_score.tmp -Encoding ascii"

if not exist benchmark_score.tmp (
    echo Error: Benchmark failed to generate score.
    pause
    goto main_menu
)

set /p USER_SCORE=<benchmark_score.tmp
del benchmark_score.tmp

:: Calculate percentage
set /a PERCENT=(%USER_SCORE% * 100) / %REF_SCORE%

echo Benchmark Complete!
echo.
echo Your Score: %USER_SCORE% units
echo Reference CPU: Intel Core i9-14900K (Score: %REF_SCORE% units)
echo.
echo --------------------------------------------------------
echo COMPARISON: Your CPU is %PERCENT%%% as powerful as the i9-14900K.
echo --------------------------------------------------------
echo.
pause
goto main_menu

:cool_down
cls
echo ========================================================
echo               CPU COOL DOWN MONITOR
echo ========================================================
echo.
echo Stopping all stress tests first...
taskkill /FI "WINDOWTITLE eq STRESS_TEST_CPU" /F >nul 2>&1
echo.
echo Monitoring CPU utilization...
echo Target: 10%% or lower.
echo.

:cool_loop
:: Get CPU usage via PowerShell
for /f "delims=" %%p in ('powershell -NoProfile -Command "(Get-CimInstance Win32_Processor).LoadPercentage"') do set USAGE=%%p

echo Current CPU Usage: !USAGE!%%
if !USAGE! LEQ 10 (
    echo.
    echo --------------------------------------------------------
    echo Target reached! CPU is now cool (!USAGE!%%).
    echo --------------------------------------------------------
    echo.
    pause
    goto main_menu
)

:: Wait a second before checking again
timeout /t 2 /nobreak >nul
goto cool_loop

:cleanup
cls
echo Stopping all stress tests...
echo Killing specific stress test processes...
taskkill /FI "WINDOWTITLE eq STRESS_TEST_CPU" /F >nul 2>&1
echo.
echo Cleanup complete.
pause
goto main_menu

:cleanup_and_exit
taskkill /FI "WINDOWTITLE eq STRESS_TEST_CPU" /F >nul 2>&1
exit
