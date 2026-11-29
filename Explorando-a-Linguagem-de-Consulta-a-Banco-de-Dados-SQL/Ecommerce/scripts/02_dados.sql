/* =====================================================================
   E-COMMERCE — 02. PERSISTÊNCIA DE DADOS PARA TESTES (DML)
   ---------------------------------------------------------------------
   Rode depois do 01_schema.sql. Os IDs vêm do IDENTITY, na ordem de
   inserção (1, 2, 3...). Os comentários "-- n" mostram o ID gerado.

   Casos especiais criados de propósito para testar as queries:
     - Carla (cliente 4) não tem nenhum pedido
     - Pedido 4 está ABERTO (sem pagamento e sem entrega)
     - Pedido 5 está CANCELADO
     - Têxtil Vale é FORNECEDOR e também VENDEDOR (mesmo CNPJ)
     - Fone Bluetooth está zerado no CD Curitiba
     - Um item de carrinho sem pedido fechado
   ===================================================================== */
USE ECOMMERCE;
GO

INSERT INTO PRODUTO (DESCRICAO, CATEGORIA, VALOR) VALUES
    ('Camiseta Básica Algodão',  'Vestuário',    49.90),  -- 1
    ('Calça Jeans Slim',         'Vestuário',   159.90),  -- 2
    ('Tênis Esportivo',          'Calçados',    299.00),  -- 3
    ('Fone de Ouvido Bluetooth', 'Eletrônicos', 189.90),  -- 4
    ('Mouse Sem Fio',            'Eletrônicos',  79.90),  -- 5
    ('Garrafa Térmica 1L',       'Casa',         89.00),  -- 6
    ('Luminária de Mesa LED',    'Casa',        129.90);  -- 7 (nunca vendido)

INSERT INTO CLIENTE (NOME, TIPO_CLIENTE, CPF, CNPJ, ENDERECO) VALUES
    ('Ana Souza',              'PF', '12345678901', NULL,             'Rua das Flores, 120 - Blumenau/SC'),       -- 1
    ('Bruno Lima',             'PF', '98765432100', NULL,             'Av. Brasil, 455 - Curitiba/PR'),           -- 2
    ('Loja Exemplo LTDA',      'PJ', NULL,          '33444555000122', 'Rua XV de Novembro, 900 - Joinville/SC'),  -- 3
    ('Carla Mendes',           'PF', '45678912300', NULL,             'Rua Sete de Setembro, 33 - Blumenau/SC'),  -- 4
    ('Mercado Bom Preço LTDA', 'PJ', NULL,          '66777888000199', 'Av. Beira Rio, 1500 - Itajaí/SC');         -- 5

INSERT INTO FORNECEDOR (RAZAO_SOCIAL, ENDERECO, CNPJ) VALUES
    ('Têxtil Vale LTDA',     'Rod. BR-470, km 50 - Indaial/SC',        '11222333000144'),  -- 1
    ('Tech Import S.A.',     'Av. Paulista, 1000 - São Paulo/SP',      '55666777000188'),  -- 2
    ('Calçados do Sul LTDA', 'Rua Industrial, 77 - Novo Hamburgo/RS',  '99888777000166');  -- 3

INSERT INTO VENDEDOR (RAZAO_SOCIAL, CNPJ, CPF, LOCAL) VALUES
    ('Têxtil Vale LTDA',  '11222333000144', NULL,          'Indaial/SC'),    -- 1 (também é fornecedor!)
    ('Eletro Revenda ME', '77111222000155', NULL,          'São Paulo/SP'),  -- 2
    ('João Artesanato',   NULL,             '32165498700', 'Pomerode/SC');   -- 3 (vendedor PF)

INSERT INTO METODO_PAGAMENTO (TIPO_PAG) VALUES
    ('PIX'),             -- 1
    ('CARTAO_CREDITO'),  -- 2
    ('BOLETO'),          -- 3
    ('CARTAO_DEBITO');   -- 4

INSERT INTO ESTOQUE (LOCAL, ID_PRODUTO, QTDE_ESTOQUE) VALUES
    ('CD Blumenau', 1, 120),
    ('CD Blumenau', 2,  40),
    ('CD Curitiba', 2,  15),
    ('CD Blumenau', 3,   8),
    ('CD Curitiba', 4,   0),
    ('CD Blumenau', 4,  25),
    ('CD Blumenau', 5,  60),
    ('CD Curitiba', 6,   5),
    ('CD Curitiba', 7,  30);

INSERT INTO PRODUTO_FORNECEDOR (ID_PRODUTO, ID_FORNECEDOR) VALUES
    (1, 1), (2, 1), (3, 1), (3, 3), (4, 2), (5, 2), (7, 2);

INSERT INTO PRODUTO_VENDEDOR (ID_PRODUTO, ID_VENDEDOR, QTD_PRODUTO) VALUES
    (1, 1, 50), (2, 1, 30), (4, 2, 15), (5, 2, 40), (6, 3, 12);

