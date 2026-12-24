# CRAI | Sistema de Gestión Bibliotecaria

**Proyecto académico de software · C# / ASP.NET MVC 5 / SQL Server**

Aplicación web para administrar un catálogo bibliográfico, editoriales y operaciones internas de circulación. Esta rama presenta la evolución técnica de un sistema existente: diagnóstico, estabilización, seguridad, refactorización y calidad verificable en laboratorio.

[Arquitectura](docs/portfolio/ARQUITECTURA.md) · [Caso de estudio](docs/portfolio/CASO_DE_ESTUDIO.md) · [Galería](docs/portfolio/CAPTURAS.md) · [Evidencias](.brain/EVIDENCIAS_FASE5.md)

## Funcionalidades

- Autenticación con roles Admin y Alumno, autorización por operación y protección CSRF.
- Catálogo paginado y búsqueda; CRUD de libros; alta, edición y consulta de editoriales.
- Importación y exportación XLSX; importación validada y atómica.
- Bandeja de selección y registro interno de circulación (venta sintética en pruebas); precios calculados en servidor, stock consistente y transacciones SQL. **No integra pasarelas de pago.**
- Alertas de presentación tipadas, navegación adaptable, correlación de errores y métricas de solicitudes.

## Arquitectura y tecnologías

| Capa | Tecnología / responsabilidad |
|---|---|
| Presentación | Razor, Bootstrap 5.2.3, jQuery 3.7.0 |
| Aplicación | ASP.NET MVC 5.2.9, .NET Framework 4.8, C# |
| Dominio | Entidades, DTO, reglas de catálogo y carrito |
| Persistencia | ADO.NET, SQL Server, procedimientos almacenados y transacciones |
| Excel | ClosedXML 0.105.0 |
| Calidad | GitHub Actions, MSBuild, PowerShell, Edge headless/Playwright, OSV |

```mermaid
flowchart TB
    B[Navegador Razor / Bootstrap] --> M[Controladores MVC y filtros]
    M --> D[Reglas y DTO del dominio]
    M --> X[ExcelCatalog / LoginThrottle]
    M --> R[DAO ADO.NET]
    R --> S[(SQL Server)]
    M --> F[FlashMessage / Razor]
```

Consultar [arquitectura y modelo relacional](docs/portfolio/ARQUITECTURA.md). No es una implementación de Clean Architecture completa ni un conjunto de microservicios; se trata de un monolito organizado por responsabilidades.

## Evidencia reproducible

Código verificado en F5: [5ea8e9e](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/commit/5ea8e9eb700f949b736dd0fa324b7ec35437d04e). [Ejecución CI 51659010519](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51659010519) — 4/4 trabajos aprobados tras reintento de LocalDB.

| Medición de laboratorio | Windows 2022 | Windows 2025 |
|---|---:|---:|
| Marcadores PASS distintos | 50 | 50 |
| Solicitudes GET exitosas | 120/120 | 120/120 |
| Latencia p95 | 46 ms | 67 ms |
| Latencia máxima | 55 ms | 77 ms |

2.000 libros sintéticos y seis sesiones independientes por entorno; sin cambios de inventario. Respaldo/restauración y migración aislada aprobados; 34 consultas OSV sin coincidencias conocidas en ese alcance. Estas cifras no son un SLA ni certificación de seguridad, rendimiento o accesibilidad para producción.

## Reproducir localmente (laboratorio desechable)

Requisitos: Windows con Visual Studio/MSBuild, targeting pack .NET Framework 4.8, NuGet, SQL Server LocalDB, IIS Express, Node.js/npm y Microsoft Edge. Permitir restauración de paquetes desde fuentes públicas.

```powershell
git clone --branch professionalization/phase-6-portfolio --single-branch https://github.com/jvelazco03/Sistema-CRAI-ASPNET.git
cd Sistema-CRAI-ASPNET
powershell -NoProfile -File scripts/phase3/Invoke-Regression.ps1
```

El arnés crea una instancia LocalDB y cuentas ficticias temporales, restaura dependencias, compila Release, inicia IIS Express en localhost, ejecuta las pruebas y limpia el entorno. No hay contraseñas predeterminadas. Ejecutar exclusivamente sobre una copia desechable, no en una instalación real.

**Advertencia:** no ejecutar todo `Libreria.sql` en una base existente: contiene inicialización destructiva. La adopción real exige copia aislada, respaldo, revisión de migración y restablecimiento controlado de cuentas. Ver [runbook](.brain/RUNBOOK_FASE3_RECUPERACION.md) y [guía F3](scripts/phase3/README.md).

## Estado y alcance

Las primeras cinco fases están cerradas en laboratorio. F6 prepara la presentación profesional sin modificar el código validado ni desplegar la aplicación. Quedan requisitos de preproducción: HTTPS, monitoreo persistente, accesibilidad manual, carga sostenida, escala multiworker y recuperación operacional. Ver [brain](.brain/INDEX.md).

Proyecto académico gestionado en el repositorio de `jvelazco03`; no se declara una licencia de reutilización inexistente ni afiliación oficial con una biblioteca/institución. La titularidad de contribuciones y recursos de terceros debe revisarse antes de distribuir o reutilizar fuera del alcance autorizado.
