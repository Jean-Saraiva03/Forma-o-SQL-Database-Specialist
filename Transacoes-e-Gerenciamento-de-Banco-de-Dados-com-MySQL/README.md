# 🔄 Transações e Gerenciamento de Banco de Dados com MySQL

Desafio final da formação, em três partes, sobre o banco **e-commerce**:

| Parte | Tema | Script |
|---|---|---|
| 1 | Transações com `autocommit` desligado: `COMMIT`, `ROLLBACK` e `SAVEPOINT` | [`01_transacoes.sql`](scripts/01_transacoes.sql) |
| 2 | Transação dentro de uma procedure, com verificação de erro e `ROLLBACK` total ou parcial | [`02_transacao_procedure.sql`](scripts/02_transacao_procedure.sql) |
| 3 | Backup e recovery com `mysqldump`, incluindo procedures, triggers, eventos e views | [`backup_recovery.sh`](scripts/backup_recovery.sh) / [`.bat`](scripts/backup_recovery.bat) + [`backups/`](backups) |

**Tecnologia:** MySQL 8. Tudo foi executado e testado no **MySQL 8.0.46**.

---

## 📁 Estrutura

```
Transacoes-e-Gerenciamento-de-Banco-de-Dados-com-MySQL/
├── README.md
├── scripts/
│   ├── 00_preparacao.sql            ← tabelas CUPOM, PEDIDO e ITEM_PEDIDO
│   ├── 01_transacoes.sql            ← Parte 1
│   ├── 02_transacao_procedure.sql   ← Parte 2 (sp_registrar_pedido)
│   ├── 03_evento.sql                ← evento agendado (para o backup ter um)
│   ├── 04_conferencia_backup.sql    ← compara o banco antes e depois do recovery
│   ├── backup_recovery.sh           ← Parte 3 (Linux / macOS / Git Bash)
│   └── backup_recovery.bat          ← Parte 3 (Windows)
└── backups/
    ├── ecommerce_backup.sql         ← backup só do e-commerce
    ├── bancos_completos_backup.sql  ← backup de ecommerce + universidade + company
    ├── conferencia_antes.txt        ← objetos e linhas antes do recovery
    └── conferencia_depois.txt       ← o mesmo depois do recovery (idêntico)
```

### Ordem de execução

O banco `ecommerce` vem do módulo anterior. Para montar tudo do zero:

```
../Tecnicas-Avancadas-em-Banco-de-Dados-com-MySQL/  (scripts na ordem do README do módulo)
scripts/00_preparacao.sql
scripts/01_transacoes.sql
scripts/02_transacao_procedure.sql
scripts/03_evento.sql
scripts/backup_recovery.sh   (ou .bat no Windows)
```

> Para recuperar tudo de uma vez, sem rodar script nenhum, basta restaurar [`backups/bancos_completos_backup.sql`](backups/bancos_completos_backup.sql) (veja a Parte 3).

---

## 1️⃣ Parte 1: Transações

```sql
SET autocommit = 0;   -- nada é gravado de verdade até um COMMIT
```

Com `autocommit = 1`, que é o padrão, cada comando é confirmado sozinho na hora. Desligado, os comandos se acumulam numa transação que termina em `COMMIT` (grava tudo) ou `ROLLBACK` (desfaz tudo). A configuração vale só para a sessão atual.

| Transação | Situação | Como termina | Resultado |
|---|---|---|---|
| T1 | Transferir 20 camisetas do CD Blumenau para o CD Curitiba: são dois comandos que precisam acontecer juntos | `COMMIT` | Blumenau 120 → 100, Curitiba 0 → 20. O total continua 120 |
| T2 | Promoção de 50% que deveria valer só para Vestuário, mas ficou sem o filtro e atingiu todos os 7 produtos | `ROLLBACK` | Todos os preços voltam ao original |
| T3 | Cadastro de produto com estoque inicial, com um lançamento errado depois do `SAVEPOINT` | `ROLLBACK TO SAVEPOINT` + `COMMIT` | Produto e estoque certo gravados; só o lançamento errado foi desfeito |

