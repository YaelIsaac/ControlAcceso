# Sistema de Control de Acceso – Biblioteca UTNG (Flask + Bootstrap 5)

## Cómo ejecutarlo
Requisitos: Windows, Python 3, SQL Server encendido y su driver ODBC.

1. Doble clic en `iniciar.bat` (instala dependencias, crea la base de datos y arranca).
2. Abrir en el navegador: http://127.0.0.1:5000
3. Usuario de prueba: **admin** / **admin**

Si tu SQL Server es Express, antes escribe en la terminal `set CA_DB_SERVER=localhost\SQLEXPRESS` y ejecuta `iniciar.bat` desde ahí.

## Estructura del proyecto
```
ControlAcceso/
├── app.py              Arranca Flask y une las partes
├── modelos/            MODELO
│   ├── bd.py               Conexión con SQL Server
│   ├── datos.py            Consultas de usuarios y accesos
│   └── reportes.py         Cálculo de los 8 reportes y la gráfica
├── templates/          VISTA: pantallas HTML con Jinja2
├── static/             VISTA: CSS, JavaScript y Bootstrap
├── controladores/      CONTROLADOR
│   └── web.py              Rutas y validaciones del servidor
├── base_datos/         Script DB_ControlAcceso.sql
├── crear_bd.py         Crea la base y carga datos iniciales
└── iniciar.bat         Arranque local
```

## Notas
- La matrícula tiene 10 dígitos; el teléfono, 10 dígitos.
- Los datos se guardan en SQL Server (base DB_ControlAcceso), con el modelo relacional de la documentación.
- La contraseña del administrador se guarda cifrada; los formularios tienen protección CSRF.
- El diseño usa Bootstrap 5.3 (rejilla, navbar colapsable, tarjetas, tablas, formularios) y es responsivo.
- El modo oscuro usa el atributo `data-bs-theme` de Bootstrap.
