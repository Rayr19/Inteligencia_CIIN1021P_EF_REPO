import csv
import pyodbc

servidor = "localhost"
base_datos = "DataSaludPeru"
usuario = "sa"
contrasena = "190506"
ruta_csv = r"C:\datos\datos_abiertos_vigilancia_dengue_2000_2025_0.csv"

cadena_conexion = (
    "DRIVER={ODBC Driver 17 for SQL Server};"
    f"SERVER={servidor};"
    f"DATABASE={base_datos};"
    f"UID={usuario};"
    f"PWD={contrasena};"
)

sql_insert = """
INSERT INTO dbo.T_Dengue (
    departamento, provincia, distrito, localidad, enfermedad,
    ano, semana, diagnostic, tipo_dx, diresa,
    ubigeo, localcod, edad, tipo_edad, sexo
)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
"""

conexion = pyodbc.connect(cadena_conexion)
cursor = conexion.cursor()
cursor.fast_executemany = True

lote = []
tamano_lote = 10000
total_insertadas = 0

archivo = open(ruta_csv, mode="r", encoding="utf-8-sig", newline="")
lector = csv.reader(archivo, delimiter=";")

next(lector, None)

for fila in lector:
    if not fila or len(fila) < 15:
        continue

    ano = int(fila[5].strip()) if fila[5].strip() else None
    semana = int(fila[6].strip()) if fila[6].strip() else None
    edad = int(fila[12].strip()) if fila[12].strip() else None

    valores = (
        fila[0].strip(),
        fila[1].strip(),
        fila[2].strip(),
        fila[3].strip(),
        fila[4].strip(),
        ano,
        semana,
        fila[7].strip(),
        fila[8].strip(),
        fila[9].strip(),
        fila[10].strip(),
        fila[11].strip(),
        edad,
        fila[13].strip(),
        fila[14].strip(),
    )
    lote.append(valores)

    if len(lote) >= tamano_lote:
        cursor.executemany(sql_insert, lote)
        conexion.commit()
        total_insertadas += len(lote)
        print(f"Insertadas: {total_insertadas} filas")
        lote.clear()

if lote:
    cursor.executemany(sql_insert, lote)
    conexion.commit()
    total_insertadas += len(lote)
    print(f"Insertadas: {total_insertadas} filas")

archivo.close()
cursor.close()
conexion.close()
print("Terminado. Total insertadas:", total_insertadas)