# 👁️ Personalizando acessos com views (cenário Company)

Desafio: criar views para cinco perguntas sobre o banco **company** e definir quem pode ver cada uma, criando um usuário **gerente** e um usuário **employee** com permissões diferentes.

**Tecnologia:** MySQL 8 (scripts testados no MySQL 8.0.46 e no MariaDB 10.11)

---

## 📁 Estrutura

```
Views-e-Permissoes/
├── README.md
└── scripts/
    ├── 01_views.sql                ← criação das 6 views + consultas a elas
    └── 02_usuarios_permissoes.sql  ← usuários gerente e employee + GRANTs
```

**Pré-requisito:** o banco `company`, criado por [`Parte1-Indices/scripts/01_company_schema_dados.sql`](../Parte1-Indices/scripts/01_company_schema_dados.sql).
**Ordem:** `01_views.sql` e depois `02_usuarios_permissoes.sql`, este rodado como `root`.

---

## 🪟 Views

| View | Pergunta | Resultado com os dados de teste |
|---|---|---|
| `vw_empregados_por_depto_local` | Número de empregados por departamento e localidade | Research tem 5 em cada um dos seus 3 locais; Administration 4; Headquarters 1 |
| `vw_departamentos_gerentes` | Departamentos e seus gerentes | Research → Franklin Wong; Administration → Jennifer Wallace; Headquarters → James Borg |
| `vw_projetos_mais_empregados` | Projetos com maior número de empregados | 1º Newbenefits (4); depois 4 projetos empatados com 3 |
| `vw_projetos_departamentos_gerentes` | Projetos, departamentos e gerentes | 6 projetos, cada um com o seu departamento e gerente |
| `vw_empregados_dependentes_gerentes` | Empregados com dependentes, e se são gerentes | Franklin Wong (3, gerente), Jennifer Wallace (1, gerente), John Smith (3, não gerente) |
| `vw_empregados_projetos` *(extra)* | Quem trabalha em qual projeto | Versão "pública", sem salário, SSN, departamento nem gerente |

### Detalhes de implementação

- **Empregados por localidade.** O empregado pertence ao **departamento**, não a um local. Por isso, um departamento com 3 locais aparece 3 vezes com o mesmo total. A contagem é feita numa subconsulta **antes** de juntar com os locais. Se a junção viesse primeiro, cada empregado seria contado uma vez para cada local.
- **Ranking de projetos.** `ORDER BY` dentro de uma view não garante a ordem quando a view é usada em outra consulta. A coluna `posicao`, feita com `RANK()`, guarda o ranking na própria view: `WHERE posicao = 1` traz o projeto com mais gente, mesmo se houver empate.
- **`CREATE OR REPLACE VIEW`** permite rodar o script de novo sem precisar apagar as views antes.

---

## 🔐 Usuários e permissões

| Objeto | `gerente` | `employee` |
|---|:---:|:---:|
| Tabela `employee` | ✅ SELECT | ❌ |
| Tabela `department` | ✅ SELECT | ❌ |
| Demais tabelas (`project`, `works_on`, …) | ❌ | ❌ |
| `vw_empregados_por_depto_local` | ✅ | ❌ |
| `vw_departamentos_gerentes` | ✅ | ❌ |
| `vw_projetos_mais_empregados` | ✅ | ✅ |
| `vw_projetos_departamentos_gerentes` | ✅ | ❌ |
| `vw_empregados_dependentes_gerentes` | ✅ | ❌ |
| `vw_empregados_projetos` | ✅ | ✅ |
| INSERT / UPDATE / DELETE | ❌ | ❌ |

```sql
CREATE USER 'gerente'@'localhost'  IDENTIFIED BY 'Gerente@2026';
CREATE USER 'employee'@'localhost' IDENTIFIED BY 'Employee@2026';

GRANT SELECT ON company.employee                     TO 'gerente'@'localhost';
GRANT SELECT ON company.department                   TO 'gerente'@'localhost';
GRANT SELECT ON company.vw_departamentos_gerentes    TO 'gerente'@'localhost';
-- ... (todas as views para o gerente)

GRANT SELECT ON company.vw_projetos_mais_empregados  TO 'employee'@'localhost';
GRANT SELECT ON company.vw_empregados_projetos       TO 'employee'@'localhost';
```

> ⚠️ As senhas do script são de exemplo. Troque antes de usar.

### Decisões

- **O employee não vê departamentos nem gerentes**, como pede o enunciado. Por isso ficam de fora as views 1, 2, 4 e 5, e também as tabelas: `employee` tem salário e SSN de todo mundo. Para ele sobram as views de projeto.
- **As permissões são dadas objeto por objeto, e não com `company.*`.** Assim, uma tabela ou view criada no futuro não fica liberada sem ninguém perceber. É o princípio do **menor privilégio**.
- **Só `SELECT`.** Os dois perfis consultam, mas nenhum altera dados.

### Como o employee lê uma view sem poder ler a tabela?

Por padrão, a view é criada com `SQL SECURITY DEFINER`: ela executa com as permissões de **quem a criou** (o root), e não de quem consulta. Quem consulta só precisa de `SELECT` **na view**. As tabelas por trás continuam fechadas. É isso que transforma a view numa ferramenta de controle de acesso: ela expõe só as colunas e linhas escolhidas.

### Teste feito

Os dois usuários foram testados conectando com a senha de cada um:

| Usuário | Comando | Resultado |
|---|---|---|
| employee | `SELECT * FROM vw_projetos_mais_empregados` | ✅ retorna os projetos |
| employee | `SELECT * FROM vw_departamentos_gerentes` | ❌ `ERROR 1142: SELECT command denied` |
| employee | `SELECT * FROM employee` | ❌ `ERROR 1142` |
| gerente | `SELECT * FROM vw_departamentos_gerentes` | ✅ |
| gerente | `SELECT Fname, Salary FROM employee` | ✅ |
| gerente | `SELECT * FROM project` | ❌ `ERROR 1142` |
| gerente | `UPDATE employee SET Salary = ...` | ❌ `ERROR 1142: UPDATE command denied` |
