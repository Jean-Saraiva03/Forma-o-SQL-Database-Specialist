/* =====================================================================
   E-COMMERCE — PARTE 3 (preparação). EVENTO AGENDADO
   ---------------------------------------------------------------------
   SGBD: MySQL 8 (testado no MySQL 8.0.46)

   Um EVENTO é uma tarefa que o próprio MySQL executa no horário
   programado, como um agendador de tarefas dentro do banco.
   Ele entra aqui para que o backup da Parte 3 tenha também esse tipo
   de objeto. O mysqldump só inclui eventos se receber --events.

   evt_expurgo_clientes_excluidos
     Uma vez por mês, apaga de CLIENTE_EXCLUIDO os registros de contas
     excluídas há mais de 5 anos. Os dados de ex-clientes não são
     guardados para sempre. (O prazo de 5 anos é uma regra de exemplo.
     O prazo real depende da política da empresa e da LGPD.)
   ===================================================================== */
USE ecommerce;

-- O agendador precisa estar ligado para o evento rodar. No MySQL 8
-- ele já vem ligado (ON). Para ligar: SET GLOBAL event_scheduler = ON;
SHOW VARIABLES LIKE 'event_scheduler';

DROP EVENT IF EXISTS evt_expurgo_clientes_excluidos;

CREATE EVENT evt_expurgo_clientes_excluidos
    ON SCHEDULE EVERY 1 MONTH
    STARTS (TIMESTAMP(CURRENT_DATE) + INTERVAL 1 DAY + INTERVAL 3 HOUR)   -- amanhã às 03:00
    COMMENT 'Remove registros de clientes excluídos há mais de 5 anos'
    DO
        DELETE FROM CLIENTE_EXCLUIDO
        WHERE  DATA_EXCLUSAO < NOW() - INTERVAL 5 YEAR;

-- Conferência
SELECT EVENT_NAME, STATUS, INTERVAL_VALUE, INTERVAL_FIELD, STARTS, EVENT_COMMENT
FROM   information_schema.EVENTS
WHERE  EVENT_SCHEMA = 'ecommerce';
