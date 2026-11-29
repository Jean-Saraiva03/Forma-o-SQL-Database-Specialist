# ⚙️ Parte 2: Procedures para manipulação de dados

Desafio: criar uma procedure que **consulta, insere, atualiza e remove** dados, escolhendo a ação a partir de uma **variável de controle** e usando estruturas condicionais. Uma procedure foi feita para o cenário de **universidade** e outra para o de **e-commerce**.

**Tecnologia:** MySQL 8 (scripts testados no MySQL 8.0.46 e no MariaDB 10.11)

---

## 📁 Estrutura

```
Parte2-Procedures/
├── README.md
└── scripts/
    ├── 01_universidade.sql   ← banco universidade + procedure sp_aluno + chamadas
    └── 02_ecommerce.sql      ← tabelas do e-commerce em MySQL + procedure sp_produto + chamadas
```

Cada script é independente. Ele **seleciona o banco (`USE`) antes de criar a procedure**, como pede o enunciado, cria a procedure e termina com as chamadas de exemplo e as chamadas que devem dar erro, comentadas.

---

## 🎛️ Variável de controle

As duas procedures seguem o mesmo padrão no primeiro parâmetro, `p_acao`:

| `p_acao` | Ação | Observação |
|---|---|---|
| `1` | **SELECT** | Com o id, traz um registro. Com `NULL`, traz todos. |
| `2` | **INSERT** | Valida os campos obrigatórios antes de inserir. Retorna o id gerado. |
| `3` | **UPDATE** | Só altera os campos enviados. Um parâmetro `NULL` mantém o valor atual (`COALESCE`). |
| `4` | **DELETE** | Remove o registro, respeitando as regras de cada cenário. |
| outro | erro | `SIGNAL` com a mensagem "Ação inválida". |

---

## 🎓 Universidade: `sp_aluno`

```sql
CALL sp_aluno(p_acao, p_id_aluno, p_nome, p_email, p_data_ingresso, p_id_curso);
```

- **Esquema:** `curso`, `aluno`, `disciplina` e `matricula`.
- **Estrutura condicional:** `CASE p_acao WHEN 1 ... WHEN 4 ... ELSE ... END CASE`.
- **INSERT:** sem data de ingresso, assume a data de hoje.
- **DELETE:** as matrículas do aluno saem junto, por causa do `ON DELETE CASCADE` da FK.

```sql
CALL sp_aluno(1, NULL, NULL, NULL, NULL, NULL);                                  -- lista todos
CALL sp_aluno(2, NULL, 'Fábio Teixeira', 'fabio.teixeira@uni.edu', NULL, 2);     -- insere
CALL sp_aluno(3, 3, NULL, NULL, NULL, 2);                                        -- muda só o curso
CALL sp_aluno(4, 4, NULL, NULL, NULL, NULL);                                     -- remove
```

## 🛒 E-commerce: `sp_produto`

```sql
CALL sp_produto(p_acao, p_id_produto, p_descricao, p_categoria, p_valor);
```

- **Esquema:** as tabelas `PRODUTO` e `ESTOQUE` do [projeto de e-commerce](../../Explorando-a-Linguagem-de-Consulta-a-Banco-de-Dados-SQL/Ecommerce), trazidas do SQL Server para MySQL com os mesmos dados. Elas são criadas com `IF NOT EXISTS`, então um banco que já exista não é apagado.
- **Estrutura condicional:** `IF ... ELSEIF ... ELSE ... END IF`. A universidade usa `CASE`; aqui fica o outro formato.
- **SELECT:** já traz o estoque total de cada produto, somando todos os centros de distribuição.
- **Validação:** valor negativo é recusado tanto no insert quanto no update.
- **DELETE com regra de negócio:** um produto com unidades em estoque **não pode** ser removido. Se o estoque estiver zerado, as linhas de `ESTOQUE` e o produto são apagados **na mesma transação**. Um `EXIT HANDLER` faz `ROLLBACK` se algo falhar no meio.

```sql
CALL sp_produto(1, NULL, NULL, NULL, NULL);                          -- lista com estoque
CALL sp_produto(2, NULL, 'Mochila Executiva', 'Acessórios', 219.90); -- insere
CALL sp_produto(3, 5, NULL, NULL, 84.90);                            -- reajusta só o preço
CALL sp_produto(4, 7, NULL, NULL, NULL);                             -- ERRO: Luminária tem 30 em estoque
```

---

## 💡 Conceitos usados

| Conceito | Para que serve aqui |
|---|---|
| `DELIMITER $$` | O corpo da procedure tem vários `;`. Trocar o delimitador evita que o cliente encerre o `CREATE PROCEDURE` no primeiro `;`. |
| `SIGNAL SQLSTATE '45000'` | Interrompe a procedure com uma mensagem própria. O SQLSTATE `45000` é o reservado para erros definidos pelo usuário. |
| `COALESCE(p_campo, campo)` | No UPDATE, usa o valor novo se ele foi enviado e mantém o atual se veio `NULL`. |
| `LAST_INSERT_ID()` | Devolve o id gerado pelo `AUTO_INCREMENT` no insert. |
| `DECLARE EXIT HANDLER FOR SQLEXCEPTION` + `RESIGNAL` | Se der erro, desfaz a transação (`ROLLBACK`) e repassa o erro original para quem chamou. |
