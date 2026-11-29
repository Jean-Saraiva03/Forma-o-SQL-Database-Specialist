# 🛒 Projeto Lógico de Banco de Dados: E-commerce

Desafio de projeto: modelagem lógica e implementação em SQL do banco de dados de um e-commerce. O trabalho parte de um modelo conceitual (DER), aplica os refinamentos pedidos e implementa o esquema, os dados de teste e as consultas.

**Tecnologia:** Microsoft SQL Server (T-SQL)

---

## 📁 Estrutura do repositório

```
Ecommerce/
├── README.md                              ← este arquivo
├── diagrama/
│   └── DER_ecommerce_conceitual.drawio    ← modelo conceitual de partida (draw.io)
└── scripts/
    ├── 01_schema.sql                      ← criação do banco, tabelas e constraints (DDL)
    ├── 02_dados.sql                       ← dados para teste (DML) + testes de constraints
    └── 03_queries.sql                     ← 21 consultas, cada uma respondendo a uma pergunta
```

> O `.drawio` é o modelo conceitual **antes** dos refinamentos. O modelo lógico final, com tudo aplicado, está no [diagrama abaixo](#-modelo-lógico).

---

## 📌 Descrição do projeto lógico

O banco representa uma loja virtual que:

- **vende produtos** de estoque próprio e também de **vendedores terceiros** (marketplace);
- compra esses produtos de **fornecedores**;
- guarda os produtos em **estoques** em diferentes locais (centros de distribuição);
- atende **clientes pessoa física ou jurídica**;
- registra **pedidos** com seus itens, a forma de pagamento usada e a **entrega** com rastreio.

São **12 tabelas**:

| Grupo | Tabelas | Papel |
|---|---|---|
| Entidades principais | `PRODUTO`, `CLIENTE`, `FORNECEDOR`, `VENDEDOR`, `METODO_PAGAMENTO` | Os "substantivos" do negócio. Não dependem de nenhuma outra tabela. |
| Entidades dependentes | `PEDIDO`, `ESTOQUE`, `ENTREGA` | Só existem ligadas a outra entidade. |
| Associativas (N:N) | `CARRINHO`, `PRODUTO_FORNECEDOR`, `PRODUTO_VENDEDOR`, `CLIENTE_PAG` | Resolvem relacionamentos muitos-para-muitos. |

---

## 🔧 Refinamentos aplicados

O desafio pede três refinamentos sobre o modelo inicial. Para responder às perguntas sugeridas, um quarto ponto também foi incluído.

### 1. Cliente PJ e PF: uma conta é PF **ou** PJ, nunca as duas

No modelo EER, isso é uma **especialização disjunta e total**: todo cliente é exatamente um dos dois tipos. Há três formas clássicas de levar uma especialização para o modelo relacional:

| Estratégia | Como fica | Prós | Contras |
|---|---|---|---|
| **Tabela única com discriminador** ✅ | `CLIENTE` com `TIPO_CLIENTE`, `CPF` e `CNPJ` | Simples, sem JOIN extra, exclusividade garantida por `CHECK` | Colunas que ficam `NULL` |
| Tabela pai + tabelas filhas | `CLIENTE` + `CLIENTE_PF` + `CLIENTE_PJ` | Sem colunas nulas, cada tipo com atributos próprios | Garantir que o cliente não esteja nas duas filhas exige trigger |
| Só tabelas filhas | `CLIENTE_PF` e `CLIENTE_PJ` separadas | Sem nulos | Pedido e pagamento teriam que apontar para duas tabelas |

**Estratégia escolhida: tabela única.** O motivo é que a regra "não pode ter as duas informações" fica garantida pelo próprio banco, com uma constraint declarativa:

```sql
CONSTRAINT CK_CLIENTE_DOC CHECK (
       (TIPO_CLIENTE = 'PF' AND CPF  IS NOT NULL AND CNPJ IS NULL)
    OR (TIPO_CLIENTE = 'PJ' AND CNPJ IS NOT NULL AND CPF  IS NULL)
)
```

**Detalhe importante do SQL Server:** uma constraint `UNIQUE` comum aceita **apenas um** `NULL`. Como vários clientes PJ têm `CPF` nulo, a unicidade do documento é feita com **índice único filtrado**:

```sql
CREATE UNIQUE INDEX UX_CLIENTE_CPF ON CLIENTE (CPF) WHERE CPF IS NOT NULL;
```

### 2. Pagamento: o cliente pode ter mais de uma forma cadastrada

- `CLIENTE_PAG` é a tabela N:N entre cliente e método de pagamento. Cada cliente cadastra quantas formas quiser.
- `PEDIDO.PAG_ID` registra **com qual** forma o pedido foi pago.
- Uma **FK composta** garante que o pedido só use uma forma que **aquele cliente** cadastrou:

```sql
CONSTRAINT FK_PEDIDO_CLIENTE_PAG FOREIGN KEY (ID_CLIENTE, PAG_ID)
    REFERENCES CLIENTE_PAG (ID_CLIENTE, PAG_ID)
```

Se a Carla só cadastrou PIX e alguém tentar registrar um pedido dela pago com boleto, o banco recusa.

### 3. Entrega: possui status e código de rastreio

Nova tabela `ENTREGA`, em relacionamento **1:1** com `PEDIDO`. A unicidade é garantida por `UNIQUE (ID_PEDIDO)`.

- `STATUS_ENTREGA`: `AGUARDANDO_ENVIO`, `EM_TRANSITO`, `ENTREGUE` ou `DEVOLVIDO`.
- `CODIGO_RASTREIO` é único e passa a ser **obrigatório** quando o pacote sai do depósito:
  ```sql
  CHECK (STATUS_ENTREGA = 'AGUARDANDO_ENVIO' OR CODIGO_RASTREIO IS NOT NULL)
  ```
- `DATA_ENVIO` e `DATA_ENTREGA` permitem calcular prazos. Um `CHECK` impede que a entrega tenha data anterior ao envio.

**Por que o status da entrega fica separado do status do pedido?** São ciclos diferentes. O pedido trata da parte comercial e financeira (`ABERTO → PAGO → CONCLUIDO` ou `CANCELADO`). A entrega trata da parte logística. Misturar os dois num só campo geraria combinações confusas.

### 4. Extra: Vendedor terceiro

Para responder à pergunta *"algum vendedor também é fornecedor?"*, foram criadas `VENDEDOR` e `PRODUTO_VENDEDOR` (N:N). A comparação entre vendedor e fornecedor é feita pelo **CNPJ**, que identifica a mesma empresa nas duas tabelas.

### Outros ajustes em relação ao DER original

| Ajuste | Motivo |
|---|---|
| `PEDIDO.DATA_PEDIDO` | Permite filtros por período e ordenação cronológica. |
| `PEDIDO.VALOR_FRETE` | Permite calcular o valor total do pedido. |
| `CARRINHO.VALOR_UNITARIO` | "Congela" o preço na hora da compra. Sem isso, se o preço do produto mudar, o valor dos pedidos antigos muda junto. |

---

## 🗺️ Modelo lógico

O diagrama abaixo aparece desenhado automaticamente aqui no GitHub.

```mermaid
erDiagram
    CLIENTE ||--o{ PEDIDO : "faz"
    CLIENTE ||--o{ CLIENTE_PAG : "cadastra"
    CLIENTE ||--o{ CARRINHO : "monta"
    METODO_PAGAMENTO ||--o{ CLIENTE_PAG : "é cadastrado em"
    CLIENTE_PAG ||--o{ PEDIDO : "paga"
    PEDIDO ||--o{ CARRINHO : "contém"
    PEDIDO ||--o| ENTREGA : "tem"
    PRODUTO ||--o{ CARRINHO : "aparece em"
    PRODUTO ||--o{ ESTOQUE : "fica em"
    PRODUTO ||--o{ PRODUTO_FORNECEDOR : "é fornecido por"
    FORNECEDOR ||--o{ PRODUTO_FORNECEDOR : "fornece"
    PRODUTO ||--o{ PRODUTO_VENDEDOR : "é vendido por"
    VENDEDOR ||--o{ PRODUTO_VENDEDOR : "vende"

    CLIENTE {
        int ID_CLIENTE PK
        varchar NOME
        char TIPO_CLIENTE "PF ou PJ"
        char CPF UK "só PF"
        char CNPJ UK "só PJ"
        varchar ENDERECO
    }
    PRODUTO {
        int ID_PRODUTO PK
        varchar DESCRICAO
        varchar CATEGORIA
        decimal VALOR
    }
    FORNECEDOR {
        int ID_FORNECEDOR PK
        varchar RAZAO_SOCIAL
        varchar ENDERECO
        char CNPJ UK
    }
    VENDEDOR {
        int ID_VENDEDOR PK
        varchar RAZAO_SOCIAL
        char CNPJ UK
        char CPF UK
        varchar LOCAL
    }
    METODO_PAGAMENTO {
        int PAG_ID PK
        varchar TIPO_PAG UK
    }
    CLIENTE_PAG {
        int UniqueID PK
        int ID_CLIENTE FK
        int PAG_ID FK
    }
    PEDIDO {
        int ID_PEDIDO PK
        varchar STATUS_PEDIDO
        varchar ENDERECO
        int ID_CLIENTE FK
        int PAG_ID FK
        datetime2 DATA_PEDIDO
        decimal VALOR_FRETE
    }
    CARRINHO {
        int ID_CARRINHO PK
        int ID_PRODUTO FK
        int ID_PEDIDO FK
        int ID_CLIENTE FK
        int QTD_PRODUTO
        decimal VALOR_UNITARIO
    }
    ENTREGA {
        int ID_ENTREGA PK
        int ID_PEDIDO FK,UK
        varchar STATUS_ENTREGA
        varchar CODIGO_RASTREIO UK
        date DATA_ENVIO
        date DATA_ENTREGA
    }
    ESTOQUE {
        int ID_ESTOQUE PK
        varchar LOCAL
        int ID_PRODUTO FK
        int QTDE_ESTOQUE
    }
    PRODUTO_FORNECEDOR {
        int UniqueID PK
        int ID_PRODUTO FK
        int ID_FORNECEDOR FK
    }
    PRODUTO_VENDEDOR {
        int UniqueID PK
        int ID_PRODUTO FK
        int ID_VENDEDOR FK
        int QTD_PRODUTO
    }
```

**Como ler:** `||` = exatamente um · `o|` = zero ou um · `o{` = zero ou muitos.
Exemplo: `PEDIDO ||--o| ENTREGA` se lê "um pedido tem zero ou uma entrega".

### Relacionamentos

| Relacionamento | Cardinalidade | Implementação |
|---|---|---|
| Cliente faz pedidos | 1:N | FK `PEDIDO.ID_CLIENTE` |
| Produto está em estoques | 1:N | FK `ESTOQUE.ID_PRODUTO` |
| Pedido tem entrega | 1:1 | FK `ENTREGA.ID_PEDIDO` + `UNIQUE` |
| Pedido × Produto | N:N | Associativa `CARRINHO`, que guarda também quantidade e preço |
| Produto × Fornecedor | N:N | Associativa `PRODUTO_FORNECEDOR` |
| Produto × Vendedor | N:N | Associativa `PRODUTO_VENDEDOR`, que guarda também a quantidade |
| Cliente × Forma de pagamento | N:N | Associativa `CLIENTE_PAG` |

**Regra prática:** em 1:N, a FK fica sempre no lado "N". Um N:N não pode ligar duas tabelas diretamente. Ele vira uma tabela associativa com uma FK para cada lado, ou seja, dois relacionamentos 1:N.

---

## 🔒 Constraints

Todas as constraints têm nome com prefixo (`PK_`, `FK_`, `UQ_`, `CK_`, `UX_`). Assim, quando um comando falha, a mensagem de erro já diz qual regra foi violada.

| Tabela | Regra | Constraint |
|---|---|---|
| CLIENTE | Tipo só pode ser PF ou PJ | `CK_CLIENTE_TIPO` |
| CLIENTE | PF tem só CPF e PJ tem só CNPJ | `CK_CLIENTE_DOC` |
| CLIENTE | CPF e CNPJ não se repetem | `UX_CLIENTE_CPF`, `UX_CLIENTE_CNPJ` (filtrados) |
| VENDEDOR | Tem CPF **ou** CNPJ (exatamente um) | `CK_VENDEDOR_DOC` |
| FORNECEDOR | CNPJ único | `UQ_FORNECEDOR_CNPJ` |
| PRODUTO | Preço não negativo | `CK_PRODUTO_VALOR` |
| ESTOQUE | Quantidade não negativa, uma linha por produto/local | `CK_ESTOQUE_QTDE`, `UQ_ESTOQUE_LOCAL_PROD` |
| PEDIDO | Status válido, frete não negativo | `CK_PEDIDO_STATUS`, `CK_PEDIDO_FRETE` |
| PEDIDO | Forma de pagamento pertence ao cliente | `FK_PEDIDO_CLIENTE_PAG` (composta) |
| CARRINHO | Quantidade > 0, preço ≥ 0 | `CK_CARRINHO_QTD`, `CK_CARRINHO_VALOR` |
| ENTREGA | Uma entrega por pedido | `UQ_ENTREGA_PEDIDO` |
| ENTREGA | Rastreio obrigatório após envio, e único | `CK_ENTREGA_RASTREIO`, `UX_ENTREGA_RASTREIO` |
| ENTREGA | Entrega não pode ser antes do envio | `CK_ENTREGA_DATAS` |
| Associativas | Sem pares duplicados | `UQ_PF_PAR`, `UQ_PV_PAR`, `UQ_CP_PAR` |

O final do `02_dados.sql` tem **inserts comentados que devem falhar**. Descomente um por vez para ver cada constraint funcionando.

---

## ▶️ Como executar

1. Abra o **SQL Server Management Studio (SSMS)** ou o **Azure Data Studio**.
2. Execute os scripts **nesta ordem**:
   1. `01_schema.sql`: cria o banco `ECOMMERCE` e as tabelas. Pode ser rodado de novo, porque apaga e recria as tabelas.
   2. `02_dados.sql`: insere os dados de teste.
   3. `03_queries.sql`: roda as consultas. Para rodar só uma, selecione o trecho e aperte **F5**.

> Requer SQL Server **2017 ou superior**: `DROP TABLE IF EXISTS` precisa da versão 2016 e `STRING_AGG` da 2017.
> O `GO` não é comando SQL, e sim um separador de lotes do SSMS.

### Dados de teste

| Tabela | Registros | Casos especiais criados de propósito |
|---|---|---|
| CLIENTE | 5 (3 PF, 2 PJ) | **Carla** não tem nenhum pedido |
| PRODUTO | 7 | **Luminária** nunca foi vendida |
| FORNECEDOR / VENDEDOR | 3 / 3 | **Têxtil Vale** é fornecedor **e** vendedor; João Artesanato é vendedor PF |
| PEDIDO | 7 | Um **ABERTO** (sem pagamento), um **CANCELADO** |
| ENTREGA | 5 | Status variados, um ainda **sem rastreio** |
| ESTOQUE | 9 | **Fone** zerado no CD Curitiba |
| CARRINHO | 12 itens | Um item **sem pedido fechado** |

---

## 🔍 Perguntas respondidas pelas queries

Todas as queries estão em [`scripts/03_queries.sql`](scripts/03_queries.sql).

**Cobertura das cláusulas exigidas:**

| Cláusula exigida | Queries |
|---|---|
| Recuperações simples com `SELECT` | Q01, Q02 |
| Filtros com `WHERE` | Q02, Q03, Q07, Q13, Q14, Q16, Q17, Q18, Q19 |
| Expressões para **atributos derivados** | Q04, Q06, Q07, Q12, Q13, Q17, Q18, Q21 |
| Ordenação com `ORDER BY` | Q03, Q04, Q05, Q06, Q07, Q09, Q10, Q12, Q15, Q16, Q17, Q19, Q21 |
| Filtros em grupos com `HAVING` | Q07, Q11, Q15, Q17 |
| **Junções** entre tabelas | Q05 a Q12, Q14 a Q21 |

**Lista de perguntas e resultados esperados** (com os dados de teste):

| # | Pergunta | Resultado esperado |
|---|---|---|
| Q01 | Quais produtos a loja vende? | 7 produtos |
| Q02 | Quais clientes são PJ, e qual o CNPJ? | Loja Exemplo e Mercado Bom Preço |
| Q03 | Quais pedidos foram feitos em nov/2026? | Pedidos 4, 7 e 2 (do mais recente ao mais antigo) |
| Q04 | Em que faixa de preço está cada produto? | Tênis é Premium; Mouse e Camiseta são Econômicos; os demais, Intermediários |
| Q05 | **Quantos pedidos foram feitos por cada cliente?** | Ana 2, Bruno 2, Mercado 2, Loja 1, Carla 0 |
| Q06 | Qual o valor de cada pedido (itens + frete)? | Maior: pedido 6, R$ 3.040,00 |
| Q07 | Quais clientes gastaram mais de R$ 500? | Mercado (R$ 5.245,00) e Loja Exemplo (R$ 1.790,00) |
| Q08 | **Algum vendedor também é fornecedor?** | Sim: Têxtil Vale LTDA |
| Q09 | **Nomes dos fornecedores e nomes dos produtos** | 7 pares fornecedor/produto |
| Q10 | **Produtos, fornecedores e estoques** | 9 linhas (produto × fornecedor × local) |
| Q11 | Quais produtos têm mais de um fornecedor? | Tênis Esportivo (2) |
| Q12 | Status, rastreio e dias desde o envio de cada entrega | Pedido 2 em trânsito há 17 dias |
| Q13 | Prazo médio de entrega | ≈ 6,7 dias |
| Q14 | Pedidos pagos que ainda não saíram para entrega | Pedido 7 (Mercado) |
| Q15 | Clientes com mais de uma forma de pagamento | Mercado (3), Ana (2), Bruno (2) |
| Q16 | Forma de pagamento mais usada | Cartão de crédito (3 pedidos) |
| Q17 | Categorias com faturamento acima de R$ 1.000 | Vestuário (R$ 5.704,60) e Eletrônicos (R$ 1.099,70) |
| Q18 | Ticket médio de PF × PJ | PF R$ 319,43 · PJ R$ 2.345,00 |
| Q19 | Produtos com estoque baixo | Fone (0), Garrafa (5), Tênis (8) |
| Q20 | Produtos nunca vendidos | Luminária de Mesa LED |
| Q21 | Valor em mercadoria de cada vendedor terceiro | Têxtil Vale lidera com R$ 7.292,00 |

As perguntas em **negrito** são as sugeridas no enunciado do desafio.

### Destaques comentados

**`WHERE` × `HAVING` (Q07).** O `WHERE` filtra **linhas antes** do agrupamento: aqui ele tira os pedidos cancelados. O `HAVING` filtra **grupos depois** do agrupamento: aqui ele mantém só os totais acima de R$ 500. A soma (`SUM`) não existe ainda na etapa do `WHERE`, por isso a condição sobre ela precisa ir no `HAVING`.

```sql
WHERE  P.STATUS_PEDIDO <> 'CANCELADO'
GROUP  BY C.NOME
HAVING SUM(CA.QTD_PRODUTO * CA.VALOR_UNITARIO) > 500
```

**`LEFT JOIN` para incluir quem "não tem" (Q05 e Q20).** Com `INNER JOIN`, a Carla sumiria do resultado da Q05, porque ela não tem pedidos. O `LEFT JOIN` mantém todos os clientes, e `COUNT(P.ID_PEDIDO)` conta zero para ela. Na Q20, o `LEFT JOIN` combinado com `WHERE ... IS NULL` encontra justamente os produtos **sem** correspondência no carrinho.

**Junção por chave natural (Q08).** Vendedor e fornecedor não têm FK entre si. O que os liga é o **CNPJ**, que identifica a mesma empresa nas duas tabelas. Nem toda junção acontece entre PK e FK.

**Atributo derivado (Q06, Q12).** É um valor que **não é armazenado**, mas sim calculado na consulta. Exemplos: `QTD × VALOR_UNITARIO`, `DATEDIFF` entre datas e `CASE` para classificar. Não guardar esses valores evita que fiquem desatualizados.

---

## 📚 Conceitos para revisar

| Termo | Em uma frase |
|---|---|
| **PK** (chave primária) | Identifica cada linha de forma única. Não repete e não pode ser nula. |
| **FK** (chave estrangeira) | Aponta para a PK de outra tabela e garante que o valor exista lá (integridade referencial). |
| **FK composta** | FK com mais de uma coluna. Precisa apontar para uma PK ou UNIQUE com as mesmas colunas. |
| **Especialização (EER)** | Uma entidade genérica (Cliente) dividida em subtipos (PF, PJ). *Disjunta*: só um subtipo. *Total*: sempre algum subtipo. |
| **Discriminador** | Coluna que indica o subtipo (`TIPO_CLIENTE`). |
| **Índice filtrado** | Índice que vale só para as linhas que atendem a um `WHERE`. Aqui é usado para ter unicidade ignorando os `NULL`. |
| **DDL / DML / DQL** | Estrutura (`CREATE`, `DROP`) / Dados (`INSERT`, `UPDATE`, `DELETE`) / Consulta (`SELECT`). |
| **Ordem lógica do SELECT** | `FROM → JOIN → WHERE → GROUP BY → HAVING → SELECT → ORDER BY`. Por isso um apelido criado no `SELECT` funciona no `ORDER BY`, mas não no `WHERE`. |

---

## 🔄 Rodando em outro SGBD

| SQL Server | MySQL | PostgreSQL |
|---|---|---|
| `INT IDENTITY(1,1)` | `INT AUTO_INCREMENT` | `INT GENERATED ALWAYS AS IDENTITY` |
| Índice único filtrado (`WHERE ... IS NOT NULL`) | Desnecessário (`UNIQUE` já aceita vários `NULL`) | Desnecessário (idem) |
| `DATEDIFF(DAY, a, b)` | `DATEDIFF(b, a)` | `b - a` (datas) |
| `STRING_AGG(x, ', ')` | `GROUP_CONCAT(x SEPARATOR ', ')` | `STRING_AGG(x, ', ')` |
| `SYSDATETIME()` | `NOW()` | `NOW()` |
| `GO` | remover | remover |

---

## 🚀 Possíveis evoluções

- **Endereço estruturado:** separar rua, número, cidade, UF e CEP, para filtrar "clientes de SC" sem `LIKE`.
- **Baixa automática de estoque:** uma trigger que diminui `QTDE_ESTOQUE` quando o pedido é pago.
- **Histórico de status:** uma tabela que registra cada mudança de status da entrega com data e hora, e não só o status atual.
- **Pagamento parcelado / múltiplo:** permitir que um pedido seja pago com mais de uma forma (hoje é uma forma por pedido).
