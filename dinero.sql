-- ==========================================================
-- COPIA DE SEGURIDAD Y ESTRUCTURA DE BASE DE DATOS (Sqflite)
-- Proyecto: Finzeen App
-- Archivo: dinero.sql
-- ==========================================================

-- --------------------------------------------------------
-- 1. Estructura de la tabla `users`
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS users (
  id TEXT PRIMARY KEY,
  username TEXT NOT NULL UNIQUE,
  email TEXT NOT NULL,
  password TEXT NOT NULL
);

-- Datos de ejemplo para `users` (A modo de respaldo/prueba)
INSERT INTO users (id, username, email, password) VALUES 
('usr_1700000000000', 'demo_user', 'demo@finzeen.com', 'password123');

-- --------------------------------------------------------
-- 2. Estructura de la tabla `transactions`
-- --------------------------------------------------------
CREATE TABLE IF NOT EXISTS transactions (
  id TEXT PRIMARY KEY,
  amount REAL NOT NULL,
  description TEXT NOT NULL,
  date TEXT NOT NULL,
  isIncome INTEGER NOT NULL,
  category TEXT NOT NULL
);

-- Datos de ejemplo para `transactions` (A modo de respaldo/prueba)
INSERT INTO transactions (id, amount, description, date, isIncome, category) VALUES 
('tx_1700000000001', 15000.00, 'Salario Quincenal', '2023-11-01T09:00:00.000Z', 1, 'Salario'),
('tx_1700000000002', 450.50, 'Cena en restaurante', '2023-11-02T20:30:00.000Z', 0, 'Alimentación'),
('tx_1700000000003', 1200.00, 'Pago de Internet y Luz', '2023-11-03T10:15:00.000Z', 0, 'Servicios'),
('tx_1700000000004', 300.00, 'Gasolina', '2023-11-05T18:45:00.000Z', 0, 'Transporte'),
('tx_1700000000005', 2000.00, 'Venta de monitor usado', '2023-11-10T14:20:00.000Z', 1, 'Otros');