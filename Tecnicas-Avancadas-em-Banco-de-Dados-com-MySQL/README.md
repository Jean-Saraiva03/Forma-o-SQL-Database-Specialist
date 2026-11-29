# 🧠 Técnicas Avançadas em Banco de Dados com MySQL

Desafios do módulo:

### Desafio 1: Índices e procedures

| Parte | Tema | Entregável |
|---|---|---|
| [Parte 1: Índices](Parte1-Indices) | Criar índices para as consultas do cenário **company**, só os que forem úteis | Queries das 3 perguntas, índices de cada tabela envolvida e o motivo do tipo escolhido |
| [Parte 2: Procedures](Parte2-Procedures) | Procedure que faz select, insert, update e delete conforme uma **variável de controle** | `sp_aluno` (universidade) e `sp_produto` (e-commerce), com as chamadas |

### Desafio 2: Views, permissões e triggers

| Parte | Tema | Entregável |
|---|---|---|
| [Parte 1: Views e permissões](Views-e-Permissoes) | Views para 5 perguntas do cenário **company** e acesso por perfil (gerente × employee) | 6 views, usuários e `GRANT`s, com o teste de acesso |
| [Parte 2: Triggers](Triggers-Ecommerce) | Gatilhos no **e-commerce** | `BEFORE DELETE` (guarda clientes excluídos) e `BEFORE UPDATE` (controle e histórico do salário base), mais um `BEFORE INSERT` para novos colaboradores |

**Tecnologia:** MySQL 8. Todos os scripts foram executados e testados no MariaDB 10.11, que é compatível.

### Ordem de execução

```
Parte1-Indices/scripts/01_company_schema_dados.sql
Parte1-Indices/scripts/02_indices_e_queries.sql
Parte2-Procedures/scripts/01_universidade.sql
Parte2-Procedures/scripts/02_ecommerce.sql
Views-e-Permissoes/scripts/01_views.sql
Views-e-Permissoes/scripts/02_usuarios_permissoes.sql   (como root)
Triggers-Ecommerce/scripts/01_triggers_ecommerce.sql
```

Os scripts dos bancos `company` e `ecommerce` são reaproveitados entre os desafios. Cada script seleciona o banco antes de criar qualquer objeto.
