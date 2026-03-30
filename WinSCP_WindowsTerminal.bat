@echo off
setlocal EnableExtensions EnableDelayedExpansion

if /I "%~1"=="--run" goto run

@REM WinSCP PuTTY/Terminal client path:
@REM "<drive>:\<Path_to_file>\WinSCP_WindowsTerminal.bat" "!K" !U@!@ !# !/ "!N" "!P"

set "debugMode=n"
set "Line======================="
set /a count=1

set "RawKeyFile=%~1"
set "UserHost=%~2"
set "Port=%~3"
set "RemotePath=%~4"
set "SessionName=%~5"
set "Password=%~6"

set "SSH_PATH=cd -- ""%RemotePath%"" ^&^& exec bash -l"
set "WT_EXE=%USERPROFILE%\AppData\Local\Microsoft\WindowsApps\wt.exe"
set "SSH_EXE=ssh.exe"
set "SSHPASS_EXE=sshpass.exe"

set "AuthMode=prompt"
set "KeyFile="
set "PasswordDefined=no"
if defined Password set "PasswordDefined=yes"

if defined RawKeyFile (
    set "KeyFile=!RawKeyFile!"

    @REM Prefer an OpenSSH sibling with no extension when WinSCP passes a .ppk file.
    if /I "!KeyFile:~-4!"==".ppk" (
        set "KeyBase=!KeyFile:~0,-4!"
        set "BareCandidate=!KeyBase!"
        set "PemCandidate=!KeyBase!.pem"
        set "PpkPemCandidate=!KeyFile!.pem"

        if exist "!BareCandidate!" (
            set "KeyFile=!BareCandidate!"
        ) else if exist "!PemCandidate!" (
            set "KeyFile=!PemCandidate!"
        ) else if exist "!PpkPemCandidate!" (
            set "KeyFile=!PpkPemCandidate!"
        )
    )

    if exist "!KeyFile!" set "AuthMode=key"
)

if /I "!AuthMode!"=="prompt" if defined Password (
    where /Q "%SSHPASS_EXE%"
    if not errorlevel 1 set "AuthMode=password"
)

where /Q "%SSH_EXE%"
if errorlevel 1 (
    if exist "%SystemRoot%\Sysnative\OpenSSH\ssh.exe" (
        set "SSH_EXE=%SystemRoot%\Sysnative\OpenSSH\ssh.exe"
    ) else if exist "%SystemRoot%\System32\OpenSSH\ssh.exe" (
        set "SSH_EXE=%SystemRoot%\System32\OpenSSH\ssh.exe"
    ) else (
        echo ssh.exe was not found on PATH or in OpenSSH system folders.
        exit /b 1
    )
)

@REM Sysnative works for 32-bit callers, but the Windows Terminal child is a normal 64-bit process.
if /I not "%SSH_EXE:Sysnative=%"=="%SSH_EXE%" (
    set "SSH_EXE=%SSH_EXE:Sysnative=System32%"
)

if not exist "%WT_EXE%" (
    echo Windows Terminal was not found at:
    echo %WT_EXE%
    exit /b 1
)

if /I "%debugMode%"=="y" (
    echo !Line!
    echo Debugging
    echo !Line!
    echo RawKeyFile: %1
    echo Resolved KeyFile: !KeyFile!
    echo UserHost: !UserHost!
    echo Port: !Port!
    echo RemotePath: !RemotePath!
    echo SessionName: !SessionName!
    echo Password defined: !PasswordDefined!
    echo AuthMode: !AuthMode!
    echo SSH_EXE: !SSH_EXE!
    echo !Line!
    pause
)

"%WT_EXE%" new-tab --title "%SessionName%" "%ComSpec%" /k ""%~f0" --run "%SSH_EXE%" "%KeyFile%" "%Port%" "%UserHost%" "%RemotePath%" "%AuthMode%" "%Password%""
endlocal
exit /b

:run
set "SSH_EXE=%~2"
set "KeyFile=%~3"
set "Port=%~4"
set "UserHost=%~5"
set "RemotePath=%~6"
set "AuthMode=%~7"
set "Password=%~8"
set "SSH_PATH=cd -- ""%RemotePath%"" && exec bash -l"

echo Running SSH command...

if /I "%AuthMode%"=="key" (
    "%SSH_EXE%" -i "%KeyFile%" -p %Port% -t %UserHost% "%SSH_PATH%"
) else if /I "%AuthMode%"=="password" (
    sshpass.exe -p "%Password%" "%SSH_EXE%" -p %Port% -t %UserHost% "%SSH_PATH%"
) else (
    "%SSH_EXE%" -p %Port% -t %UserHost% "%SSH_PATH%"
)

echo.
echo Exit code: %ERRORLEVEL%
pause
endlocal
