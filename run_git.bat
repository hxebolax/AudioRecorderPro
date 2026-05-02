@echo off
chcp 65001 >nul

REM ============================================================================
REM Script para subir cambios a GitHub
REM Repositorio: hxebolax/AudioRecorderPro
REM ============================================================================

setlocal enabledelayedexpansion

REM URL del repositorio remoto.
set "REPO_URL=https://github.com/hxebolax/AudioRecorderPro.git"

REM Rama principal que se usará en GitHub.
set "RAMA=main"

echo.
echo ============================================================
echo  AudioRecorderPro - Subir cambios a GitHub
echo ============================================================
echo.

REM Comprobar si Git está instalado.
git --version >nul 2>&1

if errorlevel 1 (
	echo ERROR: Git no está instalado o no está en el PATH.
	echo.
	echo Instala Git desde:
	echo https://git-scm.com/download/win
	echo.
	pause
	exit /b 1
)

REM Pedir comentario para el commit.
set "COMENTARIO="

set /p "COMENTARIO=Escribe el comentario del commit: "

if "%COMENTARIO%"=="" (
	echo.
	echo ERROR: El comentario no puede estar vacío.
	echo.
	pause
	exit /b 1
)

REM Comprobar si estamos dentro de un repositorio Git.
git rev-parse --is-inside-work-tree >nul 2>&1

if errorlevel 1 (
	echo.
	echo No se ha detectado repositorio Git local.
	echo Inicializando repositorio...
	echo.

	git init

	if errorlevel 1 (
		echo ERROR: No se pudo inicializar el repositorio Git.
		pause
		exit /b 1
	)
)

REM Configurar la rama principal como main.
git branch -M %RAMA%

REM Comprobar si ya existe el remoto origin.
git remote get-url origin >nul 2>&1

if errorlevel 1 (
	echo.
	echo Agregando remoto origin...
	echo.

	git remote add origin %REPO_URL%

	if errorlevel 1 (
		echo ERROR: No se pudo agregar el remoto origin.
		pause
		exit /b 1
	)
) else (
	echo.
	echo Actualizando URL del remoto origin...
	echo.

	git remote set-url origin %REPO_URL%
)

REM Mostrar estado actual.
echo.
echo Estado actual del repositorio:
echo ------------------------------------------------------------
git status --short
echo ------------------------------------------------------------
echo.

REM Agregar todos los archivos.
echo Agregando archivos...
git add .

if errorlevel 1 (
	echo ERROR: No se pudieron agregar los archivos.
	pause
	exit /b 1
)

REM Comprobar si hay cambios preparados para commit.
git diff --cached --quiet

if not errorlevel 1 (
	echo.
	echo No hay cambios nuevos para subir.
	echo.
	pause
	exit /b 0
)

REM Crear commit.
echo.
echo Creando commit...
git commit -m "%COMENTARIO%"

if errorlevel 1 (
	echo ERROR: No se pudo crear el commit.
	pause
	exit /b 1
)

REM Subir cambios a GitHub.
echo.
echo Subiendo cambios a GitHub...
git push -u origin %RAMA%

if errorlevel 1 (
	echo.
	echo ERROR: No se pudieron subir los cambios.
	echo.
	echo Posibles causas:
	echo 1. No has iniciado sesión en GitHub desde Git.
	echo 2. El repositorio remoto no existe o la URL no es correcta.
	echo 3. GitHub necesita un token o autenticación mediante navegador.
	echo 4. Hay cambios remotos que primero hay que descargar.
	echo.
	pause
	exit /b 1
)

echo.
echo ============================================================
echo  Cambios subidos correctamente a GitHub.
echo ============================================================
echo.

pause
exit /b 0