
-- EX 1: Total de Item

DROP FUNCTION IF EXISTS calcular_salario_hora;
DELIMITER $$
CREATE FUNCTION calcular_salario_hora
(p_valor_hora DECIMAL(10,2), p_horas_trabalhadas INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    RETURN p_valor_hora * p_horas_trabalhadas;
END $$
DELIMITER ;


-- EX 2: Classificar

DROP FUNCTION IF EXISTS classificar_desempenho;
DELIMITER $$
CREATE FUNCTION classificar_desempenho
(p_nota INT)
RETURNS varchar(20)
DETERMINISTIC
BEGIN
    IF p_nota >= 90 THEN
        RETURN 'EXCELENTE';
    ELSEIF p_nota >= 70 THEN
        RETURN 'BOM';
    ELSE
        RETURN 'INSUFICIENTE';
    END IF;
END $$
DELIMITER ;


-- EX 3: Desconto


DROP FUNCTION IF EXISTS calcular_bonus;
DELIMITER $$
CREATE FUNCTION calcular_bonus
(
    p_salario DECIMAL(10,2),
    p_metas_batidas INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
BEGIN
    DECLARE v_percentual DECIMAL(5,2);
    IF p_metas_batidas >= 10 THEN
        SET v_percentual = 0.20;
    ELSEIF p_metas_batidas >= 5 THEN
        SET v_percentual = 0.10;
    ELSE
        SET v_percentual = 0;
    END IF;
    RETURN p_salario * v_percentual;
END $$
DELIMITER ;

-- 4. 
DROP FUNCTION IF EXISTS situacao_estoque;
DELIMITER $$
CREATE FUNCTION situacao_estoque
(p_quantidade INT)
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
END $$
DELIMITER ;

-- 5. 
SELECT 
    calcular_total_item(13.90, 2) AS total_item,
    classificar_fidelidade(250) AS fidelidade,
    calcular_desconto(100.00, 250) AS desconto,
    situacao_estoque(4) AS situacao;

SELECT 
    c.nome,
    c.pontos_fidelidade,
    classificar_fidelidade(c.pontos_fidelidade) AS nivel,
    calcular_desconto(50.00, c.pontos_fidelidade) AS desconto_simulado
FROM cliente c;

SELECT 
    p.nome,
    p.preco,
    e.quantidade,
    situacao_estoque(e.quantidade) AS status_estoque
FROM produto p
JOIN estoque e ON p.id_produto = e.id_produto;




-- 6. 
CREATE TAble auditoria_preco (
    id_auditoria INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    preco_antigo DECIMAL(10,2) NOT NULL,
    preco_novo DECIMAL(10,2) NOT NULL,
    usuario VARCHAR(100),
    data_alteracao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- 7. 
DELIMITER $$
creATE TRIGGER trg_auditoria_preco_after_update
AFTER UPDATE ON produto
FOR EACH ROW
BEGIN
    IF OLD.preco <> NEW.preco THEN
        INSERT INTO auditoria_preco (id_produto, preco_antigo, preco_novo, usuario)
        VALUES (NEW.id_produto, OLD.preco, NEW.preco, CURRENT_USER());
    END IF;
END$$

-- 8.
CREATE TRIGGER trg_impedir_estoque_negativo
BEFORE UPDATE ON estoque
FOR EACH ROW
BEGIN
    IF NEW.quantidade < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Erro: A quantidade em estoque não pode ser negativa.';
        END IF;
END$$

-- 9.

CREATE TABLE log_exclusao_produto (
    id_log INT AUTO_INCREMENT PRIMARY KEY,
    id_produto INT NOT NULL,
    nome VARCHAR(120) NOT NULL,
    preco DECIMAL(10,2) NOT NULL,
    usuario VARCHAR(100),
    data_exclusao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);
-- 10.
DELIMITER $$
CREATE TRIGGER trg_log_exclusao_produto
AFTER DELETE ON produto
FOR EACH ROW
BEGIN
    INSERT INTO log_exclusao_produto (id_produto, nome, preco, usuario)
    VALUES (OLD.id_produto, OLD.nome, OLD.preco, CURRENT_USER());
END$$
DELIMITER ;

-- 11.

UPDATE estoque SET quantidade = 2 WHERE id_produto = 1;

-- 12.

UPDATE produto SET preco = 9.50 WHERE id_produto = 1;
SELECT * FROM auditoria_preco;

INSERT INTO produto (id_categoria, nome, preco) VALUES (1, 'Café Coado', 6.00);
DELETE FROM produto WHERE nome = 'Café Coado';
SELECT * FROM log_exclusao_produto;

-- 13. 
SHOW TRIGGERS;

-- 14. 
SHOW CREATE TRIGGER trg_auditoria_preco_after_update;
SHOW CREATE TRIGGER trg_impedir_estoque_negativo;
SHOW CREATE TRIGGER trg_log_exclusao_produto;