@echo off
echo === Building BH Project ===

:: 编译命令行版本 bh.exe
echo [1/2] Building CLI version (bh.exe)...
go build -o ../bh.exe .

:: 编译无控制台版本 bhg.exe
:: -ldflags="-H windowsgui" 是核心，它告诉 Windows 这是一个 GUI 程序，不要分配 CMD 黑框
echo [2/2] Building GUI/Silent version (bhg.exe)...
go build -ldflags="-H windowsgui" -o ../bhg.exe .

echo === Build Complete! ===
pause
