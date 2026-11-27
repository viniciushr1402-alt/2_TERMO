USE smartcoffee_procedures_vini;

-- 1. Function calcular_total_item
DELIMITER $$
CREATE FUNCTION calcular_total_item(p_qtd INT, p_preco_unit DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_qtd * p_preco_unit;
END$$

-- 2. Function classificar_fidelidade
CREATE FUNCTION classificar_fidelidade(p_pontos INT)
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    IF p_pontos >= 150 THEN
        RETURN 'OURO';
    ELSEIF p_pontos >= 80 THEN
        RETURN 'PRATA';
    ELSE
        RETURN 'BRONZE';
    END IF;
END$$

-- 3. Function calcular_desconto
CREATE FUNCTION calcular_desconto(p_valor DECIMAL(10,2), p_nivel VARCHAR(20))
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    IF p_nivel = 'OURO' THEN
        RETURN ROUND(p_valor * 0.15, 2);
    ELSEIF p_nivel = 'PRATA' THEN
        RETURN ROUND(p_valor * 0.08, 2);
    ELSE
        RETURN 0.00;
    END IF;
END$$

-- 4. Function situacao_estoque
CREATE FUNCTION situacao_estoque(p_quantidade INT)
RETURNS VARCHAR(25)
DETERMINISTIC
BEGIN
    IF p_quantidade = 0 THEN
        RETURN 'SEM ESTOQUE';
    ELSEIF p_quantidade <= 5 THEN
        RETURN 'ESTOQUE BAIXO';
    ELSE
        RETURN 'ESTOQUE NORMAL';
    END IF;
END$$
DELIMITER ;

-- 5. Testar todas em SELECT
SELECT 
    calcular_total_item(2, 13.90) AS total_item,
    classificar_fidelidade(150) AS fidelidade,
    calcular_desconto(100.00, classificar_fidelidade(150)) AS desconto,
    situacao_estoque(4) AS situacao;

SELECT 
    c.nome,
    c.pontos_fidelidade,
    classificar_fidelidade(c.pontos_fidelidade) AS nivel
FROM cliente c;

SELECT 
    p.nome,
    p.preco,
    e.quantidade,
    situacao_estoque(e.quantidade) AS status_estoque
FROM produto p
JOIN estoque e ON p.id_produto = e.id_produto;

-- 6. Criar auditoria_preco
CREATE TABLE auditoria_preco (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    preco_antigo DECIMAL(10,2) NOT NULL,
    preco_novo DECIMAL(10,2) NOT NULL,
    usuario VARCHAR(100),
    data_alteracao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 7. Trigger AFTER UPDATE de preço
DELIMITER $$
CREATE TRIGGER trg_auditoria_preco_after_update
AFTER UPDATE ON produto
FOR EACH ROW
BEGIN
    IF OLD.preco <> NEW.preco THEN
        INSERT INTO auditoria_preco (id_produto, preco_antigo, preco_novo, usuario)
        VALUES (NEW.id_produto, OLD.preco, NEW.preco, CURRENT_USER());
    END IF;
END$$

-- 8. Trigger BEFORE UPDATE impedindo estoque negativo
CREATE TRIGGER trg_impedir_estoque_negativo
BEFORE UPDATE ON estoque
FOR EACH ROW
BEGIN
    IF NEW.quantidade < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: A quantidade em estoque não pode ser negativa.';
    END IF;
END$$
DELIMITER ;

-- 9. Criar log_exclusao_produto
CREATE TABLE log_exclusao_produto (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    nome VARCHAR(120) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    usuario VARCHAR(100),
    data_exclusao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 10. Trigger AFTER DELETE
DELIMITER $$
CREATE TRIGGER trg_log_exclusao_produto
AFTER DELETE ON produto
FOR EACH ROW
BEGIN
    INSERT INTO log_exclusao_produto (id_produto, nome, preco, usuario)
    VALUES (OLD.id_produto, OLD.nome, OLD.preco, CURRENT_USER());
END$$
DELIMITER ;

-- 11. Demonstrar operação bloqueada
UPDATE estoque SET quantidade = -2 WHERE id_produto = 1;

-- 12. Demonstrar histórico gerado automaticamente
UPDATE produto SET preco = 9.50 WHERE id_produto = 1;
SELECT * FROM auditoria_preco;

INSERT INTO produto (id_categoria, nome, preco) VALUES (1, 'Café Coado', 6.00);
DELETE FROM produto WHERE nome = 'Café Coado';
SELECT * FROM log_exclusao_produto;

-- 13. SHOW TRIGGERS
SHOW TRIGGERS;

-- 14. SHOW CREATE TRIGGER
SHOW CREATE TRIGGER trg_auditoria_preco_after_update;
SHOW CREATE TRIGGER trg_impedir_estoque_negativo;
SHOW CREATE TRIGGER trg_log_exclusao_produto;

-- 15. Explique: Function x Procedure x View x Trigger
/*
- Function: Rotina que recebe parâmetros, executa cálculos ou regras e retorna obrigatoriamente um único valor escalar. Pode ser usada dentro de comandos SELECT, WHERE e UPDATE.
- Procedure: Rotina que agrupa várias instruções SQL e regras de negócio complexas (incluindo INSERT, UPDATE, DELETE e transações). É executada via comando CALL e pode usar parâmetros IN, OUT e INOUT.
- View: Consulta SQL salva no banco que funciona como uma tabela virtual. Não armazena dados fisicamente, servindo para simplificar joins complexos e restringir acesso a colunas.
- Trigger: Gatilho executado automaticamente pelo banco de dados antes (BEFORE) ou depois (AFTER) de eventos INSERT, UPDATE ou DELETE em uma tabela, usado para auditoria e validações automáticas.
*/

-- 16. Cite 3 regras em que CHECK/UNIQUE/FK seriam melhores que Trigger
/*
1. CHECK: Impedir que o preço do produto seja menor ou igual a zero (CHECK (preco > 0)) ou que a quantidade em estoque seja negativa (CHECK (quantidade >= 0)), pois a validação nativa da tabela é mais rápida e simples.
2. UNIQUE: Impedir o cadastro de dois clientes com o mesmo e-mail (email VARCHAR(120) UNIQUE), pois o índice nativo garante unicidade com melhor desempenho e segurança contra concorrência.
3. FOREIGN KEY: Impedir que um item_pedido seja inserido com um id_produto inexistente (FOREIGN KEY (id_produto) REFERENCES produto(id_produto)), garantindo integridade referencial diretamente pelo motor do banco.
*/

-- DESAFIO: crie uma automação própria e justifique a escolha do recurso.
DELIMITER $$
CREATE TRIGGER trg_baixar_estoque_item_pedido
AFTER INSERT ON item_pedido
FOR EACH ROW
BEGIN
    UPDATE estoque
    SET quantidade = quantidade - NEW.quantidade
    WHERE id_produto = NEW.id_produto;
END$$
DELIMITER ;

/*
Justificativa: A Trigger AFTER INSERT na tabela item_pedido garante que toda vez que um produto for adicionado a um pedido, o estoque seja reduzido automaticamente sem depender da aplicação ou de uma chamada manual de procedure. Além disso, se a quantidade vendida for maior que o saldo disponível, a constraint CHECK (quantidade >= 0) e a trigger do exercício 8 bloqueiam a operação automaticamente.
*/




-- Active: 1788435082238@@127.0.0.1@3308@smartcoffee_procedures_vini
USE smartcoffee_procedures_vini;

-- Exemplos de utilização:
-- - Calculo de frete (valor do frete)
-- - Escola (classificar médias com aprovado e reprovado)
-- - Financeiro (calcular juros - valor corrigido)
-- - Estoque (situação estoque - opções de checagem)

-- EX 0: Estrutura básica (modelo)
/*
DELIMITER $$
CREATE FUNCTION nome_funcao(parametro TIPO)
RETURNS TIPO_DE_RETORNO
DETERMINISTIC
BEGIN
    -- PROCESSAMENTO
    RETURN VALOR;
END $$
DELIMITER ;
*/
-- Obs: RETURNS: informa qual tipo será devolvido. RETURN informa o resultado devolvido

-- EX 1: Total de Item
DROP FUNCTION IF EXISTS calcular_total_item;
DELIMITER $$
CREATE FUNCTION calcular_total_item
(p_preco DECIMAL(10,2), p_quantidade INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_preco * p_quantidade;
END $$
DELIMITER ;

-- OBS: Agora a função pode ser usada como se fosse uma função nativa
-- Apresentar o resultado da FUNCTION
SELECT nome, preco, calcular_total_item(preco, 3) AS Total_3_Unidades
FROM produto;

-- EX 2: COM DECISÃO - BASE EM FIDELIDADE
DROP FUNCTION IF EXISTS classificar_fidelidade;
DELIMITER $$
CREATE FUNCTION classificar_fidelidade
(p_pontos INT)
RETURNS varchar(20)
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
DELIMITER ;

SELECT nome, pontos_fidelidade, classificar_fidelidade(pontos_fidelidade) AS Nível
FROM cliente;

-- EX 3: EXEMPLO COM VARIÁVEL LOCAL
DROP FUNCTION IF EXISTS calcular_desconto;
DELIMITER $$
CREATE FUNCTION calcular_desconto
(
    p_valor DECIMAL(10,2),
    p_pontos INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL(5,2);
    IF p_pontos >= 500 THEN
        SET v_percentual = 0.10;
    ELSEIF p_pontos >= 200 THEN
        SET v_percentual = 0.05;
    ELSE
        SET v_percentual = 0;
    END IF;
    RETURN p_valor * v_percentual;
END $$
DELIMITER ;

-- OBS: DETERMINISTIC?
-- Uma função marcada como DETERMINISTIC declara que, para os mesmos valores de entrada, o resultado será o mesmo.

-- Comparações entre FUNCTION x PROCEDURE x VIEW
-- VIEW: SELECT ... FROM view - consulta reutilizável - vw_pedidos_abertos
-- PROCEDURE: CALL ... - processo com várias etapas - registrar_pedido
-- FUNCTION: dentro da expressão / SELECT - cálculo ou classificação - calcular_desconto

-- ATIVIDADE AMPLIADA - AULAS 14 E 15

-- 1. Function calcular_total_item

-- 2. Function classificar_fidelidade

-- 3. Function calcular_desconto

-- 4. Function situacao_estoque

-- 5. Testar todas em SELECT