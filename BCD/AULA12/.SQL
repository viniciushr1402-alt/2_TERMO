/* ============================================================================
   SCRIPT UNIFICADO: PROJETOS DE BANCO DE DADOS (SENAI)
   CONTEÚDO:
     - PROJETO 1: Banco de Dados 360° (Central de Suporte de TI)
     - PROJETO 2: Aulas 14 e 15 - Functions e Triggers (SmartCoffee)
   ============================================================================ */


/* ############################################################################
   PROJETO 1: BANCO DE DADOS 360° - CENTRAL DE SUPORTE DE TI
   ############################################################################ */

/* ----------------------------------------------------------------------------
   1.1 DIAGNÓSTICO E REGRAS DE NEGÓCIO (DOCUMENTAÇÃO)
   ----------------------------------------------------------------------------
   - PROBLEMAS CORRIGIDOS NA ESTRUTURA ANTIGA (CHAMADO_TI):
     1. Redundância de dados: usuário, equipamento e técnico separados em
        tabelas próprias para evitar repetição a cada chamado.
     2. Grupos repetitivos: colunas 'problema1' e 'problema2' substituídas
        por uma descrição adequada.
   - REGRAS DE NEGÓCIO APLICADAS:
     * RN01/RN02: Usuário possui nome obrigatório e e-mail único (UNIQUE).
     * RN03: Equipamento possui patrimônio único (UNIQUE).
     * RN04 a RN07: Relacionamentos 1:N entre Usuário, Equipamento e Técnico com Chamado.
     * RN08: Técnico pode ser nulo (NULL) na abertura do chamado.
     * RN09: Status restrito a 'ABERTO', 'EM_ATENDIMENTO' ou 'FINALIZADO' (CHECK).
     * RN10: Data de abertura automática e descrição obrigatória.
   ---------------------------------------------------------------------------- */

/* ----------------------------------------------------------------------------
   1.2 DDL (CRIAÇÃO DO BANCO E TABELAS - SUPORTE DE TI)
   ---------------------------------------------------------------------------- */
DROP DATABASE IF EXISTS suporte_ti_360;
CREATE DATABASE suporte_ti_360;
USE suporte_ti_360;

CREATE TABLE USUARIO (
    id_usuario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE
);

CREATE TABLE EQUIPAMENTO (
    id_equipamento INT AUTO_INCREMENT PRIMARY KEY,
    patrimonio VARCHAR(30) NOT NULL UNIQUE,
    modelo VARCHAR(100) NOT NULL
);

CREATE TABLE TECNICO (
    id_tecnico INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    especialidade VARCHAR(80) NULL
);

CREATE TABLE CHAMADO (
    id_chamado INT AUTO_INCREMENT PRIMARY KEY,
    id_usuario INT NOT NULL,
    id_equipamento INT NOT NULL,
    id_tecnico INT NULL,
    data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    descricao VARCHAR(500) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ABERTO',
    CONSTRAINT fk_chamado_usuario FOREIGN KEY (id_usuario) REFERENCES USUARIO(id_usuario),
    CONSTRAINT fk_chamado_equipamento FOREIGN KEY (id_equipamento) REFERENCES EQUIPAMENTO(id_equipamento),
    CONSTRAINT fk_chamado_tecnico FOREIGN KEY (id_tecnico) REFERENCES TECNICO(id_tecnico),
    CONSTRAINT chk_status_chamado CHECK (status IN ('ABERTO', 'EM_ATENDIMENTO', 'FINALIZADO'))
);

/* ----------------------------------------------------------------------------
   1.3 NORMALIZAÇÃO E INDEXAÇÃO (3FN + ÍNDICES)
   ---------------------------------------------------------------------------- */
CREATE INDEX idx_chamado_status ON CHAMADO(status);
CREATE INDEX idx_chamado_data ON CHAMADO(data_abertura);

/* ----------------------------------------------------------------------------
   1.4 DML (INSERÇÃO DE DADOS DE TESTE)
   ---------------------------------------------------------------------------- */
INSERT INTO USUARIO (nome, email) VALUES 
('Ana Silva', 'ana.silva@techsupport.com'),
('Carlos Souza', 'carlos.souza@techsupport.com'),
('Mariana Costa', 'mariana.costa@techsupport.com');

INSERT INTO EQUIPAMENTO (patrimonio, modelo) VALUES 
('PAT-001', 'Notebook Dell Latitude 5420'),
('PAT-002', 'Desktop Lenovo ThinkCentre'),
('PAT-003', 'Monitor LG UltraWide 29');

INSERT INTO TECNICO (nome, especialidade) VALUES 
('Roberto Almeida', 'Redes e Infraestrutura'),
('Fernanda Lima', 'Hardware e Manutenção');

