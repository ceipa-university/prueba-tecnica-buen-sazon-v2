-- ============================================================
-- EL BUEN SAZON - Base de datos local en SQL Server LocalDB
-- Este script crea la base "ElBuenSazon" si no existe y carga todo.
-- Ejecutar con: sqlcmd -S "(localdb)\MSSQLLocalDB" -i setup_sqlserver.sql
-- O pegarlo en SQL Server Object Explorer de Visual Studio.
-- ============================================================

IF DB_ID('ElBuenSazon') IS NULL
BEGIN
    CREATE DATABASE ElBuenSazon;
END
GO

USE ElBuenSazon;
GO

-- Limpiar tablas si existen (para re-ejecutar)
IF OBJECT_ID('detalle_pedidos', 'U') IS NOT NULL DROP TABLE detalle_pedidos;
IF OBJECT_ID('pedidos', 'U')          IS NOT NULL DROP TABLE pedidos;
IF OBJECT_ID('platos', 'U')           IS NOT NULL DROP TABLE platos;
GO

-- ============================================================
-- TABLAS
-- ============================================================

CREATE TABLE platos (
    id                   INT IDENTITY(1,1) PRIMARY KEY,
    nombre               VARCHAR(100) NOT NULL UNIQUE,
    descripcion          NVARCHAR(MAX),
    precio               DECIMAL(10,2) NOT NULL CHECK (precio > 0),
    categoria            VARCHAR(50)  NOT NULL CHECK (categoria IN ('Entradas', 'Platos Fuertes', 'Sopas', 'Bebidas', 'Postres')),
    disponible           BIT          NOT NULL DEFAULT 1,
    fecha_creacion       DATETIME     NOT NULL DEFAULT GETDATE(),
    fecha_actualizacion  DATETIME     NOT NULL DEFAULT GETDATE()
);

CREATE TABLE pedidos (
    id      INT IDENTITY(1,1) PRIMARY KEY,
    mesa    INT          NOT NULL CHECK (mesa BETWEEN 1 AND 50),
    mesero  VARCHAR(100) NOT NULL,
    fecha   DATETIME     NOT NULL DEFAULT GETDATE(),
    estado  VARCHAR(20)  NOT NULL DEFAULT 'Abierto' CHECK (estado IN ('Abierto', 'En Preparación', 'Listo', 'Entregado', 'Cerrado'))
);

CREATE TABLE detalle_pedidos (
    id               INT IDENTITY(1,1) PRIMARY KEY,
    pedido_id        INT NOT NULL,
    plato_id         INT NOT NULL,
    cantidad         INT NOT NULL CHECK (cantidad > 0 AND cantidad <= 20),
    precio_unitario  DECIMAL(10,2) NOT NULL CHECK (precio_unitario > 0),
    notas            NVARCHAR(MAX) DEFAULT '',
    CONSTRAINT FK_detalle_pedidos_pedido FOREIGN KEY (pedido_id) REFERENCES pedidos(id) ON DELETE CASCADE,
    CONSTRAINT FK_detalle_pedidos_plato  FOREIGN KEY (plato_id)  REFERENCES platos(id)
);

CREATE INDEX idx_pedidos_fecha      ON pedidos(fecha);
CREATE INDEX idx_pedidos_estado     ON pedidos(estado);
CREATE INDEX idx_detalle_pedido_id  ON detalle_pedidos(pedido_id);
CREATE INDEX idx_detalle_plato_id   ON detalle_pedidos(plato_id);
GO

-- ============================================================
-- DATOS SEMILLA - Menu del restaurante
-- ============================================================

