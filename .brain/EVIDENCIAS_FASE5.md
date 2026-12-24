# F5 — evidencias iniciales
Fecha 2026-12-24 (Lima). Código 5ea8e9eb700f949b736dd0fa324b7ec35437d04e. Base F4 6ced7c288f52db6d26b3e1eac1627dfb99a2e2c3.
Run: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51659010519.
## Estado al corte
- Windows 2025 (job 159683365303) success, RESULT=REGRESSION_PASS, 50 marcadores T PASS distintos (51 líneas; T19_CATALOG_LOAD duplicado por reutilización de variable stage; T17_BROWSER_DESKTOP y MOBILE sí reportados).
- SQL migration (159683365270) success, 5 marcadores T PASS e indicador CONTAINER_RESULT=PASS (incluye backup/restore).
- Dependencias (159683364835) success; 30 NuGet, 34 consultas OSV, 0 coincidencias; gate PASS; 28 commits, 0 indicadores de heurística (no garantía).
- Windows 2022, primer intento (159683365223): failure. Restore, build y harness PASS (incluido T19_THROTTLE_CAPACITY_CONCURRENCY); 52 intentos de disponibilidad de LocalDB, T02_LOCALDB_READY=FAIL_OR_BLOCKED, RESULT=NOT_PASS. No se ejecutaron pruebas HTTP/SQL de ese job; causa exacta no verificada. Reejecución de jobs fallidos solicitada y aceptada, nuevo job Windows 2022 159687157646 queued al corte. No cerrar fase ni asumir resultado.
## Carga medida Windows 2025
2.000 libros sintéticos, 6 sesiones, 120 GET; p95 67 ms, máximo 77 ms, tiempo total 1112 ms. Sin errores y sin modificación de inventario. Paginación de 400 páginas, 5 tarjetas/página, máximo 9 enlaces activos. Correlación de error, acceso por teclado e idioma/landmark verificados. Limitador: 64 intentos concurrentes, cap de claves y expiración con reloj simulado. No SLA ni benchmark de producción; no hay comparación de latencia F4 con misma carga.
## Marcadores T19 Windows 2025
- T19_THROTTLE_CAPACITY_CONCURRENCY=PASS
- T19_FIXTURE_BOOKS=2000
- T19_LOAD_REQUESTS=120
- T19_LOAD_CLIENTS=6
- T19_LOAD_P95_MS=67
- T19_LOAD_MAX_MS=77
- T19_LOAD_WALL_MS=1112
- T19_LOAD_HTTP=PASS
- T19_CORRELATION=PASS
- T19_PAGINATION=PASS
- T19_KEYBOARD_ACCESSIBILITY=PASS
- T19_LOAD_INTEGRITY=PASS
- T19_CATALOG_LOAD=PASS
## Límites
Falta revalidación Windows 2022 y cierre, configuración de colector/alertas/retención, carga sostenida, distribución multiworker, accesibilidad manual/WCAG, CDN de CSS, HTTPS y RPO/RTO reales. No despliegue, pago ni cambios de configuración remota. Siguiente: revisar segundo intento de Windows 2022 y registrar evidencia final.
