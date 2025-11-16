-- schema_officina.sql
-- Script para PostgreSQL: cria schema, tabelas e dados de teste para o projeto "Oficina"

CREATE SCHEMA IF NOT EXISTS oficina;
SET search_path = oficina;

-- Tabelas principais

CREATE TABLE clientes (
    cliente_id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    cpf VARCHAR(14) UNIQUE,
    email VARCHAR(120),
    telefone VARCHAR(30),
    endereco TEXT,
    data_cadastro DATE DEFAULT CURRENT_DATE
);

CREATE TABLE veiculos (
    veiculo_id SERIAL PRIMARY KEY,
    cliente_id INT NOT NULL REFERENCES clientes(cliente_id) ON DELETE CASCADE,
    placa VARCHAR(10) NOT NULL UNIQUE,
    marca VARCHAR(50),
    modelo VARCHAR(50),
    ano SMALLINT,
    odometro INT,
    observacoes TEXT
);

CREATE TABLE mecanicos (
    mecanico_id SERIAL PRIMARY KEY,
    nome VARCHAR(120) NOT NULL,
    especialidade VARCHAR(80),
    data_admissao DATE,
    salario NUMERIC(10,2)
);

CREATE TABLE servicos_catalogo (
    servico_id SERIAL PRIMARY KEY,
    codigo VARCHAR(20) UNIQUE NOT NULL,
    descricao VARCHAR(255) NOT NULL,
    tempo_est_hours NUMERIC(5,2),
    preco_mo NUMERIC(10,2) NOT NULL
);

CREATE TABLE pecas (
    peca_id SERIAL PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    fabricante VARCHAR(100),
    preco_unit NUMERIC(10,2) NOT NULL,
    estoque INT DEFAULT 0
);

CREATE TABLE ordens_servico (
    os_id SERIAL PRIMARY KEY,
    veiculo_id INT NOT NULL REFERENCES veiculos(veiculo_id) ON DELETE CASCADE,
    data_abertura TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    data_fechamento TIMESTAMP,
    status VARCHAR(30) DEFAULT 'ABERTO',
    problema_relato TEXT,
    observacoes TEXT
);

CREATE TABLE os_mecanicos (
    os_id INT NOT NULL REFERENCES ordens_servico(os_id) ON DELETE CASCADE,
    mecanico_id INT NOT NULL REFERENCES mecanicos(mecanico_id) ON DELETE RESTRICT,
    horas_trabalhadas NUMERIC(6,2) DEFAULT 0,
    PRIMARY KEY (os_id, mecanico_id)
);

CREATE TABLE os_servicos (
    os_servico_id SERIAL PRIMARY KEY,
    os_id INT NOT NULL REFERENCES ordens_servico(os_id) ON DELETE CASCADE,
    servico_id INT NOT NULL REFERENCES servicos_catalogo(servico_id) ON DELETE RESTRICT,
    preco_aplicado NUMERIC(10,2) NOT NULL,
    quantidade INT DEFAULT 1,
    comentario TEXT
);

CREATE TABLE os_pecas (
    os_peca_id SERIAL PRIMARY KEY,
    os_id INT NOT NULL REFERENCES ordens_servico(os_id) ON DELETE CASCADE,
    peca_id INT NOT NULL REFERENCES pecas(peca_id) ON DELETE RESTRICT,
    quantidade INT NOT NULL DEFAULT 1,
    preco_unit_aplicado NUMERIC(10,2) NOT NULL
);

CREATE TABLE faturas (
    fatura_id SERIAL PRIMARY KEY,
    os_id INT NOT NULL REFERENCES ordens_servico(os_id) UNIQUE ON DELETE CASCADE,
    data_emissao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    valor_total NUMERIC(12,2) DEFAULT 0,
    pago BOOLEAN DEFAULT FALSE,
    metodo_pagamento VARCHAR(50)
);

CREATE TABLE fatura_itens (
    fatura_item_id SERIAL PRIMARY KEY,
    fatura_id INT NOT NULL REFERENCES faturas(fatura_id) ON DELETE CASCADE,
    descricao VARCHAR(255) NOT NULL,
    quantidade INT NOT NULL DEFAULT 1,
    preco_unit NUMERIC(10,2) NOT NULL,
    subtotal NUMERIC(12,2) GENERATED ALWAYS AS (quantidade * preco_unit) STORED
);

-- Índices
CREATE INDEX idx_veiculos_cliente ON veiculos(cliente_id);
CREATE INDEX idx_os_veiculo ON ordens_servico(veiculo_id);
CREATE INDEX idx_os_status ON ordens_servico(status);
CREATE INDEX idx_pecas_estoque ON pecas(estoque);

-- ============================
-- Inserts de teste
-- ============================
INSERT INTO clientes (nome, cpf, email, telefone, endereco)
VALUES
('João Silva', '111.222.333-44', 'joao@example.com', '81991234000', 'Rua A, 100, Recife'),
('Maria Oliveira', '222.333.444-55', 'maria@example.com', '81998765000', 'Av. B, 200, Recife'),
('Carlos Souza', '333.444.555-66', 'carlos@example.com', '81990011222', 'R. C, 50, Olinda');

