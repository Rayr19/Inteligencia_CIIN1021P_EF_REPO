db.casos_dengue.insertMany([
  {
    id_dengue_sql: 1,
    fuente_relacional: "DataSaludPeru",
    ubicacion: {
      departamento: "LA LIBERTAD",
      provincia: "SANCHEZ CARRION",
      distrito: "HUAMACHUCO",
      ubigeo: "130401"
    },
    enfermedad: "DENGUE SIN SIGNOS DE ALARMA",
    ano: 2025,
    semana: 12,
    diagnostic: "A97.0",
    tipo_dx: "P",
    edad: 24,
    sexo: "F",
    campos_flexibles: {
      observacion: "Registro inicial de prueba",
      requiere_visita: true
    }
  },
  {
    id_dengue_sql: 2,
    fuente_relacional: "DataSaludPeru",
    ubicacion: {
      departamento: "LA LIBERTAD",
      provincia: "PATAZ",
      distrito: "TAYABAMBA",
      ubigeo: "130501"
    },
    enfermedad: "DENGUE CON SIGNOS DE ALARMA",
    ano: 2025,
    semana: 14,
    diagnostic: "A97.1",
    tipo_dx: "C",
    edad: 15,
    sexo: "M",
    campos_flexibles: {
      alerta_epidemiologica: true
    }
  }
])

// READ
db.casos_dengue.find({ "ubicacion.provincia": "SANCHEZ CARRION", ano: 2025 })

// UPDATE
db.casos_dengue.updateOne(
  { id_dengue_sql: 1 },
  { $set: { tipo_dx: "C", "campos_flexibles.estado": "Confirmado" } }
)
db.casos_dengue.find({ id_dengue_sql: 1 })

// DELETE
db.casos_dengue.deleteOne({ id_dengue_sql: 2 })
db.casos_dengue.find()
```[cite: 1, 2]