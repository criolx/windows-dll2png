@echo off
title windows-dll2png AIO
mode con: cols=68 lines=25
color 0F

:MENU
cls
for /f "tokens=1 delims=:" %%a in ('findstr /n "^:TELA_MENU" "%~f0"') do set "LINHA=%%a"
more +%LINHA% "%~f0" | findstr /v "^:FIM_TELA" | findstr /b /c:"  "
choice /c 1234560 /n /m "  Escolha uma opcao [1-6, 0]: "

if errorlevel 7 exit /b
if errorlevel 6 goto ABRIR_PASTA
if errorlevel 5 set "ALVO=imageres.dll" & goto EXECUTAR
if errorlevel 4 set "ALVO=moricons.dll" & goto EXECUTAR
if errorlevel 3 set "ALVO=pifmgr.dll" & goto EXECUTAR
if errorlevel 2 set "ALVO=shell32.dll" & goto EXECUTAR
if errorlevel 1 set "ALVO=shell32.dll,pifmgr.dll,moricons.dll,imageres.dll" & goto EXECUTAR

:EXECUTAR
cls
echo.
echo   ================================================================
echo     Processando extracao em PNG...
echo   ================================================================
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Add-Type -AssemblyName System.Drawing; ^
   Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class IE { [DllImport(\"shell32.dll\", CharSet=CharSet.Auto)] public static extern uint ExtractIconEx(string f, int i, IntPtr[] l, IntPtr[] s, uint n); [DllImport(\"user32.dll\")] public static extern bool DestroyIcon(IntPtr h); }'; ^
   $base = Join-Path $env:USERPROFILE 'Desktop\Icones_Windows_PNG'; ^
   foreach ($d in '%ALVO%'.Split(',')) { ^
       $p = Join-Path \"$env:SystemRoot\System32\" $d; ^
       if (Test-Path $p) { ^
           $nome = [System.IO.Path]::GetFileNameWithoutExtension($d); ^
           $out  = Join-Path $base $nome; ^
           New-Item -ItemType Directory -Force -Path $out | Out-Null; ^
           $total = [IE]::ExtractIconEx($p, -1, $null, $null, 0); ^
           $c = 0; ^
           for ($i = 0; $i -lt $total; $i++) { ^
               $l = New-Object IntPtr[] 1; ^
               [IE]::ExtractIconEx($p, $i, $l, $null, 1) | Out-Null; ^
               if ($l[0] -ne [IntPtr]::Zero) { ^
                   $ic = [System.Drawing.Icon]::FromHandle($l[0]); ^
                   $b  = $ic.ToBitmap(); ^
                   $b.Save((Join-Path $out \"${nome}_$i.png\"), [System.Drawing.Imaging.ImageFormat]::Png); ^
                   $b.Dispose(); $ic.Dispose(); ^
                   [IE]::DestroyIcon($l[0]) | Out-Null; ^
                   $c++; ^
               } ^
           } ^
           Write-Host \"    [+] $d ($c icones)\" -ForegroundColor Green; ^
       } else { ^
           Write-Host \"    [-] $d nao encontrada\" -ForegroundColor Red; ^
       } ^
   }"

echo.
echo   ================================================================
echo   Concluido. Pressione qualquer tecla para voltar...
pause >nul
goto MENU

:ABRIR_PASTA
set "DEST=%USERPROFILE%\Desktop\Icones_Windows_PNG"
if not exist "%DEST%" mkdir "%DEST%"
start "" explorer.exe "%DEST%"
goto MENU

:TELA_MENU
  
  ================================================================
                   windows-dll2png AIO  [v1.0]
  ================================================================
  
    Selecione uma opcao:
  
    [1]  Pacote Completo (shell32, pifmgr, moricons, imageres)
    [2]  shell32.dll     (Icones classicos do sistema)
    [3]  pifmgr.dll      (Icones retro Win95/98)
    [4]  moricons.dll    (Icones pixelados MS-DOS)
    [5]  imageres.dll    (Icones modernos)
  
    [6]  Abrir pasta de saida
  
    [0]  Sair
  
  ================================================================
:FIM_TELA
