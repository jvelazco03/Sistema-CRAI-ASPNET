# CRAI F2 — baseline de Windows
Ejecutar únicamente en Windows desechable (no producción). Requisitos: VS con ASP.NET clásico/MSBuild, targeting pack 4.8, NuGet, SQL Server LocalDB, IIS Express.
Desde raíz: `powershell -NoProfile -File scripts/phase2/Invoke-Baseline.ps1`.
El script intenta restaurar y compilar Release, crea una instancia LocalDB y una base exclusivas, aplica sólo lotes DDL revisados, crea fixtures ficticios, comprueba login y lectura de catálogo vía loopback y restaura Web.config. No ejecuta el bloque de reset ni los datos originales del SQL. Salida CRAI_EVIDENCE saneada, sin logs crudos ni datos sensibles. Ninguna prueba de ventas o CRUD completo queda aprobada sólo por pasar este smoke.
El workflow se limita al push de estos archivos en la rama F2, ejecutor estándar Windows para repo público, permisos contents:read, sin artefactos de pago ni despliegue. Ejecutar sólo mientras el repositorio siga público.