INSERT INTO platos (nombre, descripcion, precio, categoria, disponible) VALUES
-- Entradas
('Empanadas de carne',         'Empanadas criollas con ají casero (3 unidades)',                              12000, 'Entradas',       1),
('Patacones con hogao',        'Patacones verdes con hogao de tomate y cebolla',                              10000, 'Entradas',       1),
('Arepa de choclo con queso',  'Arepa dulce de maíz tierno con queso campesino',                               8000, 'Entradas',       1),
('Chicharrón con limón',       'Chicharrón crocante con limón y ají',                                          15000, 'Entradas',       1),
('Ceviche de camarón',         'Ceviche fresco con camarón, limón y cilantro',                                 18000, 'Entradas',       0),
-- Platos Fuertes
('Bandeja Paisa',              'Frijoles, arroz, carne molida, chicharrón, huevo, plátano, arepa, aguacate y chorizo', 28000, 'Platos Fuertes', 1),
('Ajiaco Santafereño',         'Sopa de tres papas con pollo, mazorca, guascas, crema y alcaparras',           24000, 'Platos Fuertes', 1),
('Pescado frito con patacón',  'Mojarra frita con arroz de coco, patacón y ensalada',                          26000, 'Platos Fuertes', 1),
('Lomo de cerdo en salsa BBQ', 'Lomo de cerdo a la parrilla con salsa BBQ casera, papas criollas y ensalada',  30000, 'Platos Fuertes', 1),
('Pollo a la plancha',         'Pechuga a la plancha con arroz, ensalada y papas a la francesa',               22000, 'Platos Fuertes', 1),
('Cazuela de mariscos',        'Cazuela de mariscos con arroz de coco',                                        35000, 'Platos Fuertes', 1),
('Trucha al ajillo',           'Trucha fresca al ajillo con vegetales salteados y arroz',                      27000, 'Platos Fuertes', 0),
-- Sopas
('Sancocho de gallina',        'Sancocho tradicional con gallina criolla, yuca, plátano y mazorca',            20000, 'Sopas',          1),
('Sopa de tortilla',           'Sopa cremosa de tortilla con trozos de pollo y aguacate',                      16000, 'Sopas',          1),
('Mondongo',                   'Mondongo tradicional con papa, yuca y cilantro',                               18000, 'Sopas',          1),
-- Bebidas
('Limonada de coco',           'Limonada natural con leche de coco',                                            7000, 'Bebidas',        1),
('Jugo de lulo',               'Jugo natural de lulo en agua',                                                  6000, 'Bebidas',        1),
('Agua de panela con limón',   'Agua de panela fría con rodajas de limón',                                      5000, 'Bebidas',        1),
('Cerveza Club Colombia',      'Cerveza Club Colombia dorada 330ml',                                            8000, 'Bebidas',        1),
('Gaseosa',                    'Coca-Cola, Sprite o Colombiana 350ml',                                          4000, 'Bebidas',        1),
-- Postres
('Tres leches',                'Pastel de tres leches con canela',                                             12000, 'Postres',        1),
('Arroz con leche',            'Arroz con leche casero con canela y pasas',                                     8000, 'Postres',        1),
('Natilla con buñuelos',       'Natilla tradicional con buñuelos (3 unidades)',                                10000, 'Postres',        1),
('Helado de guanábana',        'Helado artesanal de guanábana (2 bolas)',                                       9000, 'Postres',        0);

-- ============================================================
-- DATOS SEMILLA - Pedidos historicos
-- ============================================================

-- Pedidos ya cerrados (historial de ventas del último mes)
INSERT INTO pedidos (mesa, mesero, fecha, estado) VALUES
(5,  'María',  DATEADD(DAY, -28, GETDATE()), 'Cerrado'),
(12, 'Carlos', DATEADD(DAY, -27, GETDATE()), 'Cerrado'),
(3,  'Andrea', DATEADD(DAY, -25, GETDATE()), 'Cerrado'),
(8,  'María',  DATEADD(DAY, -24, GETDATE()), 'Cerrado'),
(1,  'Carlos', DATEADD(DAY, -22, GETDATE()), 'Cerrado'),
(15, 'Julián', DATEADD(DAY, -20, GETDATE()), 'Cerrado'),
(7,  'Andrea', DATEADD(DAY, -18, GETDATE()), 'Cerrado'),
(10, 'María',  DATEADD(DAY, -15, GETDATE()), 'Cerrado'),
(2,  'Carlos', DATEADD(DAY, -12, GETDATE()), 'Cerrado'),
(6,  'Julián', DATEADD(DAY, -10, GETDATE()), 'Cerrado'),
(4,  'Andrea', DATEADD(DAY, -8,  GETDATE()), 'Cerrado'),
(9,  'María',  DATEADD(DAY, -5,  GETDATE()), 'Cerrado'),
(11, 'Carlos', DATEADD(DAY, -3,  GETDATE()), 'Entregado'),
(3,  'Julián', DATEADD(DAY, -2,  GETDATE()), 'Entregado'),
(14, 'Andrea', DATEADD(DAY, -1,  GETDATE()), 'Entregado');

