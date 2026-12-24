# Caso de estudio | CRAI
**Contexto:** proyecto académico de gestión bibliotecaria; profesionalización de un sistema existente (.NET Framework 4.8). No se afirma una implantación institucional real ni trabajo comercial remunerado.
## Problema
El sistema requería una línea base reproducible, separación de responsabilidades, consistencia en operaciones concurrentes, protección de acceso y evidencias de calidad. También tenía documentación desactualizada.
## Enfoque
1. Diagnosticar arquitectura, dependencias y riesgos, sin intervenir master.
2. Construir un laboratorio Windows reproducible con LocalDB, IIS Express y fixtures.
3. Endurecer autenticación, autorización, CSRF, carga XLSX y transacciones.
4. Extraer reglas puras, servicios de Excel y limitador, reducir acoplamiento de presentación.
5. Verificar regresiones, carga, accesibilidad básica y recuperación.
6. Documentar el resultado para revisión técnica y profesional.
## Decisiones y resultados
| Decisión | Evidencia |
|---|---|
| Precio y stock autoritativos en SQL | Venta sintética y rollback, concurrencia DAO/web |
| Importación XLSX atómica | Rechazo de lote inválido, duplicados y formatos no permitidos |
| Separación incremental | Reglas comprobables sin SQL, servicios locales, alertas textuales |
| Limitar enlaces de paginación | 400 páginas sintéticas, máximo 9 enlaces activos |
| Calidad multientorno | 4/4 jobs; 50 marcadores distintos por Windows |
| Prueba de carga | 2.000 libros y 6 sesiones; 120/120 GET por Windows, p95 46 ms/67 ms |
| Recuperación | Migración y restauración aisladas, sin tocar datos reales |
Fuente: [run F5](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51659010519), [informe de cierre](../../.brain/EVIDENCIAS_FASE5.md). No se interpreta la muestra como capacidad de producción. Un intento falló por disponibilidad LocalDB y se validó al reintentar; causa raíz no determinada.
## Competencias demostrables
C#, MVC, SQL Server, ADO.NET, modelado relacional, transacciones, autenticación/autorización, pruebas de regresión, CI, refactorización, documentación y Git. La modernización fue asistida por IA; el titular debe revisar y comprender el código y explicar sus aportes concretos sin atribuirse trabajo no realizado.
## Alcance posterior
No se ha desplegado ni certificado en producción. Pendientes: HTTPS, monitoreo y retención, pruebas de estrés sostenido, revisión manual de accesibilidad, escala multiworker, RPO/RTO y revisión de licencias/titularidad.
