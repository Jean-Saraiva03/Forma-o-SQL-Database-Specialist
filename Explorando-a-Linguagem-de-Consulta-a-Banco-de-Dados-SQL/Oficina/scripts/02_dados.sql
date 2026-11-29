/* =====================================================================
   OFICINA MECÂNICA — 02. PERSISTÊNCIA DE DADOS PARA TESTES (DML)
   ---------------------------------------------------------------------
   Rode depois do 01_schema.sql. Os IDs vêm do IDENTITY, na ordem de
   inserção (1, 2, 3...). Os comentários "-- n" mostram o ID gerado.

   Casos especiais criados de propósito para testar as queries:
     - Fernanda (cliente 5) tem veículo cadastrado, mas nenhuma OS
     - Ana (cliente 1) tem dois veículos, e o Onix dela voltou à oficina
     - Tiago (mecânico 7) ainda não está em nenhuma equipe
     - Carlos e Lucas estão em duas equipes ao mesmo tempo
     - OS 2 e OS 5 foram concluídas DEPOIS do prazo
     - OS 6 foi CANCELADA (cliente não autorizou o orçamento)
     - OS 7 está em execução e já passou do prazo previsto
     - OS 9 aguarda autorização e ainda não tem nenhum item lançado
     - A bateria foi cobrada a R$ 499,00 na OS 3; hoje custa R$ 520,00
     - Retífica de motor e jogo de velas nunca foram usados
   ===================================================================== */
USE OFICINA;
GO

INSERT INTO CLIENTE (NOME, CPF, TELEFONE, ENDERECO) VALUES
    ('Ana Paula Ribeiro',  '11122233344', '47991110001', 'Rua das Palmeiras, 85 - Blumenau/SC'),      -- 1
    ('Marcos Vieira',      '22233344455', '47991110002', 'Rua Amazonas, 1200 - Blumenau/SC'),         -- 2
    ('Juliana Costa',      '33344455566', '47991110003', 'Av. Martin Luther, 310 - Blumenau/SC'),     -- 3
    ('Ricardo Alves',      '44455566677', '47991110004', 'Rua Bahia, 4500 - Blumenau/SC'),            -- 4
    ('Fernanda Rocha',     '55566677788', NULL,          'Rua Itajaí, 77 - Gaspar/SC'),               -- 5 (sem OS)
    ('Paulo Henrique Dias','66677788899', '47991110006', 'Rua São Paulo, 2010 - Indaial/SC');         -- 6

INSERT INTO VEICULOS (ID_CLIENTE, PLACA, MODELO, COR, ANO, DEFEITO) VALUES
    (1, 'QJX1A23', 'Chevrolet Onix',     'Prata',    2019, 'Barulho na suspensão dianteira'),  -- 1
    (1, 'RKD4B56', 'Hyundai HB20',       'Branco',   2021, 'Revisão dos 40 mil km'),           -- 2
    (2, 'MFT7C89', 'Volkswagen Gol',     'Preto',    2015, 'Carro não dá partida'),            -- 3
    (3, 'QZP2D34', 'Toyota Corolla',     'Cinza',    2020, 'Freio rangendo'),                  -- 4
    (4, 'PLW5E67', 'Fiat Strada',        'Vermelho', 2018, 'Motor esquentando'),               -- 5
    (4, 'OKA8F90', 'Honda Civic',        'Preto',    2017, 'Revisão dos 10 mil km'),           -- 6
    (5, 'SBC3G12', 'Renault Kwid',       'Branco',   2022, NULL),                              -- 7 (nunca teve OS)
    (6, 'NHM6H45', 'Chevrolet Onix',     'Azul',     2016, 'Embreagem patinando');             -- 8