-- [REFINAMENTO 2] Ana, Bruno e Mercado têm mais de uma forma cadastrada
INSERT INTO CLIENTE_PAG (ID_CLIENTE, PAG_ID) VALUES
    (1, 1), (1, 2),          -- Ana: PIX e crédito
    (2, 2), (2, 1),          -- Bruno: crédito e PIX
    (3, 3),                  -- Loja Exemplo: boleto
    (4, 1),                  -- Carla: PIX
    (5, 3), (5, 2), (5, 4);  -- Mercado: boleto, crédito e débito

INSERT INTO PEDIDO (STATUS_PEDIDO, ENDERECO, ID_CLIENTE, PAG_ID, DATA_PEDIDO, VALOR_FRETE) VALUES
    ('CONCLUIDO', 'Rua das Flores, 120 - Blumenau/SC',      1, 1,    '2026-09-05 10:15', 15.00),  -- 1
    ('PAGO',      'Rua das Flores, 120 - Blumenau/SC',      1, 2,    '2026-11-10 19:40',  0.00),  -- 2
    ('CONCLUIDO', 'Av. Brasil, 455 - Curitiba/PR',          2, 2,    '2026-10-20 08:05', 22.50),  -- 3
    ('ABERTO',    'Rua XV de Novembro, 900 - Joinville/SC', 3, NULL, '2026-11-25 14:30',  0.00),  -- 4
    ('CANCELADO', 'Av. Brasil, 455 - Curitiba/PR',          2, 1,    '2026-10-02 21:10', 22.50),  -- 5
    ('CONCLUIDO', 'Av. Beira Rio, 1500 - Itajaí/SC',        5, 3,    '2026-08-15 09:00', 45.00),  -- 6
    ('PAGO',      'Av. Beira Rio, 1500 - Itajaí/SC',        5, 2,    '2026-11-20 16:20', 45.00);  -- 7

-- VALOR_UNITARIO = preço na hora da compra (PJ às vezes tem preço negociado)
INSERT INTO CARRINHO (ID_PRODUTO, ID_PEDIDO, ID_CLIENTE, QTD_PRODUTO, VALOR_UNITARIO) VALUES
    (1, 1,    1,  3,  49.90),
    (2, 1,    1,  1, 159.90),
    (4, 2,    1,  1, 189.90),
    (3, 3,    2,  1, 299.00),
    (5, 3,    2,  2,  79.90),
    (1, 4,    3, 20,  45.00),
    (6, 4,    3, 10,  89.00),
    (4, 5,    2,  1, 189.90),
    (1, 6,    5, 50,  44.90),
    (5, 6,    5, 10,  75.00),
    (2, 7,    5, 15, 150.00),
    (6, NULL, 4,  1,  89.00);  -- carrinho da Carla, ainda sem pedido

-- [REFINAMENTO 3] Entregas: pedidos ABERTO e CANCELADO não têm entrega
INSERT INTO ENTREGA (ID_PEDIDO, STATUS_ENTREGA, CODIGO_RASTREIO, DATA_ENVIO, DATA_ENTREGA) VALUES
    (1, 'ENTREGUE',         'BR100200300BR', '2026-09-06', '2026-09-10'),
    (2, 'EM_TRANSITO',      'BR100200301BR', '2026-11-12', NULL),
    (3, 'ENTREGUE',         'BR100200302BR', '2026-10-21', '2026-10-28'),
    (6, 'ENTREGUE',         'BR100200303BR', '2026-08-16', '2026-08-25'),
    (7, 'AGUARDANDO_ENVIO', NULL,            NULL,         NULL);
GO


/* ---------------------------------------------------------------------
   TESTES DAS CONSTRAINTS (opcional)
   Descomente uma linha por vez: cada uma DEVE dar erro.
   --------------------------------------------------------------------- */
-- Cliente PF com CNPJ  -> viola CK_CLIENTE_DOC
-- INSERT INTO CLIENTE (NOME, TIPO_CLIENTE, CPF, CNPJ, ENDERECO) VALUES ('Teste', 'PF', '11111111111', '22222222000122', 'Rua X');

-- Cliente com CPF já usado -> viola UX_CLIENTE_CPF
-- INSERT INTO CLIENTE (NOME, TIPO_CLIENTE, CPF, ENDERECO) VALUES ('Teste', 'PF', '12345678901', 'Rua X');

-- Pedido da Carla (4) pago com boleto (3), que ela não cadastrou -> viola FK_PEDIDO_CLIENTE_PAG
-- INSERT INTO PEDIDO (ENDERECO, ID_CLIENTE, PAG_ID) VALUES ('Rua X', 4, 3);

-- Entrega em trânsito sem código de rastreio -> viola CK_ENTREGA_RASTREIO
-- INSERT INTO ENTREGA (ID_PEDIDO, STATUS_ENTREGA) VALUES (4, 'EM_TRANSITO');

-- Segunda entrega para o mesmo pedido -> viola UQ_ENTREGA_PEDIDO
-- INSERT INTO ENTREGA (ID_PEDIDO) VALUES (1);
