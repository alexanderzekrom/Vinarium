-- ============================================
-- VINARIUM - Datos de Prueba
-- 20 años de cosechas históricas con anomalías
-- ============================================

-- ============================================
-- VIÑEDOS
-- ============================================

INSERT INTO viniedo (nombre, ubicacion, pais, region, hectareas, altitud, tipo_suelo) VALUES
('Finca San Lorenzo', 'Valle de Guadalupe', 'México', 'Baja California', 45.5, 350, 'Franco-arcilloso'),
('Finca La Esperanza', 'Mendoza', 'Argentina', 'Mendoza', 62.0, 950, 'Arcilloso-calcáreo'),
('Finca El Roble', 'Ribera del Duero', 'España', 'Castilla y León', 38.2, 850, 'Arcilloso-arenoso'),
('Finca Chateau Merlot', 'Bordeaux', 'Francia', 'Burdeos', 55.8, 25, 'Grava-arcilloso'),
('Finca Sunrise Valley', 'Napa Valley', 'Estados Unidos', 'California', 48.3, 180, 'Volcánico');

-- ============================================
-- PARCELAS
-- ============================================

INSERT INTO parcela (viniedo_id, codigo, hectareas, tipo_suelo, orientacion, pendiente) VALUES
-- Finca San Lorenzo (México)
(1, 'P-01', 8.5, 'Franco-arcilloso', 'Norte', 15.5),
(1, 'P-02', 12.3, 'Arcilloso', 'Noreste', 22.0),
(1, 'P-03', 10.2, 'Franco', 'Este', 18.3),
(1, 'P-17', 14.5, 'Arcilloso-calcáreo', 'Sureste', 12.8),
-- Finca La Esperanza (Argentina)
(2, 'P-04', 15.0, 'Arcilloso-calcáreo', 'Oeste', 25.0),
(2, 'P-05', 18.5, 'Arcilloso', 'Sur', 20.5),
(2, 'P-06', 12.8, 'Franco-arcilloso', 'Suroeste', 17.2),
-- Finca El Roble (España)
(3, 'P-07', 9.2, 'Arcilloso-arenoso', 'Norte', 28.5),
(3, 'P-08', 11.5, 'Arcilloso', 'Este', 24.0),
(3, 'P-09', 8.7, 'Franco', 'Sureste', 19.8),
-- Finca Chateau Merlot (Francia)
(4, 'P-10', 13.2, 'Grava-arcilloso', 'Sur', 8.5),
(4, 'P-11', 16.8, 'Arcilloso', 'Suroeste', 12.3),
(4, 'P-12', 14.5, 'Grava', 'Oeste', 10.0),
-- Finca Sunrise Valley (EEUU)
(5, 'P-13', 12.0, 'Volcánico', 'Norte', 18.5),
(5, 'P-14', 15.3, 'Volcánico-arcilloso', 'Noreste', 22.0),
(5, 'P-15', 10.8, 'Arcilloso', 'Este', 15.5);

-- ============================================
-- VARIEDADES DE UVA
-- ============================================

INSERT INTO variedad_uva (nombre, color, origen) VALUES
('Cabernet Sauvignon', 'Tinto', 'Francia'),
('Merlot', 'Tinto', 'Francia'),
('Pinot Noir', 'Tinto', 'Francia'),
('Tempranillo', 'Tinto', 'España'),
('Syrah', 'Tinto', 'Francia'),
('Chardonnay', 'Blanco', 'Francia'),
('Sauvignon Blanc', 'Blanco', 'Francia'),
('Malbec', 'Tinto', 'Francia'),
('Cabernet Franc', 'Tinto', 'Francia'),
('Petit Verdot', 'Tinto', 'Francia');

-- ============================================
-- COSECHAS (20 años: 2005-2025)
-- ============================================

