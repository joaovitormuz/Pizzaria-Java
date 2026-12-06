
#DROP DATABASE db_pizzaria;
CREATE DATABASE db_pizzaria;
USE db_pizzaria;


CREATE TABLE Usuario (
 usuario_id INT AUTO_INCREMENT PRIMARY KEY,
 password VARCHAR(150) NOT NULL, last_login DATETIME NULL,
 is_superuser BOOLEAN NOT NULL DEFAULT FALSE,
 username VARCHAR(150) NOT NULL UNIQUE,
 first_name VARCHAR(150) NOT NULL DEFAULT '',
 last_name VARCHAR(150) NOT NULL DEFAULT '',
 email VARCHAR(254) NULL, is_staff BOOLEAN NOT NULL DEFAULT FALSE,
 is_active BOOLEAN NOT NULL DEFAULT TRUE,
 date_joined DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 nome VARCHAR(100) NOT NULL, numero_telefone VARCHAR(20) NOT NULL,
 endereco VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Cliente (
 usuario_id INT PRIMARY KEY,
 FOREIGN KEY (usuario_id) REFERENCES Usuario(usuario_id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE Funcionario (
 usuario_id INT PRIMARY KEY, salario DECIMAL(10,2) NOT NULL,
 disponibilidade BOOLEAN NOT NULL DEFAULT TRUE, funcao VARCHAR(100) NOT NULL,
 FOREIGN KEY (usuario_id) REFERENCES Usuario(usuario_id) ON DELETE CASCADE,
 CHECK (salario >= 0),
 CHECK (funcao IN ('Gerente','Atendente','Pizzaiolo','Auxiliar de Cozinha','Caixa'))
) ENGINE=InnoDB;

CREATE TABLE Entregador (
 usuario_id INT PRIMARY KEY, taxa_entrega DECIMAL(8,2) NOT NULL,
 disponibilidade BOOLEAN NOT NULL DEFAULT TRUE,
 FOREIGN KEY (usuario_id) REFERENCES Usuario(usuario_id) ON DELETE CASCADE,
 CHECK (taxa_entrega >= 0)
) ENGINE=InnoDB;

CREATE TABLE Pizzaria (
 pizzaria_id INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL,
 email VARCHAR(254) NOT NULL, numero_telefone VARCHAR(20) NOT NULL,
 endereco VARCHAR(255) NOT NULL, horario_funcionamento VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Ingrediente (
 ingrediente_id INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL,
 tipo VARCHAR(50) NOT NULL, unidade_medida VARCHAR(30) NOT NULL,
 CHECK (tipo IN ('massa','queijo','carne','vegetal','molho','tempero','outro')),
 CHECK (unidade_medida IN ('g','kg','ml','l','unidade'))
) ENGINE=InnoDB;

CREATE TABLE Produto (
 produto_id INT AUTO_INCREMENT PRIMARY KEY, nome VARCHAR(100) NOT NULL,
 descricao TEXT, categoria VARCHAR(50) NOT NULL, preco DECIMAL(10,2) NOT NULL,
 disponibilidade BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK (categoria IN ('pizza','bebida','sobremesa','acompanhamento')),
 CHECK (preco >= 0)
) ENGINE=InnoDB;

CREATE TABLE CaixaPizzaria (
 caixa_id INT AUTO_INCREMENT PRIMARY KEY, pizzaria_id INT NOT NULL UNIQUE,
 saldo_atual DECIMAL(12,2) NOT NULL DEFAULT 0,
 data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 data_atualizacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 FOREIGN KEY (pizzaria_id) REFERENCES Pizzaria(pizzaria_id) ON DELETE CASCADE,
 CHECK (saldo_atual >= 0)
) ENGINE=InnoDB;

CREATE TABLE Estoque (
 estoque_id INT AUTO_INCREMENT PRIMARY KEY, ingrediente_id INT NOT NULL UNIQUE,
 quantidade_estoque DECIMAL(10,3) NOT NULL, quantidade_minima DECIMAL(10,3) NOT NULL,
 data_atualizacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 FOREIGN KEY (ingrediente_id) REFERENCES Ingrediente(ingrediente_id) ON DELETE CASCADE,
 CHECK (quantidade_estoque >= 0), CHECK (quantidade_minima >= 0)
) ENGINE=InnoDB;

CREATE TABLE Pedido (
 pedido_id INT AUTO_INCREMENT PRIMARY KEY, cliente_id INT NOT NULL,
 data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 status VARCHAR(30) NOT NULL DEFAULT 'Pendente',
 preco_total DECIMAL(10,2) NOT NULL DEFAULT 0, tempo_estimado INT NULL,
 tipo_entrega VARCHAR(20) NOT NULL, endereco_entrega VARCHAR(255) NOT NULL DEFAULT '',
 estoque_baixado BOOLEAN NOT NULL DEFAULT FALSE,
 FOREIGN KEY (cliente_id) REFERENCES Cliente(usuario_id) ON DELETE RESTRICT,
 CHECK (status IN ('Pendente','Em preparação','Pronto','Em entrega','Concluído','Cancelado')),
 CHECK (tipo_entrega IN ('Entrega','Retirada')),
 CHECK (preco_total >= 0), CHECK (tempo_estimado IS NULL OR tempo_estimado >= 0)
) ENGINE=InnoDB;

CREATE TABLE ItemPedido (
 item_id INT AUTO_INCREMENT PRIMARY KEY, pedido_id INT NOT NULL, produto_id INT NOT NULL,
 quantidade INT NOT NULL, preco_unitario DECIMAL(10,2) NOT NULL, subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,
 FOREIGN KEY (pedido_id) REFERENCES Pedido(pedido_id) ON DELETE CASCADE,
 FOREIGN KEY (produto_id) REFERENCES Produto(produto_id) ON DELETE RESTRICT,
 CHECK (quantidade >= 1), CHECK (preco_unitario >= 0 AND subtotal >= 0)
) ENGINE=InnoDB;

CREATE TABLE Receita (
 receita_id INT AUTO_INCREMENT PRIMARY KEY, produto_id INT NOT NULL, ingrediente_id INT NOT NULL,
 unidade_medida VARCHAR(30) NOT NULL, quantidade_medida DECIMAL(10,3) NOT NULL,
 FOREIGN KEY (produto_id) REFERENCES Produto(produto_id) ON DELETE CASCADE,
 FOREIGN KEY (ingrediente_id) REFERENCES Ingrediente(ingrediente_id) ON DELETE CASCADE,
 UNIQUE (produto_id, ingrediente_id), CHECK (quantidade_medida >= 0)
) ENGINE=InnoDB;

CREATE TABLE Pagamento (
 pagamento_id INT AUTO_INCREMENT PRIMARY KEY, pedido_id INT NOT NULL UNIQUE,
 data_pagamento DATETIME NULL, valor DECIMAL(10,2) NOT NULL,
 metodo_pagamento VARCHAR(50) NOT NULL, status_pagamento VARCHAR(20) NOT NULL DEFAULT 'Pendente',
 FOREIGN KEY (pedido_id) REFERENCES Pedido(pedido_id) ON DELETE CASCADE,
 CHECK (valor >= 0),
 CHECK (metodo_pagamento IN ('Pix','Dinheiro','Cartão de crédito','Cartão de débito')),
 CHECK (status_pagamento IN ('Pendente','Aprovado','Recusado','Estornado'))
) ENGINE=InnoDB;

CREATE TABLE ProcessamentoPedido (
 processamento_id INT AUTO_INCREMENT PRIMARY KEY, pedido_id INT NOT NULL,
 funcionario_id INT NOT NULL, data_inicio DATETIME NOT NULL, data_fim DATETIME NULL,
 status_preparacao VARCHAR(30) NOT NULL DEFAULT 'Aguardando', observacao TEXT,
 FOREIGN KEY (pedido_id) REFERENCES Pedido(pedido_id) ON DELETE CASCADE,
 FOREIGN KEY (funcionario_id) REFERENCES Funcionario(usuario_id) ON DELETE RESTRICT,
 CHECK (status_preparacao IN ('Aguardando','Em preparação','Finalizado'))
) ENGINE=InnoDB;

CREATE TABLE Entrega (
 entrega_id INT AUTO_INCREMENT PRIMARY KEY, pedido_id INT NOT NULL UNIQUE,
 entregador_id INT NULL, endereco_entrega VARCHAR(255) NOT NULL,
 data_saida DATETIME NULL, data_entrega DATETIME NULL,
 status_entrega VARCHAR(30) NOT NULL DEFAULT 'Pendente', taxa_entrega DECIMAL(8,2) NOT NULL,
 FOREIGN KEY (pedido_id) REFERENCES Pedido(pedido_id) ON DELETE CASCADE,
 FOREIGN KEY (entregador_id) REFERENCES Entregador(usuario_id) ON DELETE RESTRICT,
 CHECK (status_entrega IN ('Pendente','Saiu para entrega','Entregue','Cancelada')),
 CHECK (taxa_entrega >= 0)
) ENGINE=InnoDB;

CREATE TABLE MovimentacaoCaixa (
 movimentacao_caixa_id INT AUTO_INCREMENT PRIMARY KEY, caixa_id INT NOT NULL,
 tipo VARCHAR(10) NOT NULL, origem VARCHAR(20) NOT NULL, descricao VARCHAR(255) NOT NULL,
 valor DECIMAL(12,2) NOT NULL, data_movimentacao DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
 funcionario_id INT NULL, pedido_id INT NULL,
 FOREIGN KEY (caixa_id) REFERENCES CaixaPizzaria(caixa_id) ON DELETE RESTRICT,
 FOREIGN KEY (funcionario_id) REFERENCES Funcionario(usuario_id) ON DELETE SET NULL,
 FOREIGN KEY (pedido_id) REFERENCES Pedido(pedido_id) ON DELETE SET NULL,
 CHECK (tipo IN ('Entrada','Saida')), CHECK (origem IN ('Pedido','Compra','Manual')), CHECK (valor >= 0)
) ENGINE=InnoDB;

CREATE TABLE MovimentacaoEstoque (
 movimentacao_estoque_id INT AUTO_INCREMENT PRIMARY KEY, ingrediente_id INT NOT NULL,
 tipo VARCHAR(20) NOT NULL, quantidade DECIMAL(10,3) NOT NULL, valor_pago DECIMAL(12,2) NOT NULL DEFAULT 0,
 data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP, descricao VARCHAR(255) NOT NULL DEFAULT '',
 funcionario_id INT NULL,
 FOREIGN KEY (ingrediente_id) REFERENCES Ingrediente(ingrediente_id) ON DELETE RESTRICT,
 FOREIGN KEY (funcionario_id) REFERENCES Funcionario(usuario_id) ON DELETE SET NULL,
 CHECK (tipo IN ('entrada','saida','ajuste')), CHECK (quantidade >= 0.001), CHECK (valor_pago >= 0)
) ENGINE=InnoDB;

-- DML: pelo menos cinco registros por tabela.
-- Usuarios 1-5 clientes, 6-10 funcionarios, 11-15 entregadores.
INSERT INTO Usuario (password,username,first_name,last_name,email,is_staff,nome,numero_telefone,endereco) VALUES
('hash_demo_1','ana.cliente','Ana','Souza','ana@email.com',0,'Ana Souza','35990000001','Rua A, 10 - Muzambinho/MG'),
('hash_demo_2','bruno.cliente','Bruno','Lima','bruno@email.com',0,'Bruno Lima','35990000002','Rua B, 20 - Muzambinho/MG'),
('hash_demo_3','carla.cliente','Carla','Mendes','carla@email.com',0,'Carla Mendes','35990000003','Rua C, 30 - Muzambinho/MG'),
('hash_demo_4','diego.cliente','Diego','Alves','diego@email.com',0,'Diego Alves','35990000004','Rua D, 40 - Muzambinho/MG'),
('hash_demo_5','elisa.cliente','Elisa','Rocha','elisa@email.com',0,'Elisa Rocha','35990000005','Rua E, 50 - Muzambinho/MG'),
('hash_demo_6','fabio.func','Fabio','Costa','fabio@email.com',1,'Fabio Costa','35990000006','Rua F, 60 - Muzambinho/MG'),
('hash_demo_7','gabi.func','Gabriela','Martins','gabi@email.com',1,'Gabriela Martins','35990000007','Rua G, 70 - Muzambinho/MG'),
('hash_demo_8','hugo.func','Hugo','Ribeiro','hugo@email.com',1,'Hugo Ribeiro','35990000008','Rua H, 80 - Muzambinho/MG'),
('hash_demo_9','iris.func','Iris','Freitas','iris@email.com',1,'Iris Freitas','35990000009','Rua I, 90 - Muzambinho/MG'),
('hash_demo_10','joao.func','Joao','Pedro','joao@email.com',1,'Joao Pedro','35990000010','Rua J, 100 - Muzambinho/MG'),
('hash_demo_11','katia.entrega','Katia','Nunes','katia@email.com',0,'Katia Nunes','35990000011','Rua K, 110 - Muzambinho/MG'),
('hash_demo_12','lucas.entrega','Lucas','Melo','lucas@email.com',0,'Lucas Melo','35990000012','Rua L, 120 - Muzambinho/MG'),
('hash_demo_13','marina.entrega','Marina','Reis','marina@email.com',0,'Marina Reis','35990000013','Rua M, 130 - Muzambinho/MG'),
('hash_demo_14','nicolas.entrega','Nicolas','Dias','nicolas@email.com',0,'Nicolas Dias','35990000014','Rua N, 140 - Muzambinho/MG'),
('hash_demo_15','olivia.entrega','Olivia','Ramos','olivia@email.com',0,'Olivia Ramos','35990000015','Rua O, 150 - Muzambinho/MG');

INSERT INTO Cliente VALUES (1),(2),(3),(4),(5);
INSERT INTO Funcionario VALUES
(6,2500,1,'Gerente'),(7,1900,1,'Atendente'),(8,2200,1,'Pizzaiolo'),
(9,1800,1,'Auxiliar de Cozinha'),(10,2000,1,'Caixa');
INSERT INTO Entregador VALUES (11,6,1),(12,6,1),(13,7,1),(14,5,1),(15,6.5,1);

INSERT INTO Pizzaria (nome,email,numero_telefone,endereco,horario_funcionamento) VALUES
('Pizzaria Paulista','Paulista@email.com','3535001001','Rua das Flores, 100 - Muzambinho/MG','18:00-23:00'),
('Pizzaria Mineira','Mineira@email.com','3535001002','Av. Central, 200 - Muzambinho/MG','18:00-23:30'),
('Pizzaria Italiana','Italiana@email.com','3535001003','Rua do Comercio, 30 - Guaxupe/MG','18:00-23:00'),
('Pizzaria Americana','Americana@email.com','3535001004','Rua Sao Paulo, 45 - Guaxupe/MG','18:00-00:00'),
('Pizzaria Europa','Europa@email.com','3535001005','Praca Matriz, 10 - Poços de Caldas/MG','18:00-23:00');

INSERT INTO Ingrediente (nome,tipo,unidade_medida) VALUES
('Mussarela','queijo','kg'),('Calabresa','carne','kg'),('Molho de tomate','molho','l'),
('Farinha de trigo','massa','kg'),('Tomate','vegetal','kg');

INSERT INTO Produto (nome,descricao,categoria,preco,disponibilidade) VALUES
('Pizza Calabresa','Calabresa, cebola e mussarela','pizza',42,1),
('Pizza Mussarela','Mussarela e molho de tomate','pizza',38,1),
('Pizza Portuguesa','Presunto, ovos, cebola e ervilha','pizza',46,1),
('Coca-Cola 2L','Refrigerante Coca-cola 2 Litros','bebida',12,1),
('Pizza Marguerita','Mussarela, tomate e manjericao','pizza',44,1);

INSERT INTO CaixaPizzaria (pizzaria_id,saldo_atual,data_abertura) VALUES
(1,1500,'2026-11-01 17:00:00'),(2,1200,'2026-11-01 17:00:00'),
(3,900,'2026-11-01 17:00:00'),(4,1800,'2026-11-01 17:00:00'),
(5,700,'2026-11-01 17:00:00');

INSERT INTO Estoque (ingrediente_id,quantidade_estoque,quantidade_minima) VALUES
(1,15,3),(2,8,2),(3,10,2),(4,25,5),(5,5,6);

INSERT INTO Pedido (cliente_id,data_hora,status,preco_total,tempo_estimado,tipo_entrega,endereco_entrega,estoque_baixado) VALUES
(1,'2026-11-20 19:00:00','Concluído',54,40,'Entrega','Rua A, 10 - Muzambinho/MG',1),
(2,'2026-11-21 20:00:00','Em preparação',50,30,'Retirada','',1),
(3,'2026-11-22 19:30:00','Pendente',46,45,'Entrega','Rua C, 30 - Muzambinho/MG',0),
(4,'2026-11-23 21:00:00','Em entrega',48,35,'Entrega','Rua D, 40 - Muzambinho/MG',1),
(5,'2026-11-24 18:30:00','Cancelado',38,NULL,'Retirada','',0);

INSERT INTO ItemPedido (pedido_id,produto_id,quantidade,preco_unitario,subtotal) VALUES
(1,1,1,42,42),(1,4,1,12,12),(2,2,1,38,38),(2,4,1,12,12),
(3,3,1,46,46),(4,5,1,48,48),(5,2,1,38,38);

INSERT INTO Receita (produto_id,ingrediente_id,unidade_medida,quantidade_medida) VALUES
(1,1,'kg',0.250),(1,2,'kg',0.180),(2,1,'kg',0.300),(2,3,'l',0.100),(5,5,'kg',0.150);

INSERT INTO Pagamento (pedido_id,data_pagamento,valor,metodo_pagamento,status_pagamento) VALUES
(1,'2026-11-20 19:40:00',54,'Pix','Aprovado'),
(2,NULL,50,'Cartão de crédito','Pendente'),
(3,NULL,46,'Dinheiro','Pendente'),
(4,NULL,48,'Cartão de débito','Pendente'),
(5,NULL,38,'Pix','Estornado');

INSERT INTO ProcessamentoPedido (pedido_id,funcionario_id,data_inicio,data_fim,status_preparacao,observacao) VALUES
(1,8,'2026-11-20 19:05:00','2026-11-20 19:30:00','Finalizado','Pedido preparado'),
(2,8,'2026-11-21 20:05:00',NULL,'Em preparação','Preparando pizza'),
(3,9,'2026-11-22 19:35:00',NULL,'Aguardando','Aguardando inicio'),
(4,8,'2026-11-23 21:05:00','2026-11-23 21:25:00','Finalizado','Pedido pronto'),
(5,9,'2026-11-24 18:35:00','2026-11-24 18:40:00','Finalizado','Pedido cancelado');

INSERT INTO Entrega (pedido_id,entregador_id,endereco_entrega,data_saida,data_entrega,status_entrega,taxa_entrega) VALUES
(1,11,'Rua A, 10 - Muzambinho/MG','2026-11-20 19:30:00','2026-11-20 19:50:00','Entregue',6),
(2,NULL,'Retirada no balcao',NULL,NULL,'Cancelada',0),
(3,12,'Rua C, 30 - Muzambinho/MG',NULL,NULL,'Pendente',6),
(4,13,'Rua D, 40 - Muzambinho/MG','2026-11-23 21:25:00',NULL,'Saiu para entrega',7),
(5,NULL,'Retirada no balcao',NULL,NULL,'Cancelada',0);

INSERT INTO MovimentacaoCaixa (caixa_id,tipo,origem,descricao,valor,data_movimentacao,funcionario_id,pedido_id) VALUES
(1,'Entrada','Pedido','Recebimento pedido 1',54,'2026-11-20 19:40:00',10,1),
(1,'Saida','Compra','Compra de embalagens',80,'2026-11-21 10:00:00',6,NULL),
(1,'Saida','Compra','Compra de gas',120,'2026-11-22 10:00:00',6,NULL),
(1,'Entrada','Manual','Aporte de caixa',300,'2026-11-23 17:00:00',6,NULL),
(1,'Entrada','Pedido','Recebimento pedido 4',48,'2026-11-24 21:40:00',10,4);

INSERT INTO MovimentacaoEstoque (ingrediente_id,tipo,quantidade,valor_pago,data_hora,descricao,funcionario_id) VALUES
(1,'entrada',5,150,'2026-11-20 09:00:00','Compra de mussarela',6),
(2,'entrada',3,75,'2026-11-20 09:10:00','Compra de calabresa',6),
(3,'saida',1,0,'2026-11-21 11:00:00','Consumo na producao',9),
(4,'entrada',10,55,'2026-11-22 09:00:00','Compra de farinha',6),
(5,'ajuste',0.5,0,'2026-11-23 12:00:00','Ajuste de inventario',9);

# CONSULTAS SELECT COM WHERE 
SELECT c.usuario_id,u.nome,u.email FROM Cliente c JOIN Usuario u USING(usuario_id) WHERE u.is_active=TRUE;
SELECT pedido_id,cliente_id,data_hora,preco_total,status FROM Pedido WHERE preco_total>40;
SELECT produto_id,nome,preco FROM Produto WHERE categoria='pizza' AND disponibilidade=TRUE;
SELECT pagamento_id,pedido_id,valor,metodo_pagamento,status_pagamento FROM Pagamento WHERE status_pagamento IN ('Pendente','Recusado');
SELECT * FROM Estoque e JOIN Ingrediente i USING(ingrediente_id) WHERE e.quantidade_estoque>=e.quantidade_minima;
SELECT entrega_id,pedido_id,entregador_id,status_entrega FROM Entrega WHERE status_entrega IN ('Pendente','Saiu para entrega');
SELECT f.usuario_id,u.nome,f.funcao,f.salario FROM Funcionario f JOIN Usuario u USING(usuario_id) WHERE f.disponibilidade=TRUE;
SELECT movimentacao_caixa_id,origem,descricao,valor FROM MovimentacaoCaixa WHERE tipo='Saida' AND valor>50;
SELECT pedido_id,cliente_id,data_hora,preco_total FROM Pedido WHERE status='Cancelado';
SELECT e.usuario_id,u.nome,e.taxa_entrega FROM Entregador e JOIN Usuario u USING(usuario_id) WHERE e.disponibilidade=TRUE;

#select * from estoque;
#select* from ingrediente;
