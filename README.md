# 🏡 Casa Tracker

Tracker de hitos para construir tu casa — funciona en local con SQLite o en la nube con Supabase.

---

## ⚡ Inicio rápido — Modo LOCAL

```bash
# 1. Instalar dependencias
npm install

# 2. Correr el servidor
npm start

# 3. Abrir en el navegador
# http://localhost:3000
```

El archivo de base de datos `db/casa.db` se crea automáticamente la primera vez.

---

## ☁️ Modo NUBE (Supabase) — para compartir con tu pareja

### Paso 1 — Crear proyecto Supabase (gratis)

1. Ve a [supabase.com](https://supabase.com) → **New Project**
2. Elige nombre, contraseña y región (elige São Paulo para menor latencia desde Chile)

### Paso 2 — Crear las tablas

1. En tu proyecto Supabase → **SQL Editor**
2. Pega el contenido de `db/supabase_migration.sql`
3. Haz clic en **Run**

### Paso 3 — Configurar credenciales

```bash
# Copia el archivo de ejemplo
cp .env.example .env
```

Luego edita `.env` con tus credenciales:
- Ve a tu proyecto Supabase → **Settings → API**
- Copia **Project URL** → `SUPABASE_URL`
- Copia **anon / public key** → `SUPABASE_ANON_KEY`

### Paso 4 — Correr en modo nube

```bash
npm start
```

El servidor detecta automáticamente si `SUPABASE_URL` está configurado y usa Supabase en vez de SQLite.

---

## 📱 Acceso desde iPhone / Android

Con modo Supabase activo, cualquier persona con la URL del servidor puede acceder:
- Si lo corres en tu PC: comparte `http://IP_DE_TU_PC:3000` en la red local
- Si lo desplegás en Railway/Render: obtenés una URL pública `https://...`

---

## 🚀 Deploy en la nube (Railway — gratis)

1. Sube el proyecto a GitHub
2. Ve a [railway.app](https://railway.app) → New Project → Deploy from GitHub
3. Agrega las variables de entorno `SUPABASE_URL` y `SUPABASE_ANON_KEY`
4. Railway te da una URL pública — compártela con tu pareja

---

## 📊 Conectar a Power BI

1. Exporta el CSV desde la app (botón "CSV Power BI")
2. Sube el CSV a OneDrive
3. En Power BI Desktop → **Obtener datos → Web → URL de OneDrive**
4. Cada vez que exportes y subas el CSV, el dashboard de PBI se actualiza

---

## 📁 Estructura del proyecto

```
casa-tracker/
├── server.js              ← Backend Node.js (SQLite + Supabase)
├── package.json
├── .env.example           ← Plantilla de variables de entorno
├── db/
│   ├── schema.sql         ← Esquema SQLite (se aplica automático)
│   └── supabase_migration.sql  ← Pega esto en Supabase SQL Editor
└── public/
    └── index.html         ← Frontend completo (HTML/JS)
```

## 🔌 API REST

| Método | Ruta | Descripción |
|--------|------|-------------|
| GET | `/api/hitos` | Listar hitos (filtros: `?categoria=&estado=`) |
| GET | `/api/hitos/:id` | Detalle de un hito |
| POST | `/api/hitos` | Crear hito |
| PATCH | `/api/hitos/:id` | Actualizar campos |
| DELETE | `/api/hitos/:id` | Eliminar |
| GET | `/api/categorias` | Listar categorías |
| GET | `/api/stats` | Estadísticas generales |
