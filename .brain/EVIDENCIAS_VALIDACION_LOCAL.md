# Validación local CRAI — 2026-12-27 (Lima)

## Alcance y procedencia
- SHA ejecutado: `920ffe0264b09356d1c624e80e2681719a8bf34e`, rama de origen `professionalization/phase-7-positioning`.
- Evidencia aportada por el propietario desde su equipo Windows: salida de compilación y capturas del terminal, regresión, arranque y catálogo autenticado. No es ejecución directa del agente ni nuevo run CI. No se publica la captura original, credenciales, rutas personales ni log completo.
- Entorno: PowerShell 5.1, Windows build 10.0.26300.0, MSBuild 17.14.40.60911, NuGet 8.0.1.101, SQL Server LocalDB 2019 (15.0.4382.1), .NET Framework 4.8, IIS Express, Node.js y npm.
- Copia de laboratorio, instancia independiente, datos sintéticos. Sin despliegue público ni cambios funcionales en el repositorio.

## Resultados observados
| Comprobación | Evidencia |
|---|---|
| Compilación Release local | Correcta, 0 errores, 0 advertencias, 3.62 s (salida comunicada por propietario). |
| Regresión | Marcador final RESULT=REGRESSION_PASS en captura. |
| Excel | T09_EXCEL_ATOMIC y T09_EXCEL_STRICT PASS visibles. |
| Navegador | T17_BROWSER_DESKTOP, T17_BROWSER_MOBILE, T17_BROWSER PASS visibles. |
| Seguridad/cuentas | Revocación de sesión por restablecimiento/cambio de rol, recuperación, limitación de login y logout PASS visibles. |
| SQL | T15_DB_FAILURE, rechazo de migración inválida, migración legacy y reset PASS visibles. |
| Rendimiento/UX | Carga HTTP, correlación, paginación, acceso por teclado e integridad de carga PASS visibles. |
| Demo interactiva | T01_RESTORE, T01_BUILD, harness de reglas, T02_LOCALDB_READY (1 intento), T02_SCHEMA, FIXTURES y STARTUP PASS visibles; 6 tablas y 11 procedimientos. |
| Validación visual | Catálogo autenticado con rol Admin visible; 2 registros sintéticos, búsqueda, Nuevo Libro, importación/exportación, acciones de detalle/edición/borrado, bandeja y cierre de sesión visibles. La presencia de controles no demuestra ejecución manual de cada acción. |

## Carga HTTP sintética
| Métrica | Local |
|---|---:|
| Libros | 2000 |
| Solicitudes | 120 |
| Clientes | 6 |
| p95 (ms) | 54 |
| Máximo (ms) | 82 |
| Tiempo total (ms) | 849 |

Comparación histórica F5: p95 46 ms (Windows 2022) y 67 ms (Windows 2025), no benchmark controlado entre máquinas ni SLA. La evidencia local es compatible con el umbral de laboratorio p95 <=3000 ms y máximo <=10000 ms.

## Límites y siguientes pasos
- La captura no muestra todos los marcadores de regresión: no se afirma un conteo exacto de pruebas ni una verificación íntegra del log. Conservar el reporte de marcadores en local y facilitarlo sanitizado si se requiere auditoría.
- Login y catálogo interactivo constatados; CRUD manual, Excel manual, circulación/venta e inventario manual, cierre de sesión manual pendientes. La regresión automatizada es evidencia distinta.
- Demo temporal basada en el inicio del arnés existente; contraseña generada para sesión de laboratorio. Cerrar sesión y presionar Enter en terminal para terminar la demo. No hay evidencia aún de cierre/limpieza efectiva; verificar antes de otra ejecución. No usar bases reales.
- No reejecutados aquí los jobs independientes de dependencias y backup/restore de F5; se conserva su evidencia histórica, no se afirma nueva aprobación.
- No aptitud de producción certificada. No pagos, despliegues ni merge iniciados por el agente. Master de referencia: `300b64ecf422a545f5172c21af33802fe1b3ef52`.
