-- ============================================================
--  Casa Tracker — Migración Supabase (PostgreSQL)
--  Pega esto en el SQL Editor de tu proyecto Supabase
-- ============================================================

CREATE TABLE IF NOT EXISTS categorias (
  id    TEXT PRIMARY KEY,
  label TEXT NOT NULL,
  icono TEXT NOT NULL,
  orden INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE IF NOT EXISTS hitos (
  id             SERIAL PRIMARY KEY,
  categoria_id   TEXT NOT NULL REFERENCES categorias(id),
  nombre         TEXT NOT NULL,
  estado         TEXT NOT NULL DEFAULT 'pendiente'
                   CHECK (estado IN ('pendiente','en_progreso','completado','bloqueado')),
  prioridad      TEXT NOT NULL DEFAULT 'media'
                   CHECK (prioridad IN ('alta','media','baja')),
  responsable    TEXT,
  fecha_inicio   DATE,
  fecha_fin      DATE,
  presupuesto    NUMERIC(14,2),
  costo_real     NUMERIC(14,2),
  notas          TEXT,
  creado_en      TIMESTAMPTZ NOT NULL DEFAULT now(),
  actualizado_en TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Trigger para updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.actualizado_en = now(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER hitos_updated
  BEFORE UPDATE ON hitos
  FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- Habilitar Row Level Security (recomendado)
ALTER TABLE hitos      ENABLE ROW LEVEL SECURITY;
ALTER TABLE categorias ENABLE ROW LEVEL SECURITY;

-- Política: acceso público (ajusta si quieres auth)
CREATE POLICY "public_all" ON hitos      FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "public_all" ON categorias FOR ALL USING (true) WITH CHECK (true);

-- ============================================================
--  Seed
-- ============================================================

INSERT INTO categorias VALUES
  ('terreno',       'Terreno & Preparación', '⛰️',  1),
  ('fundacion',     'Fundación & Radier',    '🏗️',  2),
  ('estructura',    'Estructura',             '🔩',  3),
  ('envolvente',    'Envolvente',             '🏠',  4),
  ('instalaciones', 'Instalaciones',          '⚡',  5),
  ('terminaciones', 'Terminaciones',          '🎨',  6),
  ('exterior',      'Exterior',               '🌿',  7)
ON CONFLICT (id) DO NOTHING;

INSERT INTO hitos (categoria_id, nombre, prioridad) VALUES
  ('terreno',       'Levantamiento topográfico',                  'alta'),
  ('terreno',       'Permiso de construcción municipal',          'alta'),
  ('terreno',       'Limpieza y nivelación del terreno',          'media'),
  ('terreno',       'Estudio de suelo / mecánica de suelos',      'alta'),
  ('fundacion',     'Trazado y replanteo de fundaciones',         'alta'),
  ('fundacion',     'Excavación de zanjas',                       'alta'),
  ('fundacion',     'Armado de enfierradura',                     'alta'),
  ('fundacion',     'Hormigonado de vigas de fundación',          'alta'),
  ('fundacion',     'Fabricación del radier',                     'alta'),
  ('fundacion',     'Curado y fraguado del hormigón (28 días)',   'alta'),
  ('estructura',    'Compra de paneles SIP',                      'alta'),
  ('estructura',    'Montaje de muros con paneles SIP',           'alta'),
  ('estructura',    'Estructura de techo / cerchas',              'alta'),
  ('estructura',    'Cubierta de techo (tejuela/zinc/membrana)',  'alta'),
  ('envolvente',    'Compra de ventanas',                         'alta'),
  ('envolvente',    'Instalación de ventanas y marcos',           'alta'),
  ('envolvente',    'Compra de puertas exteriores',               'alta'),
  ('envolvente',    'Instalación de siding exterior',             'alta'),
  ('envolvente',    'Impermeabilización y sellados',              'media'),
  ('instalaciones', 'Instalación eléctrica (cañerías/cableado)',  'alta'),
  ('instalaciones', 'Tablero eléctrico y empalme',               'alta'),
  ('instalaciones', 'Instalación de agua potable',               'alta'),
  ('instalaciones', 'Instalación de alcantarillado/fosa séptica','alta'),
  ('instalaciones', 'Sistema de calefacción',                    'media'),
  ('terminaciones', 'Tabiques y cielos interiores',              'media'),
  ('terminaciones', 'Instalación de pisos',                      'media'),
  ('terminaciones', 'Pintura interior',                          'baja'),
  ('terminaciones', 'Cocina y muebles empotrables',              'media'),
  ('terminaciones', 'Baños (revestimientos, artefactos)',        'media'),
  ('terminaciones', 'Puertas interiores y marcos',               'baja'),
  ('exterior',      'Cierre perimetral / cerco',                 'baja'),
  ('exterior',      'Acceso y pavimentación exterior',           'baja'),
  ('exterior',      'Jardín y paisajismo',                       'baja'),
  ('exterior',      'Recepción final de obras (inspección)',     'alta');