INSERT INTO cosecha (parcela_id, anio, fecha_inicio, fecha_fin, kg_uva, temperatura_media, precipitacion, indice_madurez) VALUES
-- Parcela P-17 (la principal del contexto)
(4, 2005, '2005-08-15', '2005-10-20', 45000.50, 22.5, 380.5, 22.3),
(4, 2006, '2006-08-10', '2006-10-15', 48200.30, 23.1, 410.2, 23.1),
(4, 2007, '2007-08-18', '2007-10-22', 44500.80, 21.8, 365.8, 21.9),
(4, 2008, '2008-08-12', '2008-10-18', 52100.20, 24.2, 320.5, 24.5),
(4, 2009, '2009-08-14', '2009-10-19', 49800.60, 23.5, 395.3, 23.8),
(4, 2010, '2010-08-16', '2010-10-21', 47500.40, 22.9, 402.1, 22.7),
(4, 2011, '2011-08-11', '2011-10-16', 51000.90, 24.8, 345.6, 25.1),
(4, 2012, '2012-08-13', '2012-10-17', 48900.70, 23.2, 388.9, 23.4),
(4, 2013, '2013-08-15', '2013-10-20', 46200.30, 22.6, 415.2, 22.8),
(4, 2014, '2014-08-10', '2014-10-15', 53500.50, 25.1, 310.8, 25.8),
(4, 2015, '2015-08-17', '2015-10-22', 50800.20, 24.0, 378.4, 24.2),
(4, 2016, '2016-08-12', '2016-10-18', 49500.80, 23.7, 392.7, 23.9),
(4, 2017, '2017-08-14', '2017-10-19', 47800.60, 22.4, 408.3, 22.6),
(4, 2018, '2018-08-16', '2018-10-21', 54200.40, 25.5, 298.5, 26.2),
(4, 2019, '2019-08-11', '2019-10-16', 51900.70, 24.3, 365.2, 24.8),
(4, 2020, '2020-08-13', '2020-10-17', 48600.30, 23.0, 420.1, 23.3),
(4, 2021, '2021-08-15', '2021-10-20', 50300.90, 24.6, 355.8, 25.0),
(4, 2022, '2022-08-10', '2022-10-15', 52800.50, 24.9, 338.4, 25.5),
(4, 2023, '2023-08-17', '2023-10-22', 49100.20, 23.4, 395.7, 23.7),
(4, 2024, '2024-08-12', '2024-10-18', 51500.80, 24.7, 345.2, 25.3),
(4, 2025, '2025-08-14', '2025-10-19', 47900.60, 22.8, 412.5, 23.1);

-- Otras parcelas con cosechas
(2, 2018, '2018-08-20', '2018-10-25', 38000.50, 21.5, 450.2, 21.8),
(2, 2019, '2019-08-18', '2019-10-23', 41200.30, 22.8, 395.5, 23.2),
(7, 2018, '2018-09-01', '2018-11-05', 28500.80, 19.5, 520.3, 20.1),
(7, 2019, '2019-09-03', '2019-11-07', 30800.40, 20.2, 485.7, 20.8),
(10, 2018, '2018-09-10', '2018-11-15', 35200.60, 18.8, 580.4, 19.5),
(10, 2019, '2019-09-08', '2019-11-12', 37500.20, 19.6, 545.8, 20.2);

-- ============================================
-- LOTES
-- ============================================

INSERT INTO lote (cosecha_id, codigo, kg_iniciales, estado) VALUES
-- Lotes de la parcela P-17 (cosecha 2018 - la del contexto)
(14, 'L-2018-044', 54200.40, 'TERMINADO'),
(14, 'L-2018-045', 0.00, 'ANOMALO'), -- Lote con problemas
-- Lotes de otras cosechas
(13, 'L-2017-038', 47800.60, 'TERMINADO'),
(15, 'L-2019-049', 51900.70, 'TERMINADO'),
(16, 'L-2020-052', 48600.30, 'TERMINADO'),
(17, 'L-2021-055', 50300.90, 'TERMINADO'),
(18, 'L-2022-058', 52800.50, 'TERMINADO'),
(19, 'L-2023-061', 49100.20, 'TERMINADO'),
(20, 'L-2024-064', 51500.80, 'TERMINADO'),
(21, 'L-2025-067', 47900.60, 'EMBOTELLADO'),
-- Lotes de otras parcelas
(22, 'L-2018-089', 38000.50, 'TERMINADO'),
(23, 'L-2019-092', 41200.30, 'TERMINADO'),
(24, 'L-2018-156', 28500.80, 'TERMINADO'),
(25, 'L-2019-159', 30800.40, 'TERMINADO'),
(26, 'L-2018-234', 35200.60, 'TERMINADO'),
(27, 'L-2019-237', 37500.20, 'TERMINADO');

-- ============================================
-- VINOS
-- ============================================

INSERT INTO vino (nombre, descripcion, anio, tipo) VALUES
('Reserva X', 'Blend premium Cabernet-Merlot-Syrah', 2018, 'TINTO'),
('Gran Reserva 2017', 'Crianza prolongada 24 meses', 2017, 'TINTO'),
('Cosecha 2019', 'Vino joven de alta calidad', 2019, 'TINTO'),
('Especial 2020', 'Selección de parcela P-17', 2020, 'TINTO'),
('Premium 2021', 'Mejor cosecha de la década', 2021, 'TINTO'),
('Selección 2022', 'Blend de tres parcelas', 2022, 'TINTO'),
('Clásico 2023', 'Vino tradicional', 2023, 'TINTO'),
('Reserva 2024', 'Crianza en roble francés', 2024, 'TINTO'),
('Blanco Chardonnay 2018', 'Fermentación en barrica', 2018, 'BLANCO'),
('Sauvignon Blanc 2019', 'Vino fresco y aromático', 2019, 'BLANCO');

