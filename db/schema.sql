-- ============================================================
--  Casa Tracker — Esquema SQL
--  Compatible con SQLite (local) y PostgreSQL/Supabase (nube)
-- ============================================================

-- Categorías de hitos
CREATE TABLE IF NOT EXISTS categorias (
  id   TEXT PRIMARY KEY,
  label TEXT NOT NULL,
  icono TEXT NOT NULL,
  orden INTEGER NOT NULL DEFAULT 0
);

-- Hitos de construcción
CREATE TABLE IF NOT EXISTS hitos (
  id            INTEGER PRIMARY KEY AUTOINCREMENT,
  categoria_id  TEXT NOT NULL REFERENCES categorias(id),
  nombre        TEXT NOT NULL,
  estado        TEXT NOT NULL DEFAULT 'pendiente'
                  CHECK (estado IN ('pendiente','en_progreso','completado','bloqueado')),
  prioridad     TEXT NOT NULL DEFAULT 'media'
                  CHECK (prioridad IN ('alta','media','baja')),
  responsable   TEXT,
  fecha_inicio  TEXT,   -- ISO date YYYY-MM-DD
  fecha_fin     TEXT,
  presupuesto   REAL,
  costo_real    REAL,
  notas         TEXT,
  creado_en     TEXT NOT NULL DEFAULT (datetime('now')),
  actualizado_en TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Trigger para actualizar timestamp (SQLite)
CREATE TRIGGER IF NOT EXISTS hitos_updated
  AFTER UPDATE ON hitos
  BEGIN
    UPDATE hitos SET actualizado_en = datetime('now') WHERE id = NEW.id;
  END;

-- ============================================================
--  Seed — Datos iniciales
-- ============================================================

INSERT OR IGNORE INTO categorias VALUES
  ('terreno',       'Terreno & Preparación', '⛰️',  1),
  ('fundacion',     'Fundación & Radier',    '🏗️',  2),
  ('estructura',    'Estructura',             '🔩',  3),
  ('envolvente',    'Envolvente',             '🏠',  4),
  ('instalaciones', 'Instalaciones',          '⚡',  5),
  ('terminaciones', 'Terminaciones',          '🎨',  6),
  ('exterior',      'Exterior',               '🌿',  7);

INSERT OR IGNORE INTO hitos (id, categoria_id, nombre, prioridad) VALUES
  (1,  'terreno',       'Levantamiento topográfico',                  'alta'),
  (2,  'terreno',       'Permiso de construcción municipal',          'alta'),
  (3,  'terreno',       'Limpieza y nivelación del terreno',          'media'),
  (4,  'terreno',       'Estudio de suelo / mecánica de suelos',      'alta'),
  (5,  'fundacion',     'Trazado y replanteo de fundaciones',         'alta'),
  (6,  'fundacion',     'Excavación de zanjas',                       'alta'),
  (7,  'fundacion',     'Armado de enfierradura',                     'alta'),
  (8,  'fundacion',     'Hormigonado de vigas de fundación',          'alta'),
  (9,  'fundacion',     'Fabricación del radier',                     'alta'),
  (10, 'fundacion',     'Curado y fraguado del hormigón (28 días)',   'alta'),
  (11, 'estructura',    'Compra de paneles SIP',                      'alta'),
  (12, 'estructura',    'Montaje de muros con paneles SIP',           'alta'),
  (13, 'estructura',    'Estructura de techo / cerchas',              'alta'),
  (14, 'estructura',    'Cubierta de techo (tejuela/zinc/membrana)',  'alta'),
  (15, 'envolvente',    'Compra de ventanas',                         'alta'),
  (16, 'envolvente',    'Instalación de ventanas y marcos',           'alta'),
  (17, 'envolvente',    'Compra de puertas exteriores',               'alta'),
  (18, 'envolvente',    'Instalación de siding exterior',             'alta'),
  (19, 'envolvente',    'Impermeabilización y sellados',              'media'),
  (20, 'instalaciones', 'Instalación eléctrica (cañerías/cableado)',  'alta'),
  (21, 'instalaciones', 'Tablero eléctrico y empalme',               'alta'),
  (22, 'instalaciones', 'Instalación de agua potable',               'alta'),
  (23, 'instalaciones', 'Instalación de alcantarillado/fosa séptica','alta'),
  (24, 'instalaciones', 'Sistema de calefacción',                    'media'),
  (25, 'terminaciones', 'Tabiques y cielos interiores',              'media'),
  (26, 'terminaciones', 'Instalación de pisos',                      'media'),
  (27, 'terminaciones', 'Pintura interior',                          'baja'),
  (28, 'terminaciones', 'Cocina y muebles empotrables',              'media'),
  (29, 'terminaciones', 'Baños (revestimientos, artefactos)',        'media'),
  (30, 'terminaciones', 'Puertas interiores y marcos',               'baja'),
  (31, 'exterior',      'Cierre perimetral / cerco',                 'baja'),
  (32, 'exterior',      'Acceso y pavimentación exterior',           'baja'),
  (33, 'exterior',      'Jardín y paisajismo',                       'baja'),
  (34, 'exterior',      'Recepción final de obras (inspección)',     'alta');