INSERT INTO veiculos (cliente_id, placa, marca, modelo, ano, odometro)
VALUES
(1, 'ABC1A23', 'Fiat', 'Uno', 2010, 120000),
(1, 'XYZ2B45', 'Honda', 'Civic', 2015, 80000),
(2, 'MNO3C67', 'Toyota', 'Corolla', 2018, 45000);

INSERT INTO mecanicos (nome, especialidade, data_admissao, salario)
VALUES
('Raimundo Silva', 'Injeção eletrônica', '2019-03-01', 2500.00),
('Ana Costa', 'Suspensão e freios', '2020-06-15', 2800.00),
('Pedro Lima', 'Motor e câmbio', '2018-01-10', 3000.00);

INSERT INTO servicos_catalogo (codigo, descricao, tempo_est_hours, preco_mo)
VALUES
('S001', 'Troca de óleo e filtro', 1.5, 120.00),
('S002', 'Alinhamento e balanceamento', 1.0, 90.00),
('S003', 'Revisão geral', 3.5, 350.00),
('S004', 'Troca de pastilhas de freio', 2.0, 200.00);

INSERT INTO pecas (nome, fabricante, preco_unit, estoque)
VALUES
('Filtro de óleo', 'FiltroFácil', 25.00, 20),
('Óleo 5W30 1L', 'LubriMax', 40.00, 50),
('Pastilha de freio Dianteira', 'SafeBrakes', 120.00, 10),
('Velas de ignição (jogo)', 'Ignite', 80.00, 5);

INSERT INTO ordens_servico (veiculo_id, data_abertura, status, problema_relato)
VALUES
(1, '2025-11-01 09:00:00', 'CONCLUIDO', 'Barulho no motor'),
(2, '2025-11-10 10:30:00', 'EM_ANDAMENTO', 'Vibração ao acelerar'),
(3, '2025-11-12 08:15:00', 'ABERTO', 'Troca de óleo e revisão');

INSERT INTO os_mecanicos (os_id, mecanico_id, horas_trabalhadas) VALUES
(1, 3, 5.0),
(1, 1, 1.5),
(2, 2, 2.0);

INSERT INTO os_servicos (os_id, servico_id, preco_aplicado, quantidade, comentario) VALUES
(1, 3, 350.00, 1, 'Revisão completa'),
(1, 1, 120.00, 1, 'Troca de óleo'),
(2, 2, 90.00, 1, 'Alinhamento e balanceamento');

INSERT INTO os_pecas (os_id, peca_id, quantidade, preco_unit_aplicado) VALUES
(1, 1, 1, 25.00),
(1, 2, 4, 40.00),
(2, 3, 2, 120.00);

-- Faturas e itens
INSERT INTO faturas (os_id, data_emissao, pago, metodo_pagamento) VALUES (1, '2025-11-01 12:00:00', TRUE, 'Cartão');
INSERT INTO faturas (os_id, data_emissao, pago, metodo_pagamento) VALUES (2, '2025-11-10 13:00:00', FALSE, NULL);

-- Preencher fatura_itens para fatura da OS 1
WITH f1 AS (SELECT fatura_id FROM faturas WHERE os_id = 1 LIMIT 1)
INSERT INTO fatura_itens (fatura_id, descricao, quantidade, preco_unit)
SELECT f1.fatura_id, sc.descricao, os_servicos.quantidade, os_servicos.preco_aplicado
FROM os_servicos JOIN servicos_catalogo sc USING (servico_id), f1
WHERE os_servicos.os_id = 1;

WITH f1 AS (SELECT fatura_id FROM faturas WHERE os_id = 1 LIMIT 1)
INSERT INTO fatura_itens (fatura_id, descricao, quantidade, preco_unit)
SELECT f1.fatura_id, p.nome, os_pecas.quantidade, os_pecas.preco_unit_aplicado
FROM os_pecas JOIN pecas p USING (peca_id), f1
WHERE os_pecas.os_id = 1;

UPDATE faturas SET valor_total = COALESCE((
    SELECT SUM(subtotal) FROM fatura_itens WHERE fatura_itens.fatura_id = faturas.fatura_id
),0) WHERE os_id = 1;

-- Itens para fatura OS 2
WITH f2 AS (SELECT fatura_id FROM faturas WHERE os_id = 2 LIMIT 1)
INSERT INTO fatura_itens (fatura_id, descricao, quantidade, preco_unit)
SELECT f2.fatura_id, sc.descricao, os_servicos.quantidade, os_servicos.preco_aplicado
FROM os_servicos JOIN servicos_catalogo sc USING (servico_id), f2
WHERE os_servicos.os_id = 2;

WITH f2 AS (SELECT fatura_id FROM faturas WHERE os_id = 2 LIMIT 1)
INSERT INTO fatura_itens (fatura_id, descricao, quantidade, preco_unit)
SELECT f2.fatura_id, p.nome, os_pecas.quantidade, os_pecas.preco_unit_aplicado
FROM os_pecas JOIN pecas p USING (peca_id), f2
WHERE os_pecas.os_id = 2;

UPDATE faturas SET valor_total = COALESCE((
    SELECT SUM(subtotal) FROM fatura_itens WHERE fatura_itens.fatura_id = faturas.fatura_id
),0) WHERE os_id = 2;
