@echo off
REM =====================================================================
REM PARTE 3 - BACKUP E RECOVERY COM MYSQLDUMP (Windows)
REM ---------------------------------------------------------------------
REM Uso: clique duas vezes ou rode no cmd. A senha do root e pedida a
REM cada comando.
REM
REM Se "mysqldump" nao for reconhecido, ajuste MYSQL_BIN para a pasta
REM bin da sua instalacao do MySQL.
REM Os arquivos sao gerados em backups\, na raiz do modulo.
REM =====================================================================
chcp 65001 > nul
setlocal

set "MYSQL_BIN=C:\Program Files\MySQL\MySQL Server 8.0\bin"
set "PATH=%MYSQL_BIN%;%PATH%"
set "USUARIO=root"
set "OPCOES=--single-transaction --routines --events --triggers"

cd /d "%~dp0.."
if not exist backups mkdir backups

echo == 1. Backup do banco ecommerce
mysqldump -u %USUARIO% -p %OPCOES% --databases ecommerce --result-file=backups\ecommerce_backup.sql || goto erro

echo == 2. Backup de varios bancos (ecommerce, universidade, company)
mysqldump -u %USUARIO% -p %OPCOES% --databases ecommerce universidade company --result-file=backups\bancos_completos_backup.sql || goto erro

dir backups

echo.
set /p "RESPOSTA=Testar o recovery? O banco ecommerce sera APAGADO e restaurado do backup. Digite SIM: "
if /i not "%RESPOSTA%"=="SIM" (
    echo Recovery nao executado.
    goto fim
)

echo == 3a. Conferencia ANTES
mysql -u %USUARIO% -p --table < scripts\04_conferencia_backup.sql > backups\conferencia_antes.txt || goto erro

echo == 3b. Simulando a perda do banco
mysql -u %USUARIO% -p -e "DROP DATABASE ecommerce;" || goto erro

echo == 3c. Restaurando
mysql -u %USUARIO% -p -e "source backups/ecommerce_backup.sql" || goto erro

echo == 3d. Conferencia DEPOIS
mysql -u %USUARIO% -p --table < scripts\04_conferencia_backup.sql > backups\conferencia_depois.txt || goto erro

fc backups\conferencia_antes.txt backups\conferencia_depois.txt > nul
if errorlevel 1 (
    echo ATENCAO: diferencas encontradas. Compare os arquivos conferencia_antes.txt e conferencia_depois.txt.
) else (
    echo OK: banco restaurado identico ao original.
)
goto fim

:erro
echo ERRO: o comando acima falhou. Nada mais foi executado.

:fim
pause