INSERT INTO CHAMADO (id_usuario, id_equipamento, id_tecnico, descricao, status) VALUES 
(1, 1, 2, 'Notebook não liga após queda de energia.', 'FINALIZADO'),
(2, 2, 1, 'Sem acesso à rede corporativa e pasta compartilhada.', 'EM_ATENDIMENTO'),
(3, 3, NULL, 'Monitor piscando intermitentemente.', 'ABERTO');

/* ----------------------------------------------------------------------------
   1.5 TCL (CONTROLE DE TRANSAÇÕES)
   ---------------------------------------------------------------------------- */
START TRANSACTION;

UPDATE CHAMADO 
SET id_tecnico = 2, 
    status = 'EM_ATENDIMENTO' 
WHERE id_chamado = 3 
  AND status = 'ABERTO';

COMMIT;

/* ----------------------------------------------------------------------------
   1.6 DQL (CONSULTAS E RELATÓRIOS)
   ---------------------------------------------------------------------------- */
SELECT 
    c.id_chamado AS ID,
    c.data_abertura AS Abertura,
    u.nome AS Solicitante,
    e.patrimonio AS Patrimonio,
    e.modelo AS Equipamento,
    COALESCE(t.nome, 'Aguardando Técnico') AS Tecnico_Responsavel,
    c.status AS Status,
    c.descricao AS Problema
FROM CHAMADO c
INNER JOIN USUARIO u ON c.id_usuario = u.id_usuario
INNER JOIN EQUIPAMENTO e ON c.id_equipamento = e.id_equipamento
LEFT JOIN TECNICO t ON c.id_tecnico = t.id_tecnico
ORDER BY c.data_abertura DESC;

SELECT 
    t.nome AS Tecnico,
    t.especialidade AS Especialidade,
    COUNT(c.id_chamado) AS Total_Chamados
FROM TECNICO t
LEFT JOIN CHAMADO c ON t.id_tecnico = c.id_tecnico
GROUP BY t.id_tecnico, t.nome, t.especialidade;



/* ############################################################################
   PROJETO 2: AULAS 14 E 15 - FUNCTIONS E TRIGGERS (SMARTCOFFEE)
   ############################################################################ */

/* ----------------------------------------------------------------------------
   2.1 ESTRUTURA BASE DO BANCO SMARTCOFFEE
   ---------------------------------------------------------------------------- */
DROP DATABASE IF EXISTS smartcoffee_db;
CREATE DATABASE smartcoffee_db;
USE smartcoffee_db;

CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    pontos_fidelidade INT NOT NULL DEFAULT 0
);

CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    preco DECIMAL(10,2) NOT NULL
);