-- ============================================
-- VINO_VARIEDAD (Blends)
-- ============================================

INSERT INTO vino_variedad (vino_id, variedad_id, porcentaje) VALUES
-- Reserva X (del contexto)
(1, 1, 72.00), -- Cabernet Sauvignon 72%
(1, 2, 18.00), -- Merlot 18%
(1, 5, 10.00), -- Syrah 10%
-- Otros vinos
(2, 1, 85.00),
(2, 2, 15.00),
(3, 4, 60.00),
(3, 1, 30.00),
(3, 8, 10.00),
(4, 1, 65.00),
(4, 2, 25.00),
(4, 5, 10.00),
(5, 1, 70.00),
(5, 2, 20.00),
(5, 9, 10.00),
(6, 1, 55.00),
(6, 4, 30.00),
(6, 5, 15.00),
(7, 4, 80.00),
(7, 1, 20.00),
(8, 1, 60.00),
(8, 2, 25.00),
(8, 5, 15.00),
-- Vinos blancos
(9, 6, 100.00), -- Chardonnay
(10, 7, 100.00); -- Sauvignon Blanc

-- ============================================
-- LOTE_VINO
-- ============================================

INSERT INTO lote_vino (lote_id, vino_id, porcentaje) VALUES
(1, 1, 100.00), -- L-2018-044 -> Reserva X
(2, 1, 0.00), -- Lote anómalo no usado
(3, 2, 100.00), -- L-2017-038 -> Gran Reserva 2017
(4, 3, 100.00), -- L-2019-049 -> Cosecha 2019
(5, 4, 100.00), -- L-2020-052 -> Especial 2020
(6, 5, 100.00), -- L-2021-055 -> Premium 2021
(7, 6, 100.00), -- L-2022-058 -> Selección 2022
(8, 7, 100.00), -- L-2023-061 -> Clásico 2023
(9, 8, 100.00), -- L-2024-064 -> Reserva 2024
(10, 1, 0.00), -- Lote aún no asignado
(11, 9, 100.00), -- L-2018-089 -> Chardonnay
(12, 10, 100.00); -- L-2019-092 -> Sauvignon Blanc

-- ============================================
-- RECIPIENTES (Tanques de fermentación)
-- ============================================

INSERT INTO recipiente (codigo, capacidad_litros, material, fecha_instalacion) VALUES
('T-01', 25000.00, 'Acero inoxidable', '2005-01-15'),
('T-02', 25000.00, 'Acero inoxidable', '2005-01-15'),
('T-03', 30000.00, 'Acero inoxidable', '2008-03-20'),
('T-04', 30000.00, 'Acero inoxidable', '2008-03-20'),
('T-05', 35000.00, 'Acero inoxidable', '2012-06-10'),
('T-06', 35000.00, 'Acero inoxidable', '2012-06-10'),
('T-07', 40000.00, 'Hormigón', '2015-09-05'),
('T-08', 40000.00, 'Hormigón', '2015-09-05');

-- ============================================
-- FERMENTACIÓN
-- ============================================

INSERT INTO fermentacion (lote_id, recipiente_id, fecha_inicio, fecha_fin, temperatura_promedio, ph_inicial, ph_final, densidad_inicial, densidad_final) VALUES
(1, 4, '2018-10-22 08:00:00', '2018-11-15 18:00:00', 26.4, 3.45, 3.32, 1.095, 0.992),
(3, 4, '2017-10-19 09:00:00', '2017-11-12 17:00:00', 25.8, 3.48, 3.35, 1.092, 0.991),
(4, 5, '2019-10-16 10:00:00', '2019-11-18 16:00:00', 27.1, 3.42, 3.28, 1.098, 0.993),
(5, 5, '2020-10-17 11:00:00', '2020-11-19 15:00:00', 26.2, 3.46, 3.33, 1.094, 0.992),
(6, 6, '2021-10-20 08:30:00', '2021-11-22 17:30:00', 26.8, 3.44, 3.30, 1.096, 0.992),
(7, 6, '2022-10-15 09:30:00', '2022-11-17 16:30:00', 27.3, 3.41, 3.27, 1.099, 0.994),
(8, 7, '2023-10-22 10:00:00', '2023-11-24 15:00:00', 26.0, 3.47, 3.34, 1.093, 0.991),
(9, 7, '2024-10-18 11:00:00', '2024-11-20 14:00:00', 26.6, 3.43, 3.29, 1.095, 0.992),
(11, 3, '2018-11-25 08:00:00', '2018-12-18 18:00:00', 18.5, 3.28, 3.15, 1.085, 0.990),
(12, 3, '2019-11-23 09:00:00', '2019-12-16 17:00:00', 19.2, 3.25, 3.12, 1.082, 0.988);

