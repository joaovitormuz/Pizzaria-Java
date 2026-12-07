
CREATE DATABASE  db_pizzaria_lp2;

USE db_pizzaria_lp2;



CREATE TABLE usuario (
    usuario_id INT NOT NULL AUTO_INCREMENT,
    password VARCHAR(150) NOT NULL,
    last_login DATETIME NULL,
    is_superuser TINYINT(1) NOT NULL DEFAULT 0,
    username VARCHAR(150) NOT NULL,
    first_name VARCHAR(150) NOT NULL,
    last_name VARCHAR(150) NOT NULL,
    email VARCHAR(254) NULL,
    is_staff TINYINT(1) NOT NULL DEFAULT 0,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    date_joined DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    nome VARCHAR(100) NOT NULL,
    numero_telefone VARCHAR(20) NOT NULL,
    endereco VARCHAR(255) NOT NULL,

    PRIMARY KEY (usuario_id),
    UNIQUE KEY uk_usuario_username (username)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4;


CREATE TABLE Cliente (
    usuario_id INT PRIMARY KEY,

    FOREIGN KEY (usuario_id)
        REFERENCES Usuario(usuario_id)
        ON DELETE CASCADE
) ENGINE=InnoDB;


CREATE TABLE Produto (
    produto_id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(255) DEFAULT NULL,
    descricao VARCHAR(255) DEFAULT NULL,
    categoria VARCHAR(255) DEFAULT NULL,
    preco DECIMAL(10,2) DEFAULT NULL,
    disponibilidade BOOLEAN DEFAULT TRUE,

    CHECK (
        categoria IS NULL OR categoria IN ('pizza','bebida','sobremesa','acompanhamento')),

    CHECK (preco IS NULL OR preco >= 0)
) ENGINE=InnoDB;

CREATE TABLE Pedido (
    pedido_id INT AUTO_INCREMENT PRIMARY KEY,
    cliente_id INT NOT NULL,
    data_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(30) NOT NULL DEFAULT 'Pendente',
    preco_total DECIMAL(10,2) NOT NULL DEFAULT 0,
    tempo_estimado INT NULL,
    tipo_entrega VARCHAR(20) NOT NULL,
    endereco_entrega VARCHAR(255) NOT NULL DEFAULT '',
    estoque_baixado BOOLEAN NOT NULL DEFAULT FALSE,

    FOREIGN KEY (cliente_id)
        REFERENCES Cliente(usuario_id)
        ON DELETE RESTRICT,

    CHECK (status IN ('Pendente','Em preparação','Pronto','Em entrega','Concluído','Cancelado')),
    
    CHECK (tipo_entrega IN ('Entrega','Retirada')),
    
    CHECK (preco_total >= 0),
    
    CHECK (tempo_estimado IS NULL OR tempo_estimado >= 0)
) ENGINE=InnoDB;

CREATE TABLE ItemPedido (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    pedido_id INT NOT NULL,
    produto_id INT NOT NULL,
    quantidade INT NOT NULL,
    preco_unitario DECIMAL(10,2) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL DEFAULT 0,

    FOREIGN KEY (pedido_id)
        REFERENCES Pedido(pedido_id)
        ON DELETE CASCADE,

    FOREIGN KEY (produto_id)
        REFERENCES Produto(produto_id)
        ON DELETE RESTRICT,

    CHECK (quantidade >= 1),

    CHECK (preco_unitario >= 0 AND subtotal >= 0)
) ENGINE=InnoDB;



INSERT INTO Usuario
(password, username, first_name, last_name, email,
 is_staff, nome, numero_telefone, endereco)
VALUES
('hash_demo_1', 'ana.cliente', 'Ana', 'Souza','ana@email.com', 0, 'Ana Souza', '35990000001','Rua A, 10 - Muzambinho/MG'),
('hash_demo_2', 'bruno.cliente', 'Bruno', 'Lima','bruno@email.com', 0, 'Bruno Lima', '35990000002','Rua B, 20 - Muzambinho/MG'),
('hash_demo_3', 'carla.cliente', 'Carla', 'Mendes','carla@email.com', 0, 'Carla Mendes', '35990000003','Rua C, 30 - Muzambinho/MG'),
('hash_demo_4', 'diego.cliente', 'Diego', 'Alves','diego@email.com', 0, 'Diego Alves', '35990000004','Rua D, 40 - Muzambinho/MG'),
('hash_demo_5', 'elisa.cliente', 'Elisa', 'Rocha', 'elisa@email.com', 0, 'Elisa Rocha', '35990000005', 'Rua E, 50 - Muzambinho/MG');


INSERT INTO Cliente (usuario_id) VALUES (1),(2),(3),(4),(5);

INSERT INTO Produto
(nome, descricao, categoria, preco, disponibilidade)
VALUES
('Pizza Calabresa', 'Calabresa, cebola e mussarela','pizza', 42.00, 1),
('Pizza Mussarela', 'Mussarela e molho de tomate','pizza', 38.00, 1),
('Pizza Portuguesa', 'Presunto, ovos, cebola e ervilha','pizza', 46.00, 1),
('Coca-Cola 2L', 'Refrigerante Coca-cola 2 Litros','bebida', 12.00, 1),
('Pizza Marguerita', 'Mussarela, tomate e manjericao','pizza', 44.00, 1);


INSERT INTO Pedido
(cliente_id, data_hora, status, preco_total,tempo_estimado, tipo_entrega, endereco_entrega,estoque_baixado)
VALUES
(1, '2026-11-20 19:00:00', 'Concluído', 54.00, 40, 'Entrega','Rua A, 10 - Muzambinho/MG', 1),

(2, '2026-11-21 20:00:00', 'Em preparação', 50.00, 30, 'Retirada', '', 1),

(3, '2026-11-22 19:30:00', 'Pendente', 46.00, 45, 'Entrega','Rua C, 30 - Muzambinho/MG', 0),

(4, '2026-11-23 21:00:00', 'Em entrega', 48.00, 35, 'Entrega', 'Rua D, 40 - Muzambinho/MG', 1),

(5, '2026-11-24 18:30:00', 'Cancelado', 38.00, NULL, 'Retirada', '', 0);

INSERT INTO ItemPedido
(pedido_id, produto_id, quantidade,
 preco_unitario, subtotal)
VALUES
(1, 1, 1, 42.00, 42.00),
(1, 4, 1, 12.00, 12.00),
(2, 2, 1, 38.00, 38.00),
(2, 4, 1, 12.00, 12.00),
(3, 3, 1, 46.00, 46.00),
(4, 5, 1, 48.00, 48.00),
(5, 2, 1, 38.00, 38.00);

select * from usuario;

select * from cliente;

select * from produto;

select * from pedido;

select * from ItemPedido;