**Cuidados:**
- **DDL faz commit implícito.** `CREATE`, `ALTER`, `DROP` e `TRUNCATE` confirmam a transação aberta e não podem ser desfeitos. Por isso nunca aparecem no meio de uma transação.
- **Isolamento.** Até o `COMMIT`, só a própria sessão enxerga as mudanças. As outras conexões continuam vendo os dados antigos (nível padrão do InnoDB: `REPEATABLE READ`).

---

## 2️⃣ Parte 2: Transação dentro de procedure

```sql
CALL sp_registrar_pedido(p_id_cliente, p_id_produto, p_qtde, p_cupom);
```

A procedure registra uma venda inteira numa única transação:

```
START TRANSACTION
  ├─ valida cliente e produto
  ├─ 1. INSERT PEDIDO
  ├─ procura um CD com estoque suficiente (SELECT ... FOR UPDATE)
  ├─ 2. INSERT ITEM_PEDIDO
  ├─ 3. UPDATE ESTOQUE (baixa)
  ├─ SAVEPOINT sp_antes_cupom
  └─ 4. aplica o cupom (opcional)
COMMIT
```

### Verificação de erro: dois níveis de ROLLBACK

| Onde o erro acontece | Handler | Efeito |
|---|---|---|
| Passos 1 a 3: cliente ou produto inexistente, **estoque insuficiente**, qualquer erro do banco | `EXIT HANDLER` geral → `ROLLBACK` + `RESIGNAL` | **ROLLBACK TOTAL.** Não sobra pedido, item nem baixa de estoque. O erro original é repassado para quem chamou. |
| Passo 4: cupom **inexistente**, **vencido** ou **esgotado** | `EXIT HANDLER` do bloco do cupom → `ROLLBACK TO SAVEPOINT` | **ROLLBACK PARCIAL.** Desfaz só o cupom. A venda é confirmada sem desconto, e o motivo aparece no resumo. |

O handler do cupom é declarado **dentro** de um bloco `BEGIN ... END` próprio. Por isso ele tem prioridade sobre o handler geral para os erros que acontecem ali. A ideia é que um cupom ruim não faça o cliente perder a compra inteira.

No caso do cupom **esgotado**, quem recusa é o próprio banco: o `UPDATE` que soma um uso viola a `CHECK (USOS <= LIMITE_USOS)` (erro 3819), e o handler captura esse erro real.

### Resultados dos testes

| Chamada | Resultado |
|---|---|
| Ana, 2 camisetas, `BEMVINDO10` | ✅ Pedido 1: R$ 99,80 − R$ 9,98 = **R$ 89,82** |
| Loja Exemplo, 5 fones, sem cupom | ✅ Pedido 2: R$ 949,50 |
| Loja Exemplo, 3 mouses, `BLACKFRIDAY25` | 🟡 Pedido 3 confirmado **sem desconto**: "cupom vencido" |
| Ana, 1 garrafa, `VIP15` | 🟡 Pedido 4 confirmado **sem desconto**: "Check constraint 'CK_CUPOM_USOS' is violated" |
| Ana, 1 calça, `CUPOMFALSO` | 🟡 Pedido 5 confirmado **sem desconto**: "cupom inexistente" |
| Ana, **50 tênis** (só há 8) | ❌ "Estoque insuficiente em todos os CDs." Nenhum pedido criado; estoque continua 8 |
| Cliente 999 / produto 999 / quantidade 0 | ❌ Erro com a mensagem; nada gravado |

**Prova do ROLLBACK total:** no caso dos 50 tênis, o `INSERT` do pedido **chegou a acontecer** e foi desfeito. Dá para ver pelo `ID_PEDIDO`: a próxima venda recebe um número pulado, porque o `AUTO_INCREMENT` não volta no `ROLLBACK`. A linha em si não existe.

**Concorrência:** o `SELECT ... FOR UPDATE` no estoque trava a linha até o fim da transação. Se duas vendas da última unidade chegarem juntas, a segunda espera a primeira terminar e, aí, já encontra o estoque zerado.