-- ============================================
-- BARRICAS
-- ============================================

INSERT INTO barrica (codigo, material, capacidad_litros, fabricante, anio_fabricacion, origen_madera, nivel_tostado) VALUES
('B-001', 'Roble francés', 225.00, 'Seguin Moreau', 2010, 'Allier', 'Medio'),
('B-002', 'Roble francés', 225.00, 'Seguin Moreau', 2010, 'Allier', 'Medio'),
('B-003', 'Roble americano', 225.00, 'World Cooperage', 2011, 'Missouri', 'Ligero'),
('B-004', 'Roble americano', 225.00, 'World Cooperage', 2011, 'Missouri', 'Ligero'),
('B-127', 'Roble francés', 225.00, 'Tarans', 2015, 'Vosges', 'Medio+'),
('B-128', 'Roble francés', 225.00, 'Tarans', 2015, 'Vosges', 'Medio+'),
('B-129', 'Roble americano', 300.00, 'Nadalie', 2016, 'Minnesota', 'Medio'),
('B-130', 'Roble americano', 300.00, 'Nadalie', 2016, 'Minnesota', 'Medio'),
('B-131', 'Roble francés', 225.00, 'Seguin Moreau', 2018, 'Tronçais', 'Ligero'),
('B-132', 'Roble francés', 225.00, 'Seguin Moreau', 2018, 'Tronçais', 'Ligero'),
('B-133', 'Roble americano', 225.00, 'World Cooperage', 2019, 'Pennsylvania', 'Medio+'),
('B-134', 'Roble americano', 225.00, 'World Cooperage', 2019, 'Pennsylvania', 'Medio+'),
('B-135', 'Roble francés', 300.00, 'Tarans', 2020, 'Nevers', 'Medio'),
('B-136', 'Roble francés', 300.00, 'Tarans', 2020, 'Nevers', 'Medio');

-- ============================================
-- USO_BARRICA (Historial de uso)
-- ============================================

INSERT INTO uso_barrica (barrica_id, lote_id, fecha_inicio, fecha_fin) VALUES
-- Barrica B-127 (del contexto)
(5, 1, '2018-11-16', '2020-05-12'), -- 18 meses para L-2018-044
-- Otros usos de B-127
(5, 3, '2017-11-13', '2019-04-10'),
(5, 4, '2019-11-19', '2021-04-15'),
(5, 6, '2021-11-23', '2023-04-20'),
-- Barrica B-128
(6, 1, '2018-11-16', '2020-05-12'),
(6, 5, '2020-11-20', '2022-04-18'),
(6, 7, '2022-11-18', '2024-04-15'),
-- Barricas para otros lotes
(1, 3, '2017-11-13', '2019-04-10'),
(2, 3, '2017-11-13', '2019-04-10'),
(3, 4, '2019-11-19', '2021-04-15'),
(4, 4, '2019-11-19', '2021-04-15'),
(7, 5, '2020-11-20', '2022-04-18'),
(8, 5, '2020-11-20', '2022-04-18'),
(9, 6, '2021-11-23', '2023-04-20'),
(10, 6, '2021-11-23', '2023-04-20'),
(11, 7, '2022-11-18', '2024-04-15'),
(12, 7, '2022-11-18', '2024-04-15'),
(13, 8, '2023-10-25', '2025-03-22'),
(14, 8, '2023-10-25', '2025-03-22');

-- ============================================
-- SENSORES IoT
-- ============================================

INSERT INTO sensor (parcela_id, tipo, modelo, fecha_instalacion, activo) VALUES
-- Sensores en parcela P-17
(4, 'TEMPERATURA', 'TempSense Pro X1', '2015-03-15', true),
(4, 'HUMEDAD', 'HumSense 2000', '2015-03-15', true),
(4, 'PRECIPITACION', 'RainMaster V3', '2015-03-15', true),
(4, 'RADIACION_SOLAR', 'SolarSense Plus', '2016-06-20', true),
(4, 'HUMEDAD_SUELO', 'SoilMoist 500', '2016-06-20', true),
-- Sensores en otras parcelas
(2, 'TEMPERATURA', 'TempSense Pro X1', '2016-04-10', true),
(2, 'HUMEDAD', 'HumSense 2000', '2016-04-10', true),
(7, 'TEMPERATURA', 'TempSense Pro X1', '2017-05-12', true),
(7, 'HUMEDAD', 'HumSense 2000', '2017-05-12', true),
(10, 'TEMPERATURA', 'TempSense Pro X1', '2018-06-18', true),
(10, 'HUMEDAD', 'HumSense 2000', '2018-06-18', true);