-- Pedidos activos (para probar la pantalla de pedidos)
INSERT INTO pedidos (mesa, mesero, fecha, estado) VALUES
(5,  'María',  DATEADD(MINUTE, -30, GETDATE()), 'Abierto'),
(12, 'Carlos', DATEADD(MINUTE, -45, GETDATE()), 'En Preparación'),
(8,  'Andrea', DATEADD(MINUTE, -20, GETDATE()), 'Listo');

-- ============================================================
-- DETALLE DE PEDIDOS
-- ============================================================

-- Pedido 1 (mesa 5, María)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(1, 1, 2, 12000, ''),
(1, 6, 2, 28000, ''),
(1, 16, 2, 7000, ''),
(1, 21, 1, 12000, '');

-- Pedido 2 (mesa 12, Carlos)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(2, 4, 1, 15000, ''),
(2, 7, 1, 24000, ''),
(2, 17, 2, 6000, ''),
(2, 22, 2, 8000, '');

-- Pedido 3 (mesa 3, Andrea)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(3, 6, 3, 28000, ''),
(3, 19, 3, 8000, ''),
(3, 2, 1, 10000, '');

-- Pedido 4 (mesa 8, María)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(4, 8, 2, 26000, ''),
(4, 13, 2, 20000, 'sin cilantro'),
(4, 16, 4, 7000, ''),
(4, 23, 2, 10000, '');

-- Pedido 5 (mesa 1, Carlos)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(5, 9, 2, 30000, ''),
(5, 3, 2, 8000, ''),
(5, 18, 2, 5000, ''),
(5, 21, 2, 12000, '');

-- Pedido 6 (mesa 15, Julián)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(6, 11, 2, 35000, ''),
(6, 1, 1, 12000, ''),
(6, 19, 2, 8000, ''),
(6, 16, 1, 7000, '');

-- Pedido 7 (mesa 7, Andrea)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(7, 6, 1, 28000, ''),
(7, 10, 1, 22000, ''),
(7, 17, 2, 6000, ''),
(7, 22, 1, 8000, '');

-- Pedido 8 (mesa 10, María)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(8, 14, 2, 16000, ''),
(8, 9, 1, 30000, 'término medio'),
(8, 20, 3, 4000, '');

-- Pedido 9 (mesa 2, Carlos)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(9, 6, 4, 28000, 'una sin huevo'),
(9, 16, 4, 7000, ''),
(9, 23, 2, 10000, '');

-- Pedido 10 (mesa 6, Julián)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(10, 15, 2, 18000, ''),
(10, 2, 2, 10000, ''),
(10, 18, 2, 5000, '');

-- Pedido 11 (mesa 4, Andrea)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(11, 8, 1, 26000, ''),
(11, 7, 1, 24000, ''),
(11, 19, 2, 8000, ''),
(11, 21, 1, 12000, '');

-- Pedido 12 (mesa 9, María)
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(12, 6, 2, 28000, ''),
(12, 13, 1, 20000, ''),
(12, 16, 3, 7000, ''),
(12, 23, 1, 10000, '');

-- Pedido 13 (mesa 11, Carlos) - Entregado
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(13, 10, 2, 22000, ''),
(13, 1, 1, 12000, ''),
(13, 17, 2, 6000, '');

-- Pedido 14 (mesa 3, Julián) - Entregado
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(14, 11, 1, 35000, ''),
(14, 4, 1, 15000, ''),
(14, 16, 2, 7000, '');

-- Pedido 15 (mesa 14, Andrea) - Entregado
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(15, 6, 1, 28000, ''),
(15, 9, 1, 30000, ''),
(15, 19, 2, 8000, ''),
(15, 22, 2, 8000, '');

-- Pedido 16 - Abierto
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(16, 1, 1, 12000, ''),
(16, 6, 2, 28000, 'sin huevo');

-- Pedido 17 - En Preparación
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(17, 11, 2, 35000, ''),
(17, 16, 2, 7000, ''),
(17, 21, 1, 12000, '');

-- Pedido 18 - Listo
INSERT INTO detalle_pedidos (pedido_id, plato_id, cantidad, precio_unitario, notas) VALUES
(18, 10, 3, 22000, ''),
(18, 20, 3, 4000, 'bien frías');
GO

-- Verificación rápida
SELECT 'platos'          AS tabla, COUNT(*) AS filas FROM platos
UNION ALL SELECT 'pedidos',          COUNT(*) FROM pedidos
UNION ALL SELECT 'detalle_pedidos',  COUNT(*) FROM detalle_pedidos;
GO