---

## 3️⃣ Parte 3: Backup e recovery

### O que entra no backup

| Banco | Tabelas | Procedures | Triggers | Eventos | Views |
|---|:---:|:---:|:---:|:---:|:---:|
| `ecommerce` | 9 | `sp_produto`, `sp_registrar_pedido` | 3 | `evt_expurgo_clientes_excluidos` | – |
| `universidade` | 4 | `sp_aluno` | – | – | – |
| `company` | 6 | – | – | – | 6 |

O evento [`evt_expurgo_clientes_excluidos`](scripts/03_evento.sql) roda uma vez por mês e apaga os registros de contas excluídas há mais de 5 anos. Ele foi criado para o backup ter também esse tipo de objeto.

### Comandos

```bash
# Backup de um banco
mysqldump -u root -p --single-transaction --routines --events --triggers \
    --databases ecommerce --result-file=backups/ecommerce_backup.sql

# Backup de vários bancos num arquivo só
mysqldump -u root -p --single-transaction --routines --events --triggers \
    --databases ecommerce universidade company --result-file=backups/bancos_completos_backup.sql

# Recovery
mysql -u root -p -e "source backups/ecommerce_backup.sql"
```

| Opção | Por quê |
|---|---|
| `--routines` | Inclui procedures e functions. **Não vêm por padrão.** Sem essa opção, o backup volta sem `sp_registrar_pedido`. |
| `--events` | Inclui os eventos agendados. **Também não vêm por padrão.** |
| `--triggers` | Inclui as triggers. Já é o padrão; fica explícito. |
| `--single-transaction` | Tira uma "foto" consistente de todas as tabelas InnoDB **sem travar o banco**. A loja pode continuar vendendo durante o backup. |
| `--databases` | Grava `CREATE DATABASE` e `USE` no arquivo. A restauração recria o banco sozinha, sem precisar criá-lo antes. |
| `--result-file` | Grava o arquivo direto em UTF-8. No **Windows PowerShell 5.1**, o padrão do Windows 10/11, o redirecionamento `>` gera UTF-16, e o arquivo não pode ser restaurado. |

Para restaurar, `-e "source arquivo.sql"` funciona igual no bash, no cmd e no PowerShell. O `<` não existe no PowerShell.

### Teste de recovery realizado

Os scripts [`backup_recovery.sh`](scripts/backup_recovery.sh) e [`backup_recovery.bat`](scripts/backup_recovery.bat) fazem o ciclo completo: backup, conferência, `DROP DATABASE`, restauração e nova conferência. O `DROP` só acontece se a pessoa digitar `SIM`.

| Teste | Resultado |
|---|---|
| Apagar `ecommerce` e restaurar de `ecommerce_backup.sql` | ✅ [`conferencia_antes.txt`](backups/conferencia_antes.txt) e [`conferencia_depois.txt`](backups/conferencia_depois.txt) idênticos: 9 tabelas com as mesmas linhas, 2 procedures, 3 triggers e 1 evento |
| Apagar os 3 bancos e restaurar de `bancos_completos_backup.sql` | ✅ Tudo idêntico, incluindo as 6 views do `company` e a procedure do `universidade` |
| Usuários `gerente` e `employee` depois do recovery | ✅ Continuam com acesso às views (veja abaixo) |

### O que o mysqldump NÃO leva

- **Usuários e permissões.** Ficam no banco de sistema `mysql`, que não está no dump. Neste teste os usuários continuaram funcionando porque o banco foi restaurado no mesmo servidor, e o `GRANT` aponta para o nome da view. Num servidor novo, é preciso recriá-los com [`02_usuarios_permissoes.sql`](../Tecnicas-Avancadas-em-Banco-de-Dados-com-MySQL/Views-e-Permissoes/scripts/02_usuarios_permissoes.sql). Por isso os arquivos de backup não contêm nenhuma senha.
- **`DEFINER`.** Procedures, triggers, eventos e views são gravados com `DEFINER=root@localhost`. Se esse usuário não existir no servidor de destino, os objetos são criados, mas falham ao executar.