-- ============================================
-- UBICACIONES
-- ============================================

INSERT INTO ubicacion (codigo, nombre, tipo, capacidad, temperatura_controlada, temperatura_objetivo, humedad_controlada, humedad_objetivo) VALUES
('C-01', 'Cava Principal', 'CAVA', 50000, true, 13.0, true, 75.0),
('C-02', 'Cava Secundaria', 'CAVA', 30000, true, 14.0, true, 70.0),
('C-03', 'Cava Reserva', 'CAVA', 20000, true, 12.5, true, 80.0),
('B-01', 'Bodega Externa Madrid', 'BODEGA', 100000, true, 15.0, true, 65.0),
('E-01', 'Sala de Exposición', 'EXPOSICION', 500, false, null, false, null),
('T-01', 'Transporte Refrigerado', 'TRANSPORTE', 1000, true, 12.0, true, 70.0);

-- ============================================
-- BOTELLAS (Generamos algunas botellas de ejemplo)
-- ============================================

INSERT INTO botella (lote_id, numero_serie, fecha_embotellado, volumen_ml, estado, qr_code) VALUES
-- Botellas del lote L-2018-044 (Reserva X)
(1, 'VIN-2018-000001', '2020-05-12', 750, 'ALMACENADA', 'QR-2018-000001'),
(1, 'VIN-2018-000002', '2020-05-12', 750, 'ALMACENADA', 'QR-2018-000002'),
(1, 'VIN-2018-000003', '2020-05-12', 750, 'ALMACENADA', 'QR-2018-000003'),
(1, 'VIN-2018-000347', '2020-05-12', 750, 'VENDIDA', 'QR-2018-000347'), -- La del contexto
(1, 'VIN-2018-000348', '2020-05-12', 750, 'VENDIDA', 'QR-2018-000348'),
(1, 'VIN-2018-000349', '2020-05-12', 750, 'DAÑADA', 'QR-2018-000349'), -- Con incidente
(1, 'VIN-2018-000350', '2020-05-12', 750, 'ALMACENADA', 'QR-2018-000350'),
-- Botellas del lote L-2017-038
(3, 'VIN-2017-000001', '2019-04-10', 750, 'ALMACENADA', 'QR-2017-000001'),
(3, 'VIN-2017-000002', '2019-04-10', 750, 'VENDIDA', 'QR-2017-000002'),
(3, 'VIN-2017-000003', '2019-04-10', 750, 'ABIERTA', 'QR-2017-000003'),
-- Botellas del lote L-2019-049
(4, 'VIN-2019-000001', '2021-04-15', 750, 'ALMACENADA', 'QR-2019-000001'),
(4, 'VIN-2019-000002', '2021-04-15', 750, 'ALMACENADA', 'QR-2019-000002'),
(4, 'VIN-2019-000003', '2021-04-15', 750, 'EN_TRANSITO', 'QR-2019-000003'),
-- Botellas del lote L-2020-052
(5, 'VIN-2020-000001', '2022-04-18', 750, 'ALMACENADA', 'QR-2020-000001'),
(5, 'VIN-2020-000002', '2022-04-18', 750, 'ALMACENADA', 'QR-2020-000002'),
-- Botellas del lote L-2021-055
(6, 'VIN-2021-000001', '2023-04-20', 750, 'ALMACENADA', 'QR-2021-000001'),
(6, 'VIN-2021-000002', '2023-04-20', 750, 'ALMACENADA', 'QR-2021-000002'),
-- Botellas de vino blanco
(11, 'VIN-2018-W-000001', '2018-12-18', 750, 'ALMACENADA', 'QR-2018-W-000001'),
(11, 'VIN-2018-W-000002', '2018-12-18', 750, 'VENDIDA', 'QR-2018-W-000002'),
(12, 'VIN-2019-W-000001', '2019-12-16', 750, 'ALMACENADA', 'QR-2019-W-000001'),
(12, 'VIN-2019-W-000002', '2019-12-16', 750, 'ALMACENADA', 'QR-2019-W-000002');

-- ============================================
-- MOVIMIENTO_BOTELLA
-- ============================================