INSERT INTO MECANICO (NOME, ENDERECO, ESPECIALIDADE) VALUES
    ('Carlos Pereira',  'Rua Alberto Stein, 50 - Blumenau/SC',   'Motor'),                  -- 1
    ('José Santos',     'Rua Progresso, 120 - Blumenau/SC',      'Suspensão e Freios'),     -- 2
    ('Lucas Oliveira',  'Rua Hermann Huscher, 9 - Blumenau/SC',  'Elétrica'),               -- 3
    ('Rafael Martins',  'Rua Iguaçu, 640 - Blumenau/SC',         'Motor'),                  -- 4
    ('Diego Souza',     'Rua Fritz Koegler, 33 - Blumenau/SC',   'Câmbio e Embreagem'),     -- 5
    ('André Lima',      'Rua Pomerode, 715 - Indaial/SC',        'Suspensão e Freios'),     -- 6
    ('Tiago Ramos',     'Rua Belém, 18 - Gaspar/SC',             'Elétrica');               -- 7 (sem equipe)

INSERT INTO EQUIPE (NOME_EQUIPE) VALUES
    ('Motor e Elétrica'),   -- 1
    ('Chassi'),             -- 2
    ('Revisão');            -- 3

INSERT INTO EQUIPE_MECANICO (ID_MECANICO, ID_EQUIPE) VALUES
    (1, 1), (4, 1), (3, 1),     -- Motor e Elétrica: Carlos, Rafael, Lucas
    (2, 2), (6, 2), (5, 2),     -- Chassi: José, André, Diego
    (1, 3), (3, 3);             -- Revisão: Carlos e Lucas (também estão na equipe 1)

INSERT INTO SERVICOS (TIPO, DESCRICAO, VALOR) VALUES
    ('REVISAO',  'Revisão dos 10 mil km',              250.00),  -- 1
    ('REVISAO',  'Revisão dos 40 mil km',              480.00),  -- 2
    ('CONSERTO', 'Troca de pastilhas de freio',        120.00),  -- 3
    ('CONSERTO', 'Troca de amortecedores',             300.00),  -- 4
    ('CONSERTO', 'Diagnóstico elétrico',               150.00),  -- 5
    ('CONSERTO', 'Troca do kit de embreagem',          450.00),  -- 6
    ('CONSERTO', 'Reparo do sistema de arrefecimento', 280.00),  -- 7
    ('CONSERTO', 'Alinhamento e balanceamento',         90.00),  -- 8
    ('CONSERTO', 'Retífica de motor',                 2500.00);  -- 9 (nunca usado)

INSERT INTO PECA_CONSERTO (DESCRICAO, MODELO, VALOR) VALUES
    ('Óleo de motor 5W30 (1 L)',      'Universal',      45.00),  -- 1
    ('Filtro de óleo',                'Onix / HB20',    38.00),  -- 2
    ('Pastilha de freio dianteira',   'Corolla',       210.00),  -- 3
    ('Amortecedor dianteiro',         'Onix',          380.00),  -- 4
    ('Bateria 60 Ah',                 'Universal',     520.00),  -- 5 (custava 499,00 em set/2026)
    ('Kit de embreagem',              'Onix',          890.00),  -- 6
    ('Bomba d''água',                 'Strada',        340.00),  -- 7
    ('Filtro de ar',                  'Universal',      55.00),  -- 8
    ('Jogo de velas de ignição',      'Gol',           160.00);  -- 9 (nunca usado)

INSERT INTO ORDEM_SERVICO (ID_VEICULO, ID_EQUIPE, DT_EMISSAO, DT_PREVISTA, DT_CONCLUSAO, STATUS) VALUES
    (2, 3, '2026-08-04', '2026-08-06', '2026-08-05', 'CONCLUIDA'),               -- 1  HB20 da Ana
    (1, 2, '2026-09-10', '2026-09-15', '2026-09-18', 'CONCLUIDA'),               -- 2  Onix da Ana (3 dias de atraso)
    (3, 1, '2026-09-22', '2026-09-23', '2026-09-23', 'CONCLUIDA'),               -- 3  Gol do Marcos
    (4, 2, '2026-10-05', '2026-10-07', '2026-10-06', 'CONCLUIDA'),               -- 4  Corolla da Juliana
    (5, 1, '2026-10-20', '2026-10-25', '2026-10-30', 'CONCLUIDA'),               -- 5  Strada do Ricardo (5 dias de atraso)
    (6, 3, '2026-11-03', '2026-11-05', NULL,         'CANCELADA'),               -- 6  Civic do Ricardo (não autorizou)
    (8, 2, '2026-11-18', '2026-11-24', NULL,         'EM_EXECUCAO'),             -- 7  Onix do Paulo (prazo vencido)
    (1, 3, '2026-11-24', '2026-11-30', NULL,         'AUTORIZADA'),              -- 8  Onix da Ana voltou para revisão
    (4, 1, '2026-11-27', NULL,         NULL,         'AGUARDANDO_AUTORIZACAO'),  -- 9  Corolla: orçamento em elaboração
    (3, 1, '2026-11-26', '2026-12-02', NULL,         'EM_EXECUCAO');             -- 10 Gol do Marcos voltou

