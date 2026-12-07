# ==========================================================
#  Sistema de Control de Acceso - Biblioteca UTNG
#  app.py  ->  Arranca la aplicación y une las partes del MVC
#     Modelo:      modelos/
#     Vista:       templates/ y static/
#     Controlador: controladores/
#  Para ejecutar:   doble clic en iniciar.bat
# ==========================================================
import os
import secrets

import pyodbc
from flask import Flask
from flask_wtf.csrf import CSRFProtect

from controladores.web import web
from modelos import bd

app = Flask(__name__)
# Necesaria para session y flash. Si no hay variable de entorno se genera una al arrancar.
app.secret_key = os.getenv('CA_SECRET_KEY') or secrets.token_hex(32)
CSRFProtect(app)                        # protege los formularios POST
app.teardown_appcontext(bd.cerrar)      # cierra la conexión al terminar cada petición
app.register_blueprint(web)             # rutas del controlador


@app.errorhandler(pyodbc.Error)
def error_base(error):
    app.logger.exception('Error de base de datos')
    return ('No se pudo usar la base de datos. Revisa que SQL Server esté encendido '
            'y que hayas ejecutado crear_bd.py.'), 503


if __name__ == '__main__':
    app.run(host='127.0.0.1', port=5000)