INSERT INTO movimiento_botella (botella_id, ubicacion_origen_id, ubicacion_destino_id, fecha_salida, fecha_llegada, responsable, observaciones) VALUES
-- VIN-2018-000347 (la del contexto)
(4, 3, 5, '2020-05-13 10:00:00', '2020-05-13 14:30:00', 'Juan Pérez', 'Traslado a exposición'),
(4, 5, 3, '2020-05-20 09:00:00', '2020-05-20 11:00:00', 'María García', 'Devolución a cava'),
(4, 3, 4, '2023-06-15 08:00:00', '2023-06-15 16:00:00', 'Carlos López', 'Venta a colección privada'),
-- VIN-2018-000349 (con incidente)
(6, 3, 5, '2020-05-13 10:00:00', '2020-05-13 14:30:00', 'Juan Pérez', 'Traslado a exposición'),
(6, 5, 3, '2020-08-25 09:00:00', '2020-08-25 12:00:00', 'Ana Martínez', 'Devolución tras exposición prolongada'),
-- VIN-2017-000003 (abierta)
(9, 3, 5, '2019-04-11 10:00:00', '2019-04-11 14:00:00', 'Juan Pérez', 'Traslado a catadores'),
(9, 5, NULL, '2019-04-12 18:00:00', NULL, 'Pedro Sánchez', 'Botella abierta en degustación'),
-- VIN-2019-000003 (en tránsito)
(15, 3, 6, '2024-01-10 08:00:00', NULL, 'Luis Rodríguez', 'Envío a cliente internacional'),
-- Otros movimientos
(1, 3, 3, '2020-05-13 10:00:00', '2020-05-13 10:30:00', 'Juan Pérez', 'Reubicación dentro de cava'),
(2, 3, 2, '2021-03-01 09:00:00', '2021-03-01 10:00:00', 'María García', 'Traslado a cava secundaria'),
(10, 3, 2, '2019-04-11 10:00:00', '2019-04-11 11:00:00', 'Juan Pérez', 'Traslado a cava secundaria'),
(11, 3, 2, '2018-12-19 10:00:00', '2018-12-19 11:00:00', 'Juan Pérez', 'Traslado a cava secundaria'),
(13, 3, 2, '2022-04-19 10:00:00', '2022-04-19 11:00:00', 'María García', 'Traslado a cava secundaria');

-- ============================================
-- CATADORES
-- ============================================

INSERT INTO catador (nombre, especialidad, pais) VALUES
('Robert Parker Jr.', 'Vinos tintos', 'Estados Unidos'),
('James Suckling', 'Vinos tintos', 'Estados Unidos'),
('Jancis Robinson', 'Vinos generales', 'Reino Unido'),
('Tim Atkin', 'Vinos españoles', 'Reino Unido'),
('Luis Gutiérrez', 'Vinos españoles', 'España'),
('Guía Peñín', 'Vinos españoles', 'España'),
('Antonio Galloni', 'Vinos italianos', 'Estados Unidos'),
('Neal Martin', 'Vinos de Burdeos', 'Reino Unido');

-- ============================================
-- DEGUSTACIÓN
-- ============================================

INSERT INTO degustacion (botella_id, catador_id, fecha, temperatura_servicio, puntuacion_global, observaciones) VALUES
-- VIN-2018-000347 (del contexto)
(4, 1, '2023-08-15', 18.0, 92.4, 'Excelente estructura, taninos bien integrados'),
(4, 2, '2023-09-20', 18.5, 91.2, 'Fruta negra intensa, final largo'),
(4, 3, '2023-10-05', 17.5, 90.8, 'Elegante y complejo'),
-- VIN-2018-000001
(1, 4, '2022-06-10', 18.0, 89.5, 'Buena acidez, equilibrado'),
(1, 5, '2022-07-15', 18.5, 90.2, 'Crianza bien integrada'),
-- VIN-2017-000002
(10, 1, '2020-05-20', 18.0, 88.7, 'Listo para beber'),
(10, 2, '2020-06-25', 18.5, 89.1, 'Buena evolución'),
-- VIN-2019-000001
(13, 4, '2023-03-12', 17.5, 91.8, 'Prometedor, necesita tiempo'),
(13, 5, '2023-04-18', 18.0, 92.1, 'Excelente potencial de guarda'),
-- VIN-2020-000001
(16, 4, '2024-02-10', 18.0, 90.5, 'Joven pero con estructura'),
(16, 5, '2024-03-15', 18.5, 91.0, 'Buena expresión varietal'),
-- Vinos blancos
(18, 3, '2019-08-20', 10.0, 88.5, 'Fresco y cítrico'),
(18, 6, '2019-09-25', 10.5, 89.0, 'Buena acidez'),
(20, 3, '2020-09-15', 11.0, 87.8, 'Aromático y ligero'),
(20, 6, '2020-10-20', 11.5, 88.2, 'Ideal para pescados');

-- ============================================
-- EVALUACIÓN SENSORIAL
-- ============================================

