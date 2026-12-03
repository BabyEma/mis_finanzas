@echo off
setlocal
cd /d "%~dp0"
where flutter >nul 2>&1 || (
  echo Abre esta carpeta desde una terminal donde funcione flutter doctor.
  exit /b 1
)
if not exist android (
  set "plantilla=%TEMP%\mis_finanzas_%RANDOM%_%RANDOM%"
  call :crear_android || exit /b 1
)
call flutter pub get || exit /b 1
call flutter test || exit /b 1
call flutter devices
exit /b %errorlevel%

:crear_android
if exist "%plantilla%" exit /b 1
call flutter create --no-pub --platforms=android --project-name mis_finanzas "%plantilla%" || exit /b 1
move "%plantilla%\android" android >nul || exit /b 1
rmdir /s /q "%plantilla%"
exit /b 0
