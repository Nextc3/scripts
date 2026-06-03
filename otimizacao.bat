@echo off
title Manutencao Suporte Windows - Otimizacao
color 0A

REM Script de Otimizacao e Manutencao do Sistema Windows
REM Data: 2026-06-03
REM Versao: 2.0 - Corporativo

setlocal enabledelayedexpansion

echo ============================================
echo  MANUTENCAO SEGURA - WINDOWS CORPORATIVO
echo ============================================
echo.

REM Verificar permissoes de administrador
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Erro: Este script requer permissoes de administrador!
    echo Por favor, execute como administrador.
    pause
    exit /b 1
)

echo [1/9] Criando ponto de restauracao...
powershell -Command "Checkpoint-Computer -Description 'Antes_Manutencao_Suporte' -RestorePointType 'MODIFY_SETTINGS'" 2>nul

echo.
echo [2/9] Limpando temporarios do Windows...
del /s /f /q C:\Windows\Temp\*.* 2>nul
for /d %%p in (C:\Windows\Temp\*) do rmdir "%%p" /s /q 2>nul

echo.
echo [3/9] Limpando temporarios do usuario atual...
del /s /f /q "%TEMP%\*.*" 2>nul
for /d %%p in ("%TEMP%\*") do rmdir "%%p" /s /q 2>nul

echo.
echo [4/9] Limpando temporarios de todos os usuarios...
for /d %%u in (C:\Users\*) do (
    if exist "%%u\AppData\Local\Temp" (
        echo Limpando: %%u\AppData\Local\Temp
        del /s /f /q "%%u\AppData\Local\Temp\*.*" 2>nul
        for /d %%p in ("%%u\AppData\Local\Temp\*") do rmdir "%%p" /s /q 2>nul
    )
)

echo.
echo [5/9] Limpando cache DNS...
ipconfig /flushdns

echo.
echo [6/9] Parando SysMain...
sc stop SysMain 2>nul
sc config SysMain start= disabled

echo.
echo [7/9] Colocando Windows Search em manual...
sc stop WSearch 2>nul
sc config WSearch start= demand

echo.
echo [8/9] Verificando imagem do Windows com DISM...
DISM /Online /Cleanup-Image /RestoreHealth

echo.
echo [9/9] Verificando arquivos do sistema com SFC...
sfc /scannow

echo.
echo ============================================
echo  VERIFICACAO BASICA DO DISCO
echo ============================================
wmic diskdrive get model,status

echo.
echo Rodando CHKDSK somente leitura...
chkdsk C:

echo.
echo ============================================
echo  LIMPEZA DE DISCO DO WINDOWS
echo ============================================
echo Marque temporarios, lixeira, miniaturas e arquivos de update.
cleanmgr

echo.
echo ============================================
echo  OTIMIZACOES ADICIONAIS
echo ============================================
echo.

echo [Otimizacao 1/3] Limpando Prefetch...
del /q /f /s %windir%\Prefetch\* >nul 2>&1

echo [Otimizacao 2/3] Desfragmentando disco...
defrag C: /U /V >nul 2>&1

echo [Otimizacao 3/3] Otimizando servicos...
echo Iniciando servicos essenciais...
net start Windows Update >nul 2>&1
net start wuauserv >nul 2>&1

echo.
echo ============================================
echo  FINALIZACAO
echo ============================================
echo Todas as etapas foram concluidas com sucesso!
echo.
echo Recomendacoes:
echo - Reinicie o computador agora para consolidar todas as alteracoes
echo - Monitore a temperatura do sistema
echo - Verifique se o desempenho melhorou
echo.
pause
