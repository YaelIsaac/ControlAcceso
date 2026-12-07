# ==========================================================
#  bd.py  ->  Conexión con SQL Server
# ==========================================================
import os
import pyodbc
from flask import g

SERVIDOR = os.getenv('CA_DB_SERVER', 'localhost')     # ej. localhost\SQLEXPRESS
BASE_DATOS = 'DB_ControlAcceso'


def driver():
    """Elige el driver ODBC de SQL Server que esté instalado."""
    instalados = pyodbc.drivers()
    for nombre in ('ODBC Driver 18 for SQL Server', 'ODBC Driver 17 for SQL Server', 'SQL Server'):
        if nombre in instalados:
            return nombre
    raise RuntimeError('No hay un driver ODBC de SQL Server instalado.')


def cadena(base=BASE_DATOS):
    d = driver()
    texto = 'DRIVER={%s};SERVER=%s;DATABASE=%s;Trusted_Connection=yes;' % (d, SERVIDOR, base)
    if '18' in d:
        texto += 'TrustServerCertificate=yes;'
    return texto


def conexion():
    """Una sola conexión por petición."""
    if 'db' not in g:
        g.db = pyodbc.connect(cadena(), timeout=10)
    return g.db


def cerrar(error=None):
    db = g.pop('db', None)
    if db is not None:
        db.close()


def consultar(sql, params=()):
    """SELECT: regresa una lista de diccionarios (se recuerda durante la petición)."""
    memoria = g.setdefault('memoria', {})
    clave = (sql, tuple(params))
    if clave not in memoria:
        cur = conexion().cursor()
        cur.execute(sql, params)
        columnas = [c[0] for c in cur.description]
        memoria[clave] = [dict(zip(columnas, fila)) for fila in cur.fetchall()]
    # Copias, para que cambiar un resultado no altere lo recordado
    return [dict(fila) for fila in memoria[clave]]


def ejecutar(sql, params=()):
    """INSERT / UPDATE: guarda los cambios."""
    cur = conexion().cursor()
    cur.execute(sql, params)
    conexion().commit()
    g.pop('memoria', None)   # los datos cambiaron
