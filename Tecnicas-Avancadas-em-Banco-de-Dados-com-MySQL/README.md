# 🧠 Técnicas Avançadas em Banco de Dados com MySQL

Desafio do módulo, em duas partes:

| Parte | Tema | Entregável |
|---|---|---|
| [Parte 1: Índices](Parte1-Indices) | Criar índices para as consultas do cenário **company**, só os que forem úteis | Queries das 3 perguntas, índices de cada tabela envolvida e o motivo do tipo escolhido |
| [Parte 2: Procedures](Parte2-Procedures) | Procedure que faz select, insert, update e delete conforme uma **variável de controle** | `sp_aluno` (universidade) e `sp_produto` (e-commerce), com as chamadas |

**Tecnologia:** MySQL 8. Todos os scripts foram executados e testados no MariaDB 10.11, que é compatível.

### Ordem de execução

```
Parte1-Indices/scripts/01_company_schema_dados.sql
Parte1-Indices/scripts/02_indices_e_queries.sql
Parte2-Procedures/scripts/01_universidade.sql
Parte2-Procedures/scripts/02_ecommerce.sql
```

Cada script cria o próprio banco (`company`, `universidade`, `ecommerce`) e já seleciona o banco antes de criar qualquer objeto.
