# ⚡ Parte 1: Criando índices em banco de dados (cenário Company)

Desafio: responder três perguntas sobre o banco **company** e criar **só os índices que essas consultas realmente usam**, justificando o tipo e o motivo de cada um.

**Tecnologia:** MySQL 8 (scripts testados também no MariaDB 10.11)

---

## 📌 Descrição do projeto

O banco `company` é o cenário clássico do livro de Elmasri & Navathe: uma empresa com **empregados**, **departamentos**, **locais** de cada departamento, **projetos**, horas trabalhadas por projeto e **dependentes**.

A ideia do projeto é mostrar o raciocínio por trás de um índice:

1. começar pelas **perguntas** que o negócio faz ao banco;
2. ver quais colunas essas consultas usam em `JOIN`, `WHERE`, `GROUP BY` e `ORDER BY`;
3. conferir **o que já está indexado**, porque PK, UNIQUE e FK já criam índices;
4. criar só o que falta, e confirmar com `EXPLAIN` que o índice é usado.

```
Parte1-Indices/
├── README.md
└── scripts/
    ├── 01_company_schema_dados.sql   ← cria o banco, as tabelas, os dados e as FKs
    └── 02_indices_e_queries.sql      ← índices (com o motivo de cada um), queries e EXPLAIN
```

**Para executar:** rode `01_company_schema_dados.sql` e depois `02_indices_e_queries.sql`. O primeiro apaga e recria o banco, então pode ser rodado quantas vezes quiser.

---

## ❓ Perguntas e queries

| # | Pergunta | Resultado com os dados de teste |
|---|---|---|
| P1 | Qual o departamento com maior número de pessoas? | Research, com 5 empregados |
| P2 | Quais são os departamentos por cidade? | Houston: Headquarters e Research · Bellaire e Sugarland: Research · Stafford: Administration |
| P3 | Relação de empregados por departamento | 10 empregados, agrupados por departamento e em ordem de sobrenome |

Na P1, a comparação é feita com `HAVING COUNT(*) = (SELECT MAX(...))` em vez de `ORDER BY ... LIMIT 1`. Assim, se dois departamentos empatarem, os dois aparecem.

---

## 🗂️ Índices criados

### Critérios

O desafio pede dois critérios. Neste cenário, os dois apontam para as mesmas colunas:

- **Dados mais acessados:** `employee.Dno` liga o empregado ao departamento e aparece nas perguntas P1 e P3. `dept_locations.Dlocation` é o filtro e o agrupamento da P2.
- **Dados mais relevantes no contexto:** as três perguntas giram em torno de "quem está em qual departamento" e "qual departamento está em qual cidade".

### O que já existia antes de criar qualquer índice

Um índice novo só faz sentido se não houver outro que já faça o mesmo trabalho. Antes de criar qualquer um, o banco já tinha:

| Origem | Índices |
|---|---|
| Chaves primárias | `employee(Ssn)`, `department(Dnumber)`, `dept_locations(Dnumber, Dlocation)`, … |
| UNIQUE | `department(Dname)`, `project(Pname)` |
| **Criados sozinhos pelo InnoDB para as FKs** | `employee(Dno)`, `employee(Super_ssn)`, `project(Dnum)`, `works_on(Pno)`, `department(Mgr_ssn)` |

Esse último grupo costuma passar despercebido: **no InnoDB, toda FK precisa de um índice**. Se a coluna não tiver um, o MySQL cria um automaticamente, com o nome da constraint. A primeira consulta do script `02` lista tudo isso.

### Índice 1: `idx_employee_dept_nome` em `employee (Dno, Lname, Fname)`

| | |
|---|---|
| **Tipo** | B-TREE composto |
| **Atende** | P1 e P3 |
| **Comando** | `CREATE INDEX idx_employee_dept_nome ON employee (Dno, Lname, Fname);` |

- **`Dno` vem primeiro** porque é por ele que as duas consultas buscam e agrupam.
- **`Lname, Fname` vêm em seguida** para que, dentro de cada departamento, os empregados já estejam em ordem alfabética, que é como a P3 os apresenta.
- **Índice de cobertura na P1:** todo índice secundário do InnoDB já carrega a PK (`Ssn`). Contar empregados por departamento é feito lendo **só o índice**, sem abrir a tabela. O `EXPLAIN` mostra `Using index`.
- **Substitui o índice automático da FK.** O índice simples em `Dno` ficou redundante, porque o composto também começa por `Dno` (regra do prefixo à esquerda). O próprio InnoDB percebe isso e **apaga o índice automático sozinho**. O script confirma com uma consulta. O resultado é um índice a mais, e não dois.

### Índice 2: `idx_dept_locations_cidade` em `dept_locations (Dlocation, Dnumber)`

| | |
|---|---|
| **Tipo** | B-TREE composto |
| **Atende** | P2 |
| **Comando** | `ALTER TABLE dept_locations ADD INDEX idx_dept_locations_cidade (Dlocation, Dnumber);` |

- A PK `(Dnumber, Dlocation)` responde bem "onde fica o departamento 5?", mas **não ajuda** em "quais departamentos estão em Houston?": a cidade é a **segunda** coluna, e um B-tree só é aproveitado a partir da primeira.
- Com a ordem invertida, a busca por cidade vira uma consulta direta ao índice, que já sai agrupada e ordenada por cidade.
- O índice contém as duas colunas da tabela, então a consulta nem lê a tabela. No `EXPLAIN`: `ref` com `Using index`.

### Por que B-TREE e não HASH

O enunciado mostra `USING HASH` como exemplo, mas ele não foi usado aqui:

- **Um índice hash só serve para igualdade exata da chave inteira** (`=`). Ele não ajuda a ordenar (P3), não ajuda em faixas (`<`, `BETWEEN`, `LIKE 'abc%'`) e não pode ser usado por prefixo (só `Dno`, num índice de `Dno, Lname, Fname`).
- **O InnoDB, motor padrão do MySQL, não tem índice hash definido pelo usuário.** O `USING HASH` é aceito na sintaxe, mas ignorado, e o índice criado é B-TREE do mesmo jeito. Hash de verdade só existe no motor `MEMORY`, que perde os dados quando o servidor reinicia.
- Para buscas muito repetidas, o InnoDB já monta sozinho, em memória, o **Adaptive Hash Index**.

### O que ficou de fora de propósito

| Candidato | Motivo para não criar |
|---|---|
| `department(Dnumber)` | Já é PK. Todas as junções usam a PK. |
| `department(Dname)` | Já tem índice UNIQUE. |
| `Salary`, `Bdate`, `Address` | Nenhuma pergunta filtra ou ordena por essas colunas. |
| `Sex` | Só dois valores possíveis. O índice descartaria pouca coisa, e o otimizador prefere ler a tabela. |

Cada índice extra deixa `INSERT`, `UPDATE` e `DELETE` mais lentos e ocupa espaço. Índice "por garantia" é custo sem retorno.

---

## 🔍 Conferindo com `EXPLAIN`

Resultado no MariaDB 10.11, depois de criar os índices:

| Consulta | `key` usada | `Extra` |
|---|---|---|
| Contagem por departamento (P1) | `idx_employee_dept_nome` | `Using index` |
| Departamentos de uma cidade (P2) | `idx_dept_locations_cidade` | `Using where; Using index` |
| Empregados por departamento (P3) | `idx_employee_dept_nome` | acesso `ref` por `Dno`: só as linhas do departamento são lidas |

> Com poucas linhas, o otimizador às vezes prefere ler a tabela inteira mesmo havendo índice, porque fica mais barato. O ganho de um índice aparece de verdade quando a tabela cresce.
