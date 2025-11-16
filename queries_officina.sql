-- queries_officina.sql
-- Queries de exemplo para demonstrar SELECT, WHERE, JOIN, HAVING, ORDER BY, expressões derivadas

-- 1) SELECT simples
-- Pergunta: Quais são os clientes cadastrados?
SELECT cliente_id, nome, cpf, email, telefone FROM clientes ORDER BY nome;

-- 2) WHERE (filtros)
-- Pergunta: Quais ordens de serviço estão com status 'ABERTO'?
SELECT os_id, veiculo_id, data_abertura, status, problema_relato
FROM ordens_servico
WHERE status = 'ABERTO';

-- 3) Atributos derivados (custo estimado por OS)
-- Pergunta: Qual o custo estimado de cada OS (mão de obra + peças)?
SELECT os.os_id,
       COALESCE(SUM(os_servicos.preco_aplicado * os_servicos.quantidade),0) AS total_mao_de_obra,
       COALESCE(SUM(os_pecas.preco_unit_aplicado * os_pecas.quantidade),0) AS total_pecas,
       COALESCE(SUM(os_servicos.preco_aplicado * os_servicos.quantidade),0) +
       COALESCE(SUM(os_pecas.preco_unit_aplicado * os_pecas.quantidade),0) AS custo_total_est
FROM ordens_servico os
LEFT JOIN os_servicos ON os.os_id = os_servicos.os_id
LEFT JOIN os_pecas ON os.os_id = os_pecas.os_id
GROUP BY os.os_id
ORDER BY custo_total_est DESC;

-- 4) ORDER BY
-- Pergunta: Veículos ordenados pelo odômetro (desc)
SELECT v.veiculo_id, v.placa, v.marca, v.modelo, v.odometro
FROM veiculos v
ORDER BY v.odometro DESC;

-- 5) HAVING (filtro após agrupamento)
-- Pergunta: Quais mecânicos já trabalharam em mais de 1 OS?
SELECT m.mecanico_id, m.nome, COUNT(om.os_id) AS num_os
FROM mecanicos m
JOIN os_mecanicos om ON m.mecanico_id = om.mecanico_id
GROUP BY m.mecanico_id, m.nome
HAVING COUNT(om.os_id) > 1;

-- 6) Junção complexa (detalhes da OS)
-- Pergunta: Mostrar detalhes da OS: cliente, veículo, mecânicos envolvidos e valor da fatura
SELECT os.os_id, c.nome AS cliente, v.placa, v.marca, v.modelo,
       STRING_AGG(DISTINCT m.nome, ', ') AS mecanicos,
       f.valor_total, f.pago, os.status, os.data_abertura
FROM ordens_servico os
JOIN veiculos v ON os.veiculo_id = v.veiculo_id
JOIN clientes c ON v.cliente_id = c.cliente_id
LEFT JOIN os_mecanicos om ON os.os_id = om.os_id
LEFT JOIN mecanicos m ON om.mecanico_id = m.mecanico_id
LEFT JOIN faturas f ON os.os_id = f.os_id
GROUP BY os.os_id, c.nome, v.placa, v.marca, v.modelo, f.valor_total, f.pago, os.status, os.data_abertura
ORDER BY os.data_abertura DESC;

-- 7) LIKE e BETWEEN
-- Pergunta: Buscar peças cujo nome contenha 'óleo'
SELECT p.peca_id, p.nome, p.fabricante, p.preco_unit
FROM pecas p
WHERE p.nome ILIKE '%óleo%';

-- Pergunta: Faturas emitidas entre duas datas
SELECT fatura_id, os_id, data_emissao, valor_total
FROM faturas
WHERE data_emissao BETWEEN '2025-11-01' AND '2025-11-30'
ORDER BY data_emissao;

-- 8) Agregação (COUNT e SUM)
-- Pergunta: Quantas ordens foram concluídas e qual o faturamento total em novembro/2025?
SELECT COUNT(*) AS ordens_concluidas, COALESCE(SUM(f.valor_total),0) AS faturamento_total
FROM ordens_servico os
JOIN faturas f ON os.os_id = f.os_id
WHERE os.status = 'CONCLUIDO' AND DATE_TRUNC('month', f.data_emissao) = DATE '2025-11-01';

-- 9) Custo estimado por mecânico (expressão derivada)
WITH preco_hora AS (
  SELECT AVG(preco_mo / NULLIF(tempo_est_hours,0)) AS preco_hora_medio FROM servicos_catalogo WHERE tempo_est_hours > 0
)
SELECT m.mecanico_id, m.nome,
       COALESCE(SUM(om.horas_trabalhadas),0) AS horas_total,
       COALESCE(SUM(om.horas_trabalhadas),0) * COALESCE(ph.preco_hora_medio, 50) AS custo_estimado_mecanico
FROM mecanicos m
LEFT JOIN os_mecanicos om ON m.mecanico_id = om.mecanico_id
CROSS JOIN preco_hora ph
GROUP BY m.mecanico_id, m.nome, ph.preco_hora_medio
ORDER BY custo_estimado_mecanico DESC;

-- 10) Top 5 peças mais usadas
SELECT p.peca_id, p.nome, SUM(op.quantidade) AS total_usado
FROM os_pecas op
JOIN pecas p ON op.peca_id = p.peca_id
GROUP BY p.peca_id, p.nome
ORDER BY total_usado DESC
LIMIT 5;
