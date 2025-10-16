@echo off
echo ================================================
echo   VERIFICACION DE CONFIGURACION PARA DESARROLLO
echo ================================================
echo.

echo [1/4] Verificando IP local...
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
    echo     IP encontrada: %%a
)
echo.

echo [2/4] Verificando si Django esta corriendo...
curl -s http://192.168.1.8:8000/api/health/ >nul 2>&1
if %errorlevel% equ 0 (
    echo     ✓ Django esta corriendo en http://192.168.1.8:8000
) else (
    echo     X Django NO esta corriendo o no es accesible
    echo     Ejecuta: python manage.py runserver 0.0.0.0:8000
)
echo.

echo [3/4] Verificando configuracion de Flutter...
findstr /C:"192.168.1.8" "lib\config\app_config.dart" >nul 2>&1
if %errorlevel% equ 0 (
    echo     ✓ App configurada para desarrollo local
) else (
    echo     X App NO configurada para desarrollo local
    echo     Revisa lib\config\app_config.dart
)
echo.

echo [4/4] Instrucciones:
echo     1. Asegurate que Django este corriendo con: python manage.py runserver 0.0.0.0:8000
echo     2. Conecta tu telefono a la misma red WiFi
echo     3. En Flutter presiona 'r' para hot reload
echo     4. Intenta hacer login
echo.

echo ================================================
echo   CHECKLIST COMPLETO
echo ================================================
pause
