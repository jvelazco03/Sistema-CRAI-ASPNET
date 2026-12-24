# Fase 4 — arquitectura y mantenibilidad
Fecha: 2026-12-24 (Lima). Base: c038f910f9704725dc1e0fa13742e29116c7c036.
## Diagnóstico sobre base F3
- LibroController (343 líneas) valida libros, interpreta ZIP/XML/XLSX, accede al DAO y responde HTTP; exportación también construye XLSX.
- VentaController (149 líneas) mezcla sesión, reglas de cantidades y orquestación. VentaDAO acepta total de cliente aunque lo ignora.
- UsuarioController contiene contador de intentos dependiente de reloj real; sólo un proceso.
- Alert de dominio construye JavaScript, Razor lo renderiza sin codificar y SweetAlert se descarga de CDN no fijada.
- El GET de eliminación de libro realiza dos lecturas para el mismo ID. Catálogo usa consultas separadas de conteo y página; no hay perfil de rendimiento ni evidencia de beneficio de un cambio más amplio.
## Implementación
```text
MVC -> reglas de dominio puras
    -> ExcelCatalog / LoginThrottle (servicios locales)
    -> DAO -> SQL Server
MVC -> FlashMessage -> Razor/Bootstrap (texto codificado)
```
- LibroRules y CartRules sin MVC/SQL; límites existentes conservados. ExcelCatalog traduce stream a libros y libros a XLSX, separado de persistencia atómica.
- VentaDAO conserva sobrecarga compatible y expone operación sin total del cliente; validación SQL y transacción no cambian. Se elimina lectura repetida antes de mostrar eliminación.
- LoginThrottle tiene reloj inyectable; el controlador mantiene una sola instancia local. Pruebas sin esperar 15 minutos. No es un mecanismo distribuido.
- FlashMessage elimina generación de scripts y Html.Raw del layout; alertas Bootstrap en flujo normal, ya no modal emergente. Otros CDN de CSS/iconos/fuentes permanecen. 
- Mantener .NET Framework 4.8, MVC, SQL y ruta de ejecución reproducible, sin nuevas dependencias.
## Criterios de salida
Regresión completa en Windows 2022/2025, SQL aislado, auditoría de paquetes, harness T18 y evidencia asociada al SHA. Revisión de límites, diagramas y no modificar master/F3. Resultado: cierre incremental aprobado en laboratorio, run 51651973197 (4/4 jobs), evidencia en EVIDENCIAS_FASE4.md.
## Pendientes de diseño/producción
Compartir limitador y sesiones si se elige escalado horizontal (almacenamiento y TTL atómicos, sin confiar en cabeceras de proxy no verificadas); no contratar infraestructura. Mantener revocación en SQL. Pruebas de carga y consistencia de paginación, optimización basada en medición, eliminar/pinear CSS y fuentes externos según licencia, pruebas físicas y accesibilidad, configuración de HTTPS, monitoreo y restauración real autorizada. No se reemplazan DAOs ni SQL sin necesidad demostrada.
