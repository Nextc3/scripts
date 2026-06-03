@echo off
REM Script de Otimizacao do Sistema
REM Data: 2026-06-03

setlocal enabledelayedexpansion

echo ===============================================
echo    Script de Otimizacao do Sistema Windows
echo ===============================================
echo.

REM Verificar permissoes de administrador
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Erro: Este script requer permissoes de administrador!
    echo Por favor, execute como administrador.
    pause
    exit /b 1
)

echo [1/5] Limpando arquivos temporarios...
del /q /f /s %temp%\* >nul 2>&1
del /q /f /s %windir%\temp\* >nul 2>&1
echo Done!

echo [2/5] Limpando cache do disco...
cleanmgr /sageset:1 >nul 2>&1
cleanmgr /sagerun:1 >nul 2>&1
echo Done!

echo [3/5] Desfragmentando disco...
defrag C: /U /V >nul 2>&1
echo Done!

echo [4/5] Limpando Prefetch...
del /q /f /s %windir%\Prefetch\* >nul 2>&1
echo Done!

echo [5/5] Otimizando servicos...
echo Iniciando servicos essenciais...
net start Windows Update >nul 2>&1
net start wuauserv >nul 2>&1
echo Done!

echo.
echo ===============================================
echo    Otimizacao Concluida com Sucesso!
echo ===============================================
echo.

pause