-- Mão de obra de cada OS (valor cobrado = valor de tabela na época)
INSERT INTO SERVICOS_APLICADOS (OS_ID, ID_SERVICO, VALOR_COBRADO) VALUES
    (1,  2, 480.00),
    (2,  4, 300.00),
    (2,  8,  90.00),
    (3,  5, 150.00),
    (4,  3, 120.00),
    (4,  8,  90.00),
    (5,  7, 280.00),
    (6,  1, 250.00),   -- orçamento da OS cancelada
    (7,  6, 450.00),
    (8,  1, 250.00),
    (10, 5, 150.00);
    -- OS 9 ainda sem nenhum serviço lançado

-- Peças de cada OS
INSERT INTO ORDEM_PECAS (OS_ID, ID_PECA, QTDE, VALOR_UNITARIO) VALUES
    (1, 1, 4,  45.00),
    (1, 2, 1,  38.00),
    (1, 8, 1,  55.00),
    (2, 4, 2, 380.00),
    (3, 5, 1, 499.00),   -- preço antigo da bateria
    (4, 3, 1, 210.00),
    (5, 7, 1, 340.00),
    (7, 6, 1, 890.00),
    (8, 1, 4,  45.00),
    (8, 2, 1,  38.00);
GO


/* ---------------------------------------------------------------------
   TESTES DAS CONSTRAINTS (opcional)
   Descomente uma linha por vez: cada uma DEVE dar erro.
   --------------------------------------------------------------------- */
-- Placa repetida -> viola UQ_VEICULOS_PLACA
-- INSERT INTO VEICULOS (ID_CLIENTE, PLACA, MODELO) VALUES (2, 'QJX1A23', 'Fiat Uno');

-- OS concluída sem data de conclusão -> viola CK_OS_CONCLUSAO
-- INSERT INTO ORDEM_SERVICO (ID_VEICULO, ID_EQUIPE, STATUS) VALUES (7, 1, 'CONCLUIDA');

-- Status inexistente -> viola CK_OS_STATUS
-- INSERT INTO ORDEM_SERVICO (ID_VEICULO, ID_EQUIPE, STATUS) VALUES (7, 1, 'PAUSADA');

-- Conclusão antes da emissão -> viola CK_OS_DATAS
-- INSERT INTO ORDEM_SERVICO (ID_VEICULO, ID_EQUIPE, DT_EMISSAO, DT_CONCLUSAO, STATUS) VALUES (7, 1, '2026-11-10', '2026-11-01', 'CONCLUIDA');

-- Mesma peça lançada duas vezes na mesma OS -> viola UQ_OP_PAR (some a quantidade na linha existente)
-- INSERT INTO ORDEM_PECAS (OS_ID, ID_PECA, QTDE, VALOR_UNITARIO) VALUES (1, 1, 1, 45.00);

-- Quantidade zero -> viola CK_OP_QTDE
-- INSERT INTO ORDEM_PECAS (OS_ID, ID_PECA, QTDE, VALOR_UNITARIO) VALUES (9, 1, 0, 45.00);

-- Mecânico na mesma equipe duas vezes -> viola UQ_EM_PAR
-- INSERT INTO EQUIPE_MECANICO (ID_MECANICO, ID_EQUIPE) VALUES (1, 1);
