# ⚡ Criando gatilhos (triggers) para o cenário de e-commerce

Desafio: criar triggers no banco do e-commerce para **guardar os dados de clientes que excluem a conta** (`BEFORE DELETE`) e para **controlar a atualização do salário base dos colaboradores** (`BEFORE UPDATE`), incluindo a entrada de novos colaboradores.

**Tecnologia:** MySQL 8 (script testado no MySQL 8.0.46 e no MariaDB 10.11)

---

## 📁 Estrutura

```
Triggers-Ecommerce/
├── README.md
└── scripts/
    └── 01_triggers_ecommerce.sql   ← tabelas, triggers, dados e testes
```

O script usa o banco `ecommerce` da [Parte 2 (procedures)](../Parte2-Procedures) e cria o banco se ele ainda não existir. As tabelas usam `IF NOT EXISTS` e os dados só entram em tabela vazia, então o script pode ser rodado de novo sem perder nada. Rodar de novo repete os `UPDATE`s de teste: os atendentes ganham mais 5% e o histórico cresce.

---

## 🗃️ Tabelas envolvidas

| Tabela | Papel |
|---|---|
| `CLIENTE` | Clientes da loja, PF ou PJ, com a mesma regra do projeto em SQL Server |
| `CLIENTE_EXCLUIDO` | Cópia das contas apagadas, com data, motivo e quem excluiu |
| `COLABORADOR` | Funcionários da loja, com cargo e salário base |
| `HISTORICO_SALARIO` | Uma linha para cada mudança de salário base |

---

## 🔫 Triggers

### Remoção: `trg_cliente_before_delete` (BEFORE DELETE em `CLIENTE`)

Quando um cliente exclui a conta, a linha inteira (`OLD`) é copiada para `CLIENTE_EXCLUIDO` **antes** de ser apagada, com `NOW()` e `CURRENT_USER()`. O histórico do cliente é preservado mesmo depois da exclusão.

**Motivo da exclusão:** uma trigger não recebe parâmetros. A aplicação define uma variável de sessão antes do `DELETE`, e a trigger a lê. Sem a variável, o motivo fica "Não informado".

```sql
SET @motivo_exclusao = 'Solicitação do cliente pelo app';
DELETE FROM CLIENTE WHERE EMAIL = 'carla.mendes@email.com';
SET @motivo_exclusao = NULL;
```

**Por que BEFORE e não AFTER?** Nos dois casos `OLD` existe. Mas com `BEFORE`, se a cópia falhar, o `DELETE` nem acontece: não há como apagar um cliente sem deixar o registro.

### Atualização: `trg_colaborador_before_update` (BEFORE UPDATE em `COLABORADOR`)

Só age quando o `SALARIO_BASE` muda. Mudanças de cargo ou nome passam direto.

| Situação | O que acontece |
|---|---|
| Salário novo **menor** que o atual | ❌ Bloqueado: "Redução do salário base não é permitida." |
| Aumento **acima de 50%** de uma vez | ❌ Bloqueado, para pegar erro de digitação (25200 no lugar de 2520) |
| Aumento válido | ✅ Grava e registra em `HISTORICO_SALARIO` o valor anterior, o novo, o percentual, a data e o usuário |

Num `UPDATE` que atinge várias linhas, como um reajuste por cargo, a trigger roda **uma vez por linha** (`FOR EACH ROW`), e cada colaborador ganha o seu registro no histórico.

### Inserção: `trg_colaborador_before_insert` (BEFORE INSERT em `COLABORADOR`)

Complementa o item "inserção de novos colaboradores". Ela prepara os dados **antes** de gravar:

- tira espaços sobrando do nome (`'  Vinícius Rocha  '` vira `'Vinícius Rocha'`);
- sem data de admissão, assume a data de hoje;
- recusa salário zerado ou negativo.

O histórico de salário não é gravado nesta trigger porque, num `BEFORE INSERT`, o `AUTO_INCREMENT` ainda não gerou o ID do colaborador.

---

## ✅ Resultado dos testes

| Teste | Resultado |
|---|---|
| Inserir colaborador com espaços no nome e sem data | Nome limpo, admissão = data de hoje |
| Excluir Carla com motivo e Bruno sem motivo | Os dois ficam em `CLIENTE_EXCLUIDO`; Bruno com "Não informado" |
| Reajuste de 5% para os atendentes | 2 linhas no histórico (2400 → 2520, 5%) |
| Promoção da Patrícia (cargo + salário) | 1 linha no histórico (2600 → 3200, 23,08%) |
| Mudar só o cargo do Vinícius | Nenhuma linha no histórico |
| Reduzir salário / multiplicar por 10 / salário zero | Os três recusados com a mensagem da trigger |

---

## 💡 Conceitos

| Conceito | Resumo |
|---|---|
| `OLD` / `NEW` | Valores da linha antes e depois da operação. O `DELETE` só tem `OLD`, o `INSERT` só tem `NEW`, o `UPDATE` tem os dois. |
| `BEFORE` | Roda antes da gravação: pode alterar `NEW` ou cancelar a operação com `SIGNAL`. |
| `AFTER` | Roda depois: serve para reagir, como atualizar outra tabela, mas não muda mais a linha. |
| `FOR EACH ROW` | No MySQL, toda trigger é por linha: um comando que afeta 10 linhas dispara 10 vezes. |
| Atomicidade | A trigger faz parte da mesma instrução que a disparou. Se ela falhar, a instrução inteira é desfeita (InnoDB). |
