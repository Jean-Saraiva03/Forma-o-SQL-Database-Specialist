#!/usr/bin/env bash
# =====================================================================
# PARTE 3 — BACKUP E RECOVERY COM MYSQLDUMP (Linux / macOS / Git Bash)
# ---------------------------------------------------------------------
# Uso:   ./scripts/backup_recovery.sh            (usuário root)
#        MYSQL_USUARIO=admin ./scripts/backup_recovery.sh
#
# A senha é pedida a cada comando (-p). Para não digitar toda vez, use
# o mysql_config_editor (login-path), e não a senha escrita no script.
#
# Os arquivos são gerados em backups/, na raiz do módulo.
# =====================================================================
set -euo pipefail

USUARIO="${MYSQL_USUARIO:-root}"
cd "$(dirname "$0")/.."          # raiz do módulo
mkdir -p backups

# Opções usadas nos dois backups:
#   --single-transaction  cópia consistente das tabelas InnoDB SEM travar
#                         o banco: o dump lê uma "foto" do início da
#                         transação, mesmo com vendas acontecendo.
#   --routines            inclui PROCEDURES e FUNCTIONS (não vêm por padrão)
#   --events              inclui EVENTOS agendados (não vêm por padrão)
#   --triggers            inclui TRIGGERS (já é o padrão; fica explícito)
#   --databases           grava CREATE DATABASE + USE no arquivo: a
#                         restauração recria o banco sozinha
#   --result-file         grava o arquivo direto em UTF-8. No Windows
#                         PowerShell 5.1, o ">" gravaria em UTF-16, e o
#                         arquivo não poderia ser restaurado.
OPCOES="--single-transaction --routines --events --triggers"

echo "== 1. Backup do banco ecommerce"
mysqldump -u "$USUARIO" -p $OPCOES \
    --databases ecommerce \
    --result-file=backups/ecommerce_backup.sql

echo "== 2. Backup de vários bancos num arquivo só (ecommerce, universidade, company)"
mysqldump -u "$USUARIO" -p $OPCOES \
    --databases ecommerce universidade company \
    --result-file=backups/bancos_completos_backup.sql

ls -lh backups/

# ---------------------------------------------------------------------
# 3. RECOVERY: apaga o banco ecommerce e o restaura a partir do backup.
#    Pede confirmação, porque o DROP é irreversível.
# ---------------------------------------------------------------------
read -r -p "Testar o recovery? O banco ecommerce será APAGADO e restaurado do backup. Digite SIM: " RESPOSTA
if [ "$RESPOSTA" != "SIM" ]; then
    echo "Recovery não executado."
    exit 0
fi

echo "== 3a. Conferência ANTES"
mysql -u "$USUARIO" -p --table < scripts/04_conferencia_backup.sql > backups/conferencia_antes.txt

echo "== 3b. Simulando a perda do banco"
mysql -u "$USUARIO" -p -e "DROP DATABASE ecommerce;"

echo "== 3c. Restaurando"
# "source" funciona igual no bash, no cmd e no PowerShell (o "<" não existe no PowerShell)
mysql -u "$USUARIO" -p -e "source backups/ecommerce_backup.sql"

echo "== 3d. Conferência DEPOIS"
mysql -u "$USUARIO" -p --table < scripts/04_conferencia_backup.sql > backups/conferencia_depois.txt

if diff -q backups/conferencia_antes.txt backups/conferencia_depois.txt > /dev/null; then
    echo "OK: banco restaurado idêntico ao original (tabelas, procedures, triggers e eventos)."
else
    echo "ATENÇÃO: diferenças encontradas:"
    diff backups/conferencia_antes.txt backups/conferencia_depois.txt || true
fi
