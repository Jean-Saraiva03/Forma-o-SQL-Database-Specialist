# 🔧 Projeto Lógico de Banco de Dados: Oficina Mecânica

Desafio de projeto: a partir do esquema conceitual da oficina, criado no módulo de modelagem com o modelo ER, construir o esquema lógico e implementá-lo em SQL. A entrega cobre esquema, dados de teste e consultas.

**Tecnologia:** Microsoft SQL Server (T-SQL)

---

## 📁 Estrutura do repositório

```
Oficina/
├── README.md                              ← este arquivo
├── diagrama/
│   └── DER_oficina_conceitual.drawio      ← modelo conceitual de partida (draw.io)
└── scripts/
    ├── 01_schema.sql                      ← criação do banco, tabelas, constraints e view (DDL)
    ├── 02_dados.sql                       ← dados para teste (DML) + testes de constraints
    └── 03_queries.sql                     ← 20 consultas, cada uma respondendo a uma pergunta
```

> O `.drawio` é o modelo conceitual **antes** dos ajustes. O modelo lógico final está no [diagrama abaixo](#-modelo-lógico).

---

## 📌 Descrição do projeto lógico

O banco controla a operação de uma oficina mecânica:

- o **cliente** leva um dos seus **veículos** para conserto ou revisão;
- uma **equipe de mecânicos** avalia o carro e abre uma **ordem de serviço (OS)**;
- a OS lista os **serviços** de mão de obra, com preços tirados de uma tabela de referência, e as **peças** usadas;
- o cliente **autoriza** a OS, a equipe executa e a OS é **concluída**, ou então **cancelada** se o cliente não aprovar o orçamento.

O valor de uma OS é a soma da mão de obra com as peças. Esse valor **não é armazenado**: ele é calculado sempre que alguém consulta.

São **10 tabelas** e **1 view**:

| Grupo | Tabelas | Papel |
|---|---|---|
| Entidades principais | `CLIENTE`, `MECANICO`, `EQUIPE`, `SERVICOS`, `PECA_CONSERTO` | Cadastros que não dependem de nenhuma outra tabela. |
| Entidades dependentes | `VEICULOS`, `ORDEM_SERVICO` | Só existem ligadas a outra entidade: o veículo pertence a um cliente, e a OS é de um veículo e de uma equipe. |
| Associativas (N:N) | `EQUIPE_MECANICO`, `SERVICOS_APLICADOS`, `ORDEM_PECAS` | Resolvem relacionamentos muitos-para-muitos. |
| View | `VW_VALOR_OS` | Calcula mão de obra, peças e valor total de cada OS. |

### Fluxo de status da OS

```
AGUARDANDO_AUTORIZACAO ──► AUTORIZADA ──► EM_EXECUCAO ──► CONCLUIDA
          │
          └──► CANCELADA (cliente não aprovou o orçamento)
```

---

## 🔧 Ajustes em relação ao DER conceitual

| # | Ajuste | Motivo |
|---|---|---|
| 1 | `VEICULOS` ganhou a FK `ID_CLIENTE` e o campo `PLACA` (único) | O DER tinha a linha 1:N cliente → veículo, mas não a coluna que a implementa. A placa é o jeito real de identificar o carro. |
| 2 | `ORDEM_SERVICO` ganhou a FK `ID_VEICULO`, e a relação passou de **1:1 para 1:N** | O mesmo carro volta à oficina várias vezes. Com 1:1, ele só poderia ter uma OS na vida. |
| 3 | `VALOR` saiu de `ORDEM_SERVICO` e virou atributo **derivado** | Guardar o total junto com os itens cria duas fontes da mesma informação. Basta alguém lançar uma peça e esquecer de atualizar o total para elas divergirem. |
| 4 | `DT_CONCLUSAO` foi separada em `DT_PREVISTA` e `DT_CONCLUSAO` | Assim dá para comparar o prazo prometido ao cliente com a data em que a OS terminou de verdade e medir atrasos. |
| 5 | `SERVICOS_APLICADOS.VALOR_COBRADO` e `ORDEM_PECAS.VALOR_UNITARIO` | Guardam o preço **praticado naquela OS**. Se a tabela de preços for reajustada, as OS antigas não mudam de valor (veja a Q16). |
| 6 | `PECA_CONSERTO` ganhou `DESCRICAO` | O DER só tinha modelo e valor, sem dizer qual era a peça. |
| 7 | `ID_SERVICOS` passou a se chamar `ID_SERVICO` | No DER, a PK se chamava `ID_SERVICOS` e a FK que aponta para ela, `ID_SERVICO`. Agora as duas têm o mesmo nome. |

### Por que o valor da OS não é somado num JOIN só

Uma OS tem vários serviços **e** várias peças. Se as duas tabelas forem ligadas à OS na mesma consulta, cada serviço aparece repetido uma vez para cada peça, e a soma sai multiplicada. A OS 2, por exemplo, tem 2 serviços e 1 linha de peça. Num JOIN único, a peça seria contada duas vezes.

A solução, usada na view `VW_VALOR_OS` e na Q05, é **somar cada parte numa subconsulta separada** e só depois juntar o resultado à OS:

```sql
LEFT JOIN (SELECT OS_ID, SUM(VALOR_COBRADO) AS MAO_DE_OBRA
           FROM SERVICOS_APLICADOS GROUP BY OS_ID) S ON S.OS_ID = OS.OS_ID
LEFT JOIN (SELECT OS_ID, SUM(QTDE * VALOR_UNITARIO) AS PECAS
           FROM ORDEM_PECAS GROUP BY OS_ID)        P ON P.OS_ID = OS.OS_ID
```

---

## 🗺️ Modelo lógico

O diagrama abaixo aparece desenhado automaticamente aqui no GitHub.

```mermaid
erDiagram
    CLIENTE ||--o{ VEICULOS : "possui"
    VEICULOS ||--o{ ORDEM_SERVICO : "recebe"
    EQUIPE ||--o{ ORDEM_SERVICO : "executa"
    EQUIPE ||--o{ EQUIPE_MECANICO : "tem"
    MECANICO ||--o{ EQUIPE_MECANICO : "participa de"
    ORDEM_SERVICO ||--o{ SERVICOS_APLICADOS : "lista"
    SERVICOS ||--o{ SERVICOS_APLICADOS : "é aplicado em"
    ORDEM_SERVICO ||--o{ ORDEM_PECAS : "usa"
    PECA_CONSERTO ||--o{ ORDEM_PECAS : "é usada em"

    CLIENTE {
        int ID_CLIENTE PK
        varchar NOME
        char CPF UK
        varchar TELEFONE
        varchar ENDERECO
    }
    VEICULOS {
        int ID_VEICULO PK
        int ID_CLIENTE FK
        char PLACA UK
        varchar MODELO
        varchar COR
        smallint ANO
        varchar DEFEITO
    }
    MECANICO {
        int ID_MECANICO PK
        varchar NOME
        varchar ENDERECO
        varchar ESPECIALIDADE
    }
    EQUIPE {
        int ID_EQUIPE PK
        varchar NOME_EQUIPE UK
    }
    EQUIPE_MECANICO {
        int ID_EQUIPE_MEC PK
        int ID_MECANICO FK
        int ID_EQUIPE FK
    }
    ORDEM_SERVICO {
        int OS_ID PK
        int ID_VEICULO FK
        int ID_EQUIPE FK
        date DT_EMISSAO
        date DT_PREVISTA
        date DT_CONCLUSAO
        varchar STATUS
    }
    SERVICOS {
        int ID_SERVICO PK
        varchar TIPO "CONSERTO ou REVISAO"
        varchar DESCRICAO
        decimal VALOR
    }
    SERVICOS_APLICADOS {
        int ID_SERV_APLIC PK
        int ID_SERVICO FK
        int OS_ID FK
        decimal VALOR_COBRADO
    }
    PECA_CONSERTO {
        int ID_PECA PK
        varchar DESCRICAO
        varchar MODELO
        decimal VALOR
    }
    ORDEM_PECAS {
        int UniqueID PK
        int ID_PECA FK
        int OS_ID FK
        int QTDE
        decimal VALOR_UNITARIO
    }
```

### Relacionamentos

| Relacionamento | Cardinalidade | Implementação |
|---|---|---|
| Cliente → Veículos | 1:N | FK `VEICULOS.ID_CLIENTE` |
| Veículo → Ordens de serviço | 1:N | FK `ORDEM_SERVICO.ID_VEICULO` |
| Equipe → Ordens de serviço | 1:N | FK `ORDEM_SERVICO.ID_EQUIPE` |
| Mecânico ↔ Equipe | N:N | `EQUIPE_MECANICO` |
| OS ↔ Serviços | N:N | `SERVICOS_APLICADOS` |
| OS ↔ Peças | N:N | `ORDEM_PECAS` |

---

## 🔒 Constraints

| Constraint | Regra |
|---|---|
| `UQ_CLIENTE_CPF`, `UQ_VEICULOS_PLACA`, `UQ_EQUIPE_NOME` | Não há CPF, placa ou nome de equipe repetidos. |
| `CK_OS_STATUS` | O status só aceita os 5 valores do fluxo. |
| `CK_OS_CONCLUSAO` | Toda OS `CONCLUIDA` tem data de conclusão, e só ela tem. |
| `CK_OS_DATAS` | Conclusão e prazo não podem ser anteriores à emissão. |
| `CK_SERVICOS_TIPO` | Serviço é `CONSERTO` ou `REVISAO`. |
| `UQ_EM_PAR`, `UQ_SA_PAR`, `UQ_OP_PAR` | Nas tabelas associativas, o mesmo par não se repete: mecânico na mesma equipe, serviço na mesma OS, peça na mesma OS. Para mais unidades, aumenta-se a `QTDE`. |
| `CK_OP_QTDE` e checks de valor | Quantidade maior que zero e valores não negativos. |

O fim do [`02_dados.sql`](scripts/02_dados.sql) traz inserts comentados que **devem falhar**, um para cada constraint. Eles servem para testar as regras.

---

## ▶️ Como executar

1. Abra o **SQL Server Management Studio (SSMS)** ou o **Azure Data Studio**.
2. Execute os scripts **nesta ordem**:
   1. `01_schema.sql`: cria o banco `OFICINA`, as tabelas e a view. Pode ser rodado de novo, porque apaga e recria as tabelas.
   2. `02_dados.sql`: insere os dados de teste.
   3. `03_queries.sql`: roda as consultas. Para rodar só uma, selecione o trecho e aperte **F5**.

> Requer SQL Server **2017 ou superior**: `STRING_AGG` precisa da versão 2017, e `CREATE OR ALTER` da 2016 SP1.
> O `GO` não é comando SQL, e sim um separador de lotes do SSMS.

### Dados de teste

| Tabela | Registros | Casos especiais criados de propósito |
|---|---|---|
| CLIENTE | 6 | **Fernanda** tem carro cadastrado, mas nenhuma OS |
| VEICULOS | 8 | **Ana** tem dois carros, e o Onix dela voltou à oficina |
| MECANICO / EQUIPE | 7 / 3 | **Carlos** e **Lucas** estão em duas equipes; **Tiago** não está em nenhuma |
| ORDEM_SERVICO | 10 | 5 concluídas (2 **com atraso**), 1 **cancelada**, 1 **em execução com prazo vencido**, 1 **sem nenhum item orçado** |
| SERVICOS / PECA_CONSERTO | 9 / 9 | Retífica de motor e jogo de velas **nunca usados** |
| ORDEM_PECAS | 10 itens | A bateria foi cobrada a **R$ 499,00** na OS 3; hoje custa R$ 520,00 |

---

## 🔍 Perguntas respondidas pelas queries

Todas as queries estão em [`scripts/03_queries.sql`](scripts/03_queries.sql).

**Cobertura das cláusulas exigidas:**

| Cláusula exigida | Queries |
|---|---|
| Recuperações simples com `SELECT` | Q01, Q02 |
| Filtros com `WHERE` | Q02, Q03, Q07, Q08, Q09, Q12 a Q20 |
| Expressões para **atributos derivados** | Q04, Q05, Q07, Q08, Q09, Q13, Q15, Q16, Q18 |
| Ordenação com `ORDER BY` | Q03 a Q10, Q13, Q14, Q15, Q17, Q19 |
| Filtros em grupos com `HAVING` | Q07, Q11, Q14 |
| **Junções** entre tabelas | Q05 a Q20 |

**Lista de perguntas e resultados esperados** (com os dados de teste e hoje = 29/11/2026):

| # | Pergunta | Resultado esperado |
|---|---|---|
| Q01 | Qual a tabela de preços de mão de obra? | 9 serviços |
| Q02 | Quais veículos Onix estão cadastrados? | 2: o da Ana (QJX1A23) e o do Paulo (NHM6H45) |
| Q03 | Quais OS estão em aberto, da mais antiga à mais nova? | OS 7, 8, 10 e 9 |
| Q04 | Qual a idade de cada veículo e sua faixa? | Gol 2015 é Antigo; HB20 e Kwid são Seminovos; os demais, Usados |
| Q05 | Qual o valor de cada OS (mão de obra + peças)? | Maior: OS 7, R$ 1.340,00. A OS 9 está zerada |
| Q06 | Quantas OS cada cliente já abriu? | Ana 3; Juliana, Marcos e Ricardo 2; Paulo 1; Fernanda 0 |
| Q07 | Quais clientes gastaram mais de R$ 600 em OS concluídas? | Ana (R$ 1.903,00), Marcos (R$ 649,00) e Ricardo (R$ 620,00) |
| Q08 | Quais OS foram concluídas com atraso? | OS 5 (5 dias) e OS 2 (3 dias) |
| Q09 | Quais OS em aberto já venceram o prazo? | OS 7 do Paulo, vencida há 5 dias, com a equipe Chassi |
| Q10 | Quem faz parte de cada equipe? | Chassi 3, Motor e Elétrica 3, Revisão 2 |
| Q11 | Algum mecânico está em mais de uma equipe? | Carlos Pereira e Lucas Oliveira |
| Q12 | Algum mecânico está sem equipe? | Tiago Ramos |
| Q13 | Quanto cada equipe faturou em OS concluídas? | Chassi R$ 1.570,00; Motor e Elétrica R$ 1.269,00; Revisão R$ 753,00 |
| Q14 | Quais serviços foram executados mais de uma vez? | Alinhamento e balanceamento; Diagnóstico elétrico (2 vezes cada) |
| Q15 | Quais peças mais saem? | Óleo 5W30: 8 litros |
| Q16 | Alguma peça foi cobrada por preço diferente do atual? | Bateria na OS 3: R$ 21,00 abaixo do preço de hoje |
| Q17 | Quais serviços e peças nunca foram usados? | Retífica de motor e jogo de velas |
| Q18 | Ticket médio e tempo médio de execução das OS concluídas | R$ 718,40 e 4,2 dias |
| Q19 | Qual o histórico do veículo QJX1A23? | OS 2 (amortecedores + alinhamento, R$ 1.150,00) e OS 8 (revisão, R$ 468,00) |
| Q20 | Quais OS aguardam autorização sem nada orçado? | OS 9 (Corolla da Juliana) |

### Destaques comentados

**`WHERE` × `HAVING` (Q07).** O `WHERE` filtra **linhas antes** do agrupamento: aqui ele deixa passar só as OS concluídas. O `HAVING` filtra **grupos depois** do agrupamento: aqui ele mantém só os clientes que somaram mais de R$ 600. Na etapa do `WHERE` a soma ainda não existe, por isso a condição sobre ela vai no `HAVING`.

```sql
WHERE  OS.STATUS = 'CONCLUIDA'
GROUP  BY C.NOME
HAVING SUM(VO.VALOR_TOTAL) > 600
```

**`LEFT JOIN` para incluir quem "não tem" (Q06, Q12, Q17).** Com `INNER JOIN`, a Fernanda sumiria da Q06, porque não tem OS. O `LEFT JOIN` mantém todos os clientes, e `COUNT(OS.OS_ID)` conta zero para ela. `COUNT(*)` contaria 1, porque conta a linha, não a OS. Nas Q12 e Q17, o `LEFT JOIN` combinado com `WHERE ... IS NULL` encontra justamente quem **não** tem correspondência.

**`NOT EXISTS` (Q20).** É outra forma de perguntar "não tem nenhum". Ele para de procurar no primeiro registro que encontrar, e é a forma mais clara de verificar duas tabelas ao mesmo tempo.

**Média de inteiros (Q18).** `DATEDIFF` devolve `INT`, e no SQL Server a média de inteiros também é inteira: 4,2 viraria 4. Multiplicar por `1.0` antes do `AVG` força o cálculo com decimais.

---

## 🔄 Rodando em outro SGBD

| SQL Server | MySQL | PostgreSQL |
|---|---|---|
| `INT IDENTITY(1,1)` | `INT AUTO_INCREMENT` | `INT GENERATED ALWAYS AS IDENTITY` |
| `DATEDIFF(DAY, a, b)` | `DATEDIFF(b, a)` | `b - a` (datas) |
| `STRING_AGG(x, ', ') WITHIN GROUP (ORDER BY x)` | `GROUP_CONCAT(x ORDER BY x SEPARATOR ', ')` | `STRING_AGG(x, ', ' ORDER BY x)` |
| `ISNULL(x, 0)` | `IFNULL(x, 0)` | `COALESCE(x, 0)` |
| `GETDATE()` | `NOW()` | `NOW()` |
| `CREATE OR ALTER VIEW` | `CREATE OR REPLACE VIEW` | `CREATE OR REPLACE VIEW` |
| `GO` | remover | remover |

---

## 🚀 Possíveis evoluções

- **Defeito por visita:** hoje o `DEFEITO` fica no veículo e é sobrescrito a cada visita. Levá-lo para a `ORDEM_SERVICO` guardaria a queixa de cada OS.
- **Histórico de status:** uma tabela que registre cada mudança de status da OS com data e hora, e não só o status atual.
- **Mecânico responsável por serviço:** ligar cada linha de `SERVICOS_APLICADOS` ao mecânico que executou o serviço, para medir produtividade individual.
- **Estoque de peças:** controlar a quantidade disponível e dar baixa automática, com uma trigger, quando a peça entra numa OS autorizada.
