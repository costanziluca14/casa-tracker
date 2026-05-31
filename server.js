import "dotenv/config";
// ============================================================
//  Casa Tracker — Backend (Node.js + Express)
//  Modo LOCAL:  usa sql.js (SQLite en memoria, sin compilar)
//  Modo NUBE:   usa Supabase
// ============================================================

import express from "express";
import cors from "cors";
import path from "path";
import fs from "fs";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const app = express();
const PORT = process.env.PORT || 3000;
const USE_SUPABASE = !!process.env.SUPABASE_URL;

app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, "public")));

// ── DB adapter ─────────────────────────────────────────────

let db;

if (USE_SUPABASE) {
  const { createClient } = await import("@supabase/supabase-js");
  const supabase = createClient(process.env.SUPABASE_URL, process.env.SUPABASE_ANON_KEY);

  db = {
    async all(table, filters = {}) {
      let q = supabase.from(table).select("*");
      for (const [k, v] of Object.entries(filters)) q = q.eq(k, v);
      const { data, error } = await q.order("id");
      if (error) throw error;
      return data;
    },
    async get(table, id) {
      const { data, error } = await supabase.from(table).select("*").eq("id", id).single();
      if (error) throw error;
      return data;
    },
    async insert(table, row) {
      const { data, error } = await supabase.from(table).insert(row).select().single();
      if (error) throw error;
      return data;
    },
    async update(table, id, changes) {
      const { data, error } = await supabase.from(table).update(changes).eq("id", id).select().single();
      if (error) throw error;
      return data;
    },
    async delete(table, id) {
      const { error } = await supabase.from(table).delete().eq("id", id);
      if (error) throw error;
    },
  };

  console.log("🌐 Usando Supabase:", process.env.SUPABASE_URL);

} else {
  // ── sql.js (SQLite puro JS, sin compilación nativa) ──
  const initSqlJs = (await import("sql.js")).default;
  const dbPath = path.join(__dirname, "db", "casa.db");

  const SQL = await initSqlJs();
  let sqliteDb;

  if (fs.existsSync(dbPath)) {
    const fileBuffer = fs.readFileSync(dbPath);
    sqliteDb = new SQL.Database(fileBuffer);
  } else {
    sqliteDb = new SQL.Database();
  }

  // Guardar a disco después de cada write
  function persist() {
    const data = sqliteDb.export();
    fs.mkdirSync(path.dirname(dbPath), { recursive: true });
    fs.writeFileSync(dbPath, Buffer.from(data));
  }

  // Inicializar esquema
  const schemaPath = path.join(__dirname, "db", "schema.sql");
  if (fs.existsSync(schemaPath)) {
    sqliteDb.run(fs.readFileSync(schemaPath, "utf8"));
    persist();
  }

  function runQuery(sql, params = []) {
    return sqliteDb.exec(sql, params);
  }

  function rowsToObjects(result) {
    if (!result || result.length === 0) return [];
    const { columns, values } = result[0];
    return values.map(row => {
      const obj = {};
      columns.forEach((col, i) => obj[col] = row[i]);
      return obj;
    });
  }

  db = {
    async all(table, filters = {}) {
      let sql = `SELECT * FROM ${table}`;
      const vals = Object.values(filters);
      const keys = Object.keys(filters);
      if (keys.length) sql += " WHERE " + keys.map(k => `${k} = ?`).join(" AND ");
      sql += " ORDER BY " + (table === "categorias" ? "orden" : "id");
      return rowsToObjects(sqliteDb.exec(sql, vals));
    },
    async get(table, id) {
      const r = rowsToObjects(sqliteDb.exec(`SELECT * FROM ${table} WHERE id = ?`, [id]));
      return r[0] || null;
    },
    async insert(table, row) {
      const keys = Object.keys(row).filter(k => row[k] !== undefined && row[k] !== null && row[k] !== "");
      const vals = keys.map(k => row[k]);
      sqliteDb.run(`INSERT INTO ${table} (${keys.join(",")}) VALUES (${keys.map(()=>"?").join(",")})`, vals);
      persist();
      const id = sqliteDb.exec("SELECT last_insert_rowid() as id")[0].values[0][0];
      return (await db.get(table, id));
    },
    async update(table, id, changes) {
      const keys = Object.keys(changes);
      sqliteDb.run(`UPDATE ${table} SET ${keys.map(k=>`${k}=?`).join(",")} WHERE id=?`, [...Object.values(changes), id]);
      persist();
      return (await db.get(table, id));
    },
    async delete(table, id) {
      sqliteDb.run(`DELETE FROM ${table} WHERE id=?`, [id]);
      persist();
    },
  };

  console.log("💾 Usando SQLite (sql.js):", dbPath);
}

// ── Routes ─────────────────────────────────────────────────

app.get("/api/categorias", async (_, res) => {
  res.json(await db.all("categorias"));
});

app.get("/api/hitos", async (req, res) => {
  const filters = {};
  if (req.query.categoria) filters.categoria_id = req.query.categoria;
  if (req.query.estado)    filters.estado = req.query.estado;
  res.json(await db.all("hitos", filters));
});

app.get("/api/hitos/:id", async (req, res) => {
  const h = await db.get("hitos", req.params.id);
  h ? res.json(h) : res.status(404).json({ error: "No encontrado" });
});

app.post("/api/hitos", async (req, res) => {
  const { categoria_id, nombre, estado="pendiente", prioridad="media",
          responsable, fecha_inicio, fecha_fin, presupuesto, costo_real, notas } = req.body;
  if (!nombre || !categoria_id) return res.status(400).json({ error: "nombre y categoria_id requeridos" });
  const nuevo = await db.insert("hitos", { categoria_id, nombre, estado, prioridad,
    responsable, fecha_inicio, fecha_fin, presupuesto, costo_real, notas });
  res.status(201).json(nuevo);
});

app.patch("/api/hitos/:id", async (req, res) => {
  const campos = ["categoria_id","nombre","estado","prioridad","responsable",
                  "fecha_inicio","fecha_fin","presupuesto","costo_real","notas"];
  const changes = {};
  for (const c of campos) if (req.body[c] !== undefined) changes[c] = req.body[c];
  if (!Object.keys(changes).length) return res.status(400).json({ error: "Sin cambios" });
  res.json(await db.update("hitos", req.params.id, changes));
});

app.delete("/api/hitos/:id", async (req, res) => {
  await db.delete("hitos", req.params.id);
  res.json({ ok: true });
});

app.get("/api/stats", async (_, res) => {
  const hitos = await db.all("hitos");
  const cats  = await db.all("categorias");
  const por_estado = {};
  for (const h of hitos) por_estado[h.estado] = (por_estado[h.estado] || 0) + 1;
  res.json({
    total: hitos.length,
    por_estado,
    presupuesto_total: hitos.reduce((s,h) => s+(h.presupuesto||0), 0),
    costo_total:       hitos.reduce((s,h) => s+(h.costo_real||0), 0),
    por_categoria: cats.map(c => ({
      ...c,
      total:       hitos.filter(h=>h.categoria_id===c.id).length,
      completados: hitos.filter(h=>h.categoria_id===c.id&&h.estado==="completado").length,
    })),
  });
});

app.get("*", (_, res) => res.sendFile(path.join(__dirname, "public", "index.html")));

app.listen(PORT, () => console.log(`\n✅  Casa Tracker en http://localhost:${PORT}\n`));