INSERT INTO evaluacion_sensorial (degustacion_id, aroma, acidez, cuerpo, taninos, persistencia, complejidad, equilibrio) VALUES
-- VIN-2018-000347 (del contexto)
(1, 9.1, 8.7, 9.4, 8.9, 9.2, 9.6, 9.5),
(2, 8.9, 8.5, 9.2, 8.7, 9.0, 9.4, 9.3),
(3, 9.0, 8.6, 9.3, 8.8, 9.1, 9.5, 9.4),
-- VIN-2018-000001
(4, 8.5, 8.2, 8.8, 8.4, 8.7, 8.9, 8.8),
(5, 8.7, 8.4, 9.0, 8.6, 8.9, 9.1, 9.0),
-- VIN-2017-000002
(6, 8.3, 8.0, 8.5, 8.2, 8.4, 8.6, 8.5),
(7, 8.4, 8.1, 8.6, 8.3, 8.5, 8.7, 8.6),
-- VIN-2019-000001
(8, 8.8, 8.5, 9.1, 8.7, 9.0, 9.3, 9.2),
(9, 9.0, 8.7, 9.3, 8.9, 9.2, 9.5, 9.4),
-- VIN-2020-000001
(10, 8.6, 8.3, 8.9, 8.5, 8.8, 9.0, 8.9),
(11, 8.8, 8.5, 9.1, 8.7, 9.0, 9.2, 9.1),
-- Vinos blancos
(12, 8.2, 8.8, 7.5, 7.0, 8.0, 8.4, 8.3),
(13, 8.4, 9.0, 7.7, 7.2, 8.2, 8.6, 8.5),
(14, 8.0, 8.6, 7.3, 6.8, 7.8, 8.2, 8.1),
(15, 8.2, 8.8, 7.5, 7.0, 8.0, 8.4, 8.3);

-- ============================================
-- ANÁLISIS QUÍMICO
-- ============================================

INSERT INTO analisis_quimico (botella_id, fecha, ph, acidez_total, azucar_residual, alcohol, sulfitos, densidad, laboratorio) VALUES
-- VIN-2018-000347 (del contexto)
(4, '2023-06-01', 3.41, 5.2, 2.8, 14.2, 120.5, 0.995, 'LabVino Premium'),
(4, '2022-05-15', 3.42, 5.3, 2.9, 14.1, 125.0, 0.996, 'LabVino Premium'),
-- VIN-2018-000001
(1, '2022-06-01', 3.43, 5.1, 3.0, 14.0, 118.0, 0.994, 'LabVino Premium'),
-- VIN-2017-000002
(10, '2020-05-01', 3.45, 5.4, 3.2, 13.8, 130.0, 0.997, 'LabVino Premium'),
-- VIN-2019-000001
(13, '2023-03-01', 3.40, 5.0, 2.7, 14.3, 115.0, 0.993, 'LabVino Premium'),
-- VIN-2020-000001
(16, '2024-02-01', 3.42, 5.2, 2.8, 14.1, 122.0, 0.995, 'LabVino Premium'),
-- Vinos blancos
(18, '2019-08-01', 3.25, 6.8, 4.5, 13.5, 140.0, 0.990, 'LabVino Premium'),
(20, '2020-09-01', 3.28, 6.5, 4.2, 13.2, 135.0, 0.991, 'LabVino Premium');

-- ============================================
-- INCIDENTES
-- ============================================

INSERT INTO incidente (botella_id, tipo, fecha_inicio, fecha_fin, descripcion, severidad, resuelto) VALUES
-- VIN-2018-000349 (botella dañada)
(6, 'TEMPERATURA_ALTA', '2020-07-15 00:00:00', '2020-08-25 18:00:00', 'Exposición prolongada en sala de exposición sin control climático', 'ALTA', true),
(6, 'HUMEDAD_EXCESIVA', '2020-07-20 00:00:00', '2020-08-20 23:59:00', 'Humedad superior al 85% durante exposición', 'MEDIA', true),
-- VIN-2017-000003 (botella abierta)
(9, 'CORCHO_DEFECTUOSO', '2019-04-12 18:00:00', '2019-04-12 18:30:00', 'Corcho con TCA detectado en degustación', 'MEDIA', true),
-- VIN-2019-000003 (en tránsito)
(15, 'TRANSPORTE_INADECUADO', '2024-01-10 08:00:00', NULL, 'Retraso en transporte internacional, temperatura no controlada', 'MEDIA', false),
-- Otros incidentes
(2, 'ETIQUETA_DAÑADA', '2021-06-15 10:00:00', '2021-06-15 10:30:00', 'Etiqueta deteriorada por humedad', 'BAJA', true),
(7, 'BOTELLA_DAÑADA', '2023-08-20 14:00:00', '2023-08-20 14:15:00', 'Golpe durante reubicación, microfisura detectada', 'ALTA', true);