CREATE TABLE estoque (
    id_estoque INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    CONSTRAINT fk_estoque_produto FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

INSERT INTO cliente (nome, email, pontos_fidelidade) VALUES
('Lucas Mendes', 'lucas@email.com', 620),
('Beatriz Alves', 'beatriz@email.com', 250),
('João Pedro', 'joao@email.com', 80);

INSERT INTO produto (nome, preco) VALUES
('Café Espresso Tradicional', 8.00),
('Cappuccino Cremoso', 12.50),
('Pão de Queijo Artesanal', 6.50);

INSERT INTO estoque (id_produto, quantidade) VALUES
(1, 50),
(2, 8),
(3, 0);

/* ----------------------------------------------------------------------------
   2.2 REQUISITOS 1 A 4: FUNCTIONS
   ---------------------------------------------------------------------------- */
DELIMITER $$

-- Req 1: Total do item
CREATE FUNCTION calcular_total_item(p_preco DECIMAL(10,2), p_quantidade INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_preco * p_quantidade;
END $$

-- Req 2: Classificação de fidelidade
CREATE FUNCTION classificar_fidelidade(p_pontos INT)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 500 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 200 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'BRONZE';
    END IF;
END $$

-- Req 3: Cálculo de desconto por pontos
CREATE FUNCTION calcular_desconto(p_valor DECIMAL(10,2), p_pontos INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL(5,2);
    IF p_pontos >= 500 THEN
        SET v_percentual = 0.10;
    ELSEIF p_pontos >= 200 THEN
        SET v_percentual = 0.05;
    ELSE
        SET v_percentual = 0.00;
    END IF;
    RETURN p_valor * v_percentual;
END $$

-- Req 4: Situação do estoque
CREATE FUNCTION situacao_estoque(p_qtd INT)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_qtd <= 0 THEN
        RETURN 'SEM ESTOQUE';
    ELSEIF p_qtd <= 10 THEN
        RETURN 'BAIXO';
    ELSE
        RETURN 'NORMAL';
    END IF;
END $$

DELIMITER ;

/* ----------------------------------------------------------------------------
   2.3 REQUISITO 5: CONSULTAS REAIS USANDO AS FUNCTIONS
   ---------------------------------------------------------------------------- */
SELECT id_produto, nome, preco, calcular_total_item(preco, 3) AS total_3_unidades
FROM produto;

SELECT nome, pontos_fidelidade,
       classificar_fidelidade(pontos_fidelidade) AS nivel_fidelidade,
       calcular_desconto(50.00, pontos_fidelidade) AS desconto_em_50_reais
FROM cliente;

SELECT p.nome AS produto, e.quantidade, situacao_estoque(e.quantidade) AS status_estoque
FROM estoque e
INNER JOIN produto p ON e.id_produto = p.id_produto;

/* ----------------------------------------------------------------------------
   2.4 REQUISITOS 6 A 9: TABELAS DE LOG/AUDITORIA E TRIGGERS
   ---------------------------------------------------------------------------- */
-- Req 6: Tabela de auditoria de preço
CREATE TABLE auditoria_preco (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    preco_anterior DECIMAL(10,2),
    preco_novo DECIMAL(10,2),
    alterado_em DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Req 9 (Parte A): Tabela de log de exclusão
CREATE TABLE log_exclusao_produto (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT,
    nome_produto VARCHAR(120),
    excluido_em DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER $$

-- Req 7: Trigger AFTER UPDATE para auditar preço
CREATE TRIGGER trg_produto_preco_update
AFTER UPDATE ON produto
FOR EACH ROW
BEGIN
    IF OLD.preco <> NEW.preco THEN
        INSERT INTO auditoria_preco (id_produto, preco_anterior, preco_novo)
        VALUES (NEW.id_produto, OLD.preco, NEW.preco);
    END IF;
END $$

-- Req 8: Trigger BEFORE UPDATE para bloquear estoque negativo
CREATE TRIGGER trg_estoque_before_update
BEFORE UPDATE ON estoque
FOR EACH ROW
BEGIN
    IF NEW.quantidade < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: Estoque não pode ficar negativo.';
    END IF;
END $$

-- Req 9 (Parte B): Trigger AFTER DELETE para log de exclusão
CREATE TRIGGER trg_produto_after_delete
AFTER DELETE ON produto
FOR EACH ROW
BEGIN
    INSERT INTO log_exclusao_produto (id_produto, nome_produto)
    VALUES (OLD.id_produto, OLD.nome);
END $$

DELIMITER ;

/* ----------------------------------------------------------------------------
   2.5 REQUISITOS 10, 11 E 12: TESTES PRÁTICOS E INSPEÇÃO
   ---------------------------------------------------------------------------- */
-- Req 10: Operação bloqueada (descomente a linha abaixo para testar o erro SIGNAL):
-- UPDATE estoque SET quantidade = -5 WHERE id_produto = 1;

-- Req 11: Histórico gerado automaticamente (Antes -> Mudança -> Depois)
SELECT id_produto, nome, preco AS preco_antes FROM produto WHERE id_produto = 1;
UPDATE produto SET preco = 9.50 WHERE id_produto = 1;
SELECT * FROM auditoria_preco ORDER BY id_auditoria DESC;

DELETE FROM estoque WHERE id_produto = 3;
DELETE FROM produto WHERE id_produto = 3;
SELECT * FROM log_exclusao_produto ORDER BY id_log DESC;

-- Req 12: Gerenciamento
SHOW TRIGGERS;
SHOW CREATE TRIGGER trg_produto_preco_update;

/* ----------------------------------------------------------------------------
   2.6 REQUISITOS 13, 14 E DESAFIO FINAL (RESPOSTAS TEÓRICAS)
   ----------------------------------------------------------------------------
   13. TRÊS SITUAÇÕES EM QUE CONSTRAINT É MELHOR QUE TRIGGER:
       a) Valores positivos (ex: preco > 0): CHECK é declarativo e mais rápido.
       b) Evitar e-mails duplicados: UNIQUE garante integridade direta via índice.
       c) Integridade entre tabelas: FOREIGN KEY evita registros órfãos nativamente.

   14. QUANDO USAR FUNCTION, PROCEDURE, VIEW E TRIGGER:
       - VIEW: Salvar consultas SELECT complexas como tabela virtual de leitura.
       - FUNCTION: Cálculos/classificações que retornam um único valor (RETURN)
         e podem ser usados dentro de SELECT/WHERE.
       - PROCEDURE: Processos completos de várias etapas chamados via CALL.
       - TRIGGER: Reação automática a eventos (INSERT/UPDATE/DELETE) para
         validação (BEFORE) ou auditoria/logs (AFTER).

   DESAFIO FINAL - AUTOMAÇÃO PARA O SMARTCOFFEE:
       - Proposta: Trigger AFTER UPDATE na tabela de pedidos que, ao mudar o
         status do pedido para 'FINALIZADO', soma automaticamente 1 ponto a
         cada R$ 1,00 gasto na coluna 'pontos_fidelidade' do cliente.
       - Justificativa: Deve ser uma TRIGGER porque reage automaticamente a
         uma mudança de estado na tabela e atualiza outra tabela sem retornar
         um valor escalar para consultas, garantindo que a pontuação nunca
         deixe de ser contabilizada.
   ---------------------------------------------------------------------------- */