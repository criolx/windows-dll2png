@echo off
title windows-dll2png AIO
mode con: cols=68 lines=26
color 0F

:MENU
cls
(
    echo.
    echo   ================================================================
    echo                    windows-dll2png AIO  [v1.0]
    echo   ================================================================
    echo.
    echo     Selecione uma opcao:
    echo.
    echo     [1]  Pacote Completo ^(shell32, pifmgr, moricons, imageres^)
    echo     [2]  shell32.dll     ^(Icones classicos do sistema^)
    echo     [3]  pifmgr.dll      ^(Icones retro Win95/98^)
    echo     [4]  moricons.dll    ^(Icones pixelados MS-DOS^)
    echo     [5]  imageres.dll    ^(Icones modernos^)
    echo.
    echo     [6]  Selecionar arquivo ^(.dll / .exe^)
    echo     [7]  Abrir pasta de saida
    echo.
    echo     [0]  Sair
    echo.
    echo   ================================================================
)
choice /c 12345670 /n /m "  Escolha uma opcao [1-7, 0]: "

if errorlevel 8 exit /b
if errorlevel 7 goto ABRIR_PASTA
if errorlevel 6 set "MODO=DIALOG" & goto EXECUTAR
if errorlevel 5 set "MODO=LISTA" & set "ALVO=imageres.dll" & goto EXECUTAR
if errorlevel 4 set "MODO=LISTA" & set "ALVO=moricons.dll" & goto EXECUTAR
if errorlevel 3 set "MODO=LISTA" & set "ALVO=pifmgr.dll" & goto EXECUTAR
if errorlevel 2 set "MODO=LISTA" & set "ALVO=shell32.dll" & goto EXECUTAR
if errorlevel 1 set "MODO=LISTA" & set "ALVO=shell32.dll,pifmgr.dll,moricons.dll,imageres.dll" & goto EXECUTAR

:EXECUTAR
cls
(
    echo.
    echo   ================================================================
    echo     Processando extracao em PNG...
    echo   ================================================================
    echo.
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Add-Type -AssemblyName System.Drawing, System.Windows.Forms; ^
   Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public class IE { [DllImport(\"shell32.dll\", CharSet=CharSet.Auto)] public static extern uint ExtractIconEx(string f, int i, IntPtr[] l, IntPtr[] s, uint n); [DllImport(\"user32.dll\")] public static extern bool DestroyIcon(IntPtr h); }'; ^
   $base = Join-Path $env:USERPROFILE 'Desktop\Icones_Windows_PNG'; ^
   function Extrair($caminho) { ^
       $nome = [System.IO.Path]::GetFileNameWithoutExtension($caminho); ^
       $out  = Join-Path $base $nome; ^
       New-Item -ItemType Directory -Force -Path $out | Out-Null; ^
       $total = [IE]::ExtractIconEx($caminho, -1, $null, $null, 0); ^
       $c = 0; ^
       for ($i = 0; $i -lt $total; $i++) { ^
           $l = New-Object IntPtr[] 1; ^
           [IE]::ExtractIconEx($caminho, $i, $l, $null, 1) | Out-Null; ^
           if ($l[0] -ne [IntPtr]::Zero) { ^
               $ic = [System.Drawing.Icon]::FromHandle($l[0]); ^
               $b  = $ic.ToBitmap(); ^
               $b.Save((Join-Path $out \"${nome}_$i.png\"), [System.Drawing.Imaging.ImageFormat]::Png); ^
               $b.Dispose(); $ic.Dispose(); ^
               [IE]::DestroyIcon($l[0]) | Out-Null; ^
               $c++; ^
           } ^
       } ^
       Write-Host \"    [+] $(Split-Path $caminho -Leaf) ($c icones)\" -ForegroundColor Green; ^
   } ^
   if ('%MODO%' -eq 'DIALOG') { ^
       $dlg = New-Object System.Windows.Forms.OpenFileDialog; ^
       $dlg.InitialDirectory = \"$env:SystemRoot\System32\"; ^
       $dlg.Filter = 'DLL e EXE (*.dll;*.exe)|*.dll;*.exe|Todos (*.*)|*.*'; ^
       if ($dlg.ShowDialog() -eq 'OK') { Extrair $dlg.FileName } else { Write-Host '    [!] Cancelado.' -ForegroundColor Yellow } ^
   } else { ^
       foreach ($d in '%ALVO%'.Split(',')) { ^
           $p = Join-Path \"$env:SystemRoot\System32\" $d; ^
           if (Test-Path $p) { Extrair $p } else { Write-Host \"    [-] $d nao encontrada\" -ForegroundColor Red } ^
       } ^
   }"

(
    echo.
    echo   ================================================================
    echo   Concluido. Pressione qualquer tecla para voltar...
)
pause >nul
goto MENU

:ABRIR_PASTA
set "DEST=%USERPROFILE%\Desktop\Icones_Windows_PNG"
if not exist "%DEST%" mkdir "%DEST%"
start "" explorer.exe "%DEST%"
goto MENU