-- ============================================
-- MEDICIONES DE SENSORES (IoT)
-- ============================================

-- Mediciones de temperatura en parcela P-17 (sensor 1)
INSERT INTO medicion_sensor (sensor_id, timestamp, valor) VALUES
-- 2018 (año de la cosecha del contexto)
(1, '2018-06-01 00:00:00', 18.5),
(1, '2018-06-01 06:00:00', 16.2),
(1, '2018-06-01 12:00:00', 24.8),
(1, '2018-06-01 18:00:00', 21.3),
(1, '2018-07-15 00:00:00', 22.1),
(1, '2018-07-15 06:00:00', 19.8),
(1, '2018-07-15 12:00:00', 28.5),
(1, '2018-07-15 18:00:00', 25.2),
(1, '2018-08-15 00:00:00', 23.4),
(1, '2018-08-15 06:00:00', 20.1),
(1, '2018-08-15 12:00:00', 29.8),
(1, '2018-08-15 18:00:00', 26.5),
-- 2019
(1, '2019-06-01 12:00:00', 25.2),
(1, '2019-07-15 12:00:00', 27.8),
(1, '2019-08-15 12:00:00', 30.1),
-- 2020
(1, '2020-06-01 12:00:00', 24.5),
(1, '2020-07-15 12:00:00', 26.9),
(1, '2020-08-15 12:00:00', 28.7),
-- 2021 (año con anomalía de temperatura)
(1, '2021-06-01 12:00:00', 26.8),
(1, '2021-07-15 12:00:00', 31.5), -- Anomalía: temperatura alta
(1, '2021-07-16 12:00:00', 32.2), -- Anomalía: temperatura muy alta
(1, '2021-07-17 12:00:00', 30.8),
(1, '2021-08-15 12:00:00', 29.5),
-- 2022
(1, '2022-06-01 12:00:00', 25.8),
(1, '2022-07-15 12:00:00', 28.2),
(1, '2022-08-15 12:00:00', 30.5),
-- 2023
(1, '2023-06-01 12:00:00', 26.2),
(1, '2023-07-15 12:00:00', 29.1),
(1, '2023-08-15 12:00:00', 31.2),
-- 2024
(1, '2024-06-01 12:00:00', 25.5),
(1, '2024-07-15 12:00:00', 28.8),
(1, '2024-08-15 12:00:00', 30.9);

-- Mediciones de humedad en parcela P-17 (sensor 2)
INSERT INTO medicion_sensor (sensor_id, timestamp, valor) VALUES
(2, '2018-06-01 00:00:00', 75.2),
(2, '2018-06-01 06:00:00', 82.5),
(2, '2018-06-01 12:00:00', 58.3),
(2, '2018-06-01 18:00:00', 65.8),
(2, '2018-07-15 12:00:00', 52.1),
(2, '2018-08-15 12:00:00', 48.5),
(2, '2019-07-15 12:00:00', 55.3),
(2, '2020-07-15 12:00:00', 50.8),
(2, '2021-07-15 12:00:00', 42.5), -- Anomalía: sequía
(2, '2021-07-16 12:00:00', 40.2), -- Anomalía: sequía severa
(2, '2021-07-17 12:00:00', 45.8),
(2, '2022-07-15 12:00:00', 53.2),
(2, '2023-07-15 12:00:00', 51.5),
(2, '2024-07-15 12:00:00', 54.8);

-- Mediciones de precipitación en parcela P-17 (sensor 3)
INSERT INTO medicion_sensor (sensor_id, timestamp, valor) VALUES
(3, '2018-06-01 00:00:00', 0.0),
(3, '2018-06-15 12:00:00', 15.2),
(3, '2018-07-01 12:00:00', 8.5),
(3, '2018-07-15 12:00:00', 0.0),
(3, '2018-08-01 12:00:00', 22.3),
(3, '2018-08-15 12:00:00', 0.0),
(3, '2019-07-15 12:00:00', 5.2),
(3, '2020-07-15 12:00:00', 12.8),
(3, '2021-07-15 12:00:00', 0.0), -- Anomalía: sin lluvia
(3, '2021-08-15 12:00:00', 2.5), -- Anomalía: muy poca lluvia
(3, '2022-07-15 12:00:00', 18.5),
(3, '2023-07-15 12:00:00', 14.2),
(3, '2024-07-15 12:00:00', 16.8);

-- ============================================
-- FIN DE DATOS DE PRUEBA
-- ============================================<arg_value><arg_key>EmptyFile</arg_key><arg_value>false
