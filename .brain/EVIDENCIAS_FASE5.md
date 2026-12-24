# F5 — evidencias de cierre técnico
Fecha 2026-12-24 (Lima). Código probado 5ea8e9eb700f949b736dd0fa324b7ec35437d04e. Base F4 6ced7c288f52db6d26b3e1eac1627dfb99a2e2c3.
Run: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51659010519, estado completed, conclusión success. Último intento: cuatro jobs success verificados por logs.
## Incidencia y resolución
Primer intento Windows 2022, job 159683365223: restore, build y harness PASS, pero T02_LOCALDB_READY=FAIL_OR_BLOCKED después de 52 intentos; RESULT=NOT_PASS. Causa raíz de disponibilidad no determinada. Segundo intento del mismo SHA, job 159687157646: LOCALDB_ATTEMPTS=1, T02_LOCALDB_READY=PASS, esquema íntegro, RESULT=REGRESSION_PASS. Bloqueo superado con reejecución gratuita, no se afirma corrección permanente de LocalDB ni cambio de código. Si recurre, investigar el arranque del entorno desechable sin omitir pruebas.
## Resultados
- Windows 2022, job 159687157646: success, 50 marcadores T PASS distintos, 51 líneas PASS.
- Windows 2025, job 159687160607: success, 50 marcadores T PASS distintos, 51 líneas PASS.
- SQL migration, job 159687205874: success, 5 marcadores T PASS (legacy, rechazo inválido, migración, exportación SQL, backup/restore), CONTAINER_RESULT=PASS.
- Dependencias, job 159687214457: success, T19_DEPENDENCY_GATE=PASS; 30 NuGet, 34 consultas OSV, 0 coincidencias conocidas; 28 commits inspeccionados por heurística, 0 indicadores. No garantía de ausencia de vulnerabilidades/secretos.
## Carga HTTP sintética comparable
| Indicador | Windows 2022 | Windows 2025 |
|---|---:|---:|
| Libros de prueba | 2000 | 2000 |
| Sesiones independientes | 6 | 6 |
| GET exitosos | 120 | 120 |
| p95 ms | 46 | 67 |
| máximo ms | 55 | 77 |
| tiempo total ms | 832 | 1112 |
| Mutación inventario | no | no |
Umbrales predefinidos p95 <=3000 ms, máximo <=10000 ms, cero errores: aprobados. Paginación acotada (400 páginas, 5 tarjetas, <=9 enlaces activos), correlación de error, acceso por teclado, idioma y landmark comprobados. Limitador: 64 intentos concurrentes, capacidad y expiración con reloj simulado. No SLA ni comparación de latencia con F4 sin misma carga.
## Marcadores Windows (mismo conjunto en ambos)
- T01_BUILD=PASS
- T01_RESTORE=PASS
- T02_LOCALDB_READY=PASS
- T02_MIGRATION_LEGACY=PASS
- T02_MIGRATION_REJECT_INVALID=PASS
- T02_SCHEMA=PASS
- T03_ACCOUNT_RECOVERY=PASS
- T03_INVALID_LOGIN=PASS
- T03_LOGIN_THROTTLE=PASS
- T03_MIGRATION_RESET=PASS
- T03_VALID_LOGIN=PASS
- T04_ANONYMOUS=PASS
- T04_ANONYMOUS_MATRIX=PASS
- T05_ROLE=PASS
- T05_ROLE_MATRIX=PASS
- T06_CSRF=PASS
- T06_CSRF_MATRIX=PASS
- T07_LOGOUT=PASS
- T07_RESET_REVOKES_SESSION=PASS
- T07_ROLE_CHANGE_REVOKES_SESSION=PASS
- T08_BOOK_CRUD=PASS
- T08_CATALOG_READ=PASS
- T08_EDITORIAL_CREATE_UPDATE_READ=PASS
- T09_EXCEL_ATOMIC=PASS
- T09_EXCEL_INVALID=PASS
- T09_EXCEL_LIMITS=PASS
- T09_EXCEL_STRICT=PASS
- T09_EXCEL_VALID=PASS
- T10_EXCEL_CONTENT=PASS
- T10_EXPORT=PASS
- T11_SYNTHETIC_SALE=PASS
- T12_VALIDATION=PASS
- T13_CONCURRENCY_DAO=PASS
- T13_CONCURRENCY_WEB=PASS
- T14_ROLLBACK=PASS
- T15_DB_FAILURE=PASS
- T17_BROWSER_DESKTOP=PASS
- T17_BROWSER_MOBILE=PASS
- T18_DOMAIN_RULES=PASS
- T18_FLASH_DATA=PASS
- T18_FLASH_RENDER=PASS
- T18_RULES_HARNESS=PASS
- T18_THROTTLE_CLOCK_ORIGIN=PASS
- T19_CATALOG_LOAD=PASS
- T19_CORRELATION=PASS
- T19_KEYBOARD_ACCESSIBILITY=PASS
- T19_LOAD_HTTP=PASS
- T19_LOAD_INTEGRITY=PASS
- T19_PAGINATION=PASS
- T19_THROTTLE_CAPACITY_CONCURRENCY=PASS
Nota de instrumentación: T19_CATALOG_LOAD aparece dos veces por variable stage compartida entre scripts dot-source; T17_BROWSER_DESKTOP y T17_BROWSER_MOBILE pasan, aunque no se emite el agregado T17_BROWSER. Conteo deduplicado de 50 marcadores, no 51 pruebas distintas. No se modifica el código probado por este detalle no bloqueante; corregir la etiqueta en futura iteración y revalidar si cambia código.
## Decisión y límites
Cierre técnico F5 en alcance de laboratorio conforme PLAN_FASE5.md. No se certifica producción, WCAG, seguridad integral, rendimiento sostenido ni arquitectura multiworker. Colector/alertas y retención reales, HTTPS, CSS/iconos/font CDN, pruebas de estrés prolongado y dispositivos físicos, mediciones RPO/RTO y restauración real requieren alcance/entorno/autorización separados. No merge a master, despliegue, compra ni cambio de configuración. Documentación posterior al SHA probado únicamente, sin cambio de código. Siguiente F6: portafolio verificable con datos sintéticos, README, diagrama y capturas; demo pública solo si se autoriza.
