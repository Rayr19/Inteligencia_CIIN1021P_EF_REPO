import csv
import pyodbc

servidor = "localhost"
base_datos = "DataSaludPeru"
usuario = "sa"
contrasena = "190506"
ruta_csv = r"C:\datos\OPENDATA_DS_01_2025_01_06_ATENCIONES.csv"

cadena_conexion = (
    "DRIVER={ODBC Driver 17 for SQL Server};"
    f"SERVER={servidor};"
    f"DATABASE={base_datos};"
    f"UID={usuario};"
    f"PWD={contrasena};"
)

sql_insert = """
INSERT INTO dbo.atenciones_sis_la_libertad (
    anio, mes, region, provincia, ubigeo_distrito, distrito,
    cod_unidad_ejecutora, desc_unidad_ejecutora, cod_ipress, ipress,
    nivel_eess, plan_seguro, cod_servicio, desc_servicio,
    sexo, grupo_edad, atenciones
)
VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
"""

conexion = pyodbc.connect(cadena_conexion)
cursor = conexion.cursor()
cursor.fast_executemany = True

lote = []
tamano_lote = 10000
total_insertadas = 0

archivo = open(ruta_csv, mode="r", encoding="utf-8-sig", newline="")
lector = csv.reader(archivo, delimiter=",")

next(lector, None)

for fila in lector:
    if not fila or len(fila) < 17:
        continue

    anio = int(fila[0].strip()) if fila[0].strip() else None
    mes = int(fila[1].strip()) if fila[1].strip() else None
    atenciones = int(fila[16].strip()) if fila[16].strip() else 0

    valores = (
        anio,
        mes,
        fila[2].strip(),
        fila[3].strip(),
        fila[4].strip(),
        fila[5].strip(),
        fila[6].strip(),
        fila[7].strip(),
        fila[8].strip(),
        fila[9].strip(),
        fila[10].strip(),
        fila[11].strip(),
        fila[12].strip(),
        fila[13].strip(),
        fila[14].strip(),
        fila[15].strip(),
        atenciones,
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