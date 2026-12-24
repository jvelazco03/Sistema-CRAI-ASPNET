# Evidencias saneadas F3 — 2026-12-23
Rama professionalization/phase-3-security. Base F2 2386b64aacc1d436bed1678d25202a271f1c9a53. Runner Windows estándar en repositorio público; datos sintéticos, sin pago ni despliegue.
## Historial de pruebas
| Run | SHA abreviado | Resultado |
|---|---|---|
| [51405829596](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51405829596) | 73354df | Restore aprobado, error compilación CS0104; corregido |
| [51406106993](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51406106993) | 4807eaa | Regresión básica aprobada |
| [51406628003](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51406628003) | 2003c74 | Exportación aprobada; prueba concurrente HTTP no aprobada |
| [51407128610](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51407128610) | 286be14 | Build aprobado; inicialización aislada no aprobada en este intento |
| [51407615118](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51407615118) | 7a8810e | Concurrencia DAO aprobada; cierre de sesión no aprobado después del arnés en directorio IIS |
| [51408118473](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51408118473) | 5d2646f | Regresión final aprobada, arnés fuera de IIS |
## Ejecución final
Commit 5d2646f4c4007a3549823f6d9ab82890a3c5e8eb; job 158844805376, conclusión success.
```text
2026-12-23T18:34:21.9257057Z CRAI_EVIDENCE OS=10.0.20348.0
2026-12-23T18:34:21.9622480Z CRAI_EVIDENCE SHA=5d2646f4c4007a3549823f6d9ab82890a3c5e8eb
2026-12-23T18:34:21.9638324Z CRAI_EVIDENCE IMAGE=20261213.394.1
2026-12-23T18:34:22.5637114Z CRAI_EVIDENCE MSBUILD=17.14.60.43110
2026-12-23T18:34:22.5754778Z CRAI_EVIDENCE NUGET=8.0.1.101
2026-12-23T18:34:38.6670550Z CRAI_EVIDENCE T01_RESTORE=PASS
2026-12-23T18:34:51.0896842Z CRAI_EVIDENCE T01_BUILD=PASS
2026-12-23T18:35:00.2388626Z CRAI_EVIDENCE TABLES=6
2026-12-23T18:35:00.2400280Z CRAI_EVIDENCE PROCEDURES=11
2026-12-23T18:35:00.2419321Z CRAI_EVIDENCE SQL_VERSION=15.0.4382.1
2026-12-23T18:35:00.2432048Z CRAI_EVIDENCE T02_SCHEMA=PASS
2026-12-23T18:35:04.3433087Z CRAI_EVIDENCE FIXTURES=PASS
2026-12-23T18:35:18.8942375Z CRAI_EVIDENCE STARTUP=PASS
2026-12-23T18:35:21.6380964Z CRAI_EVIDENCE T03_INVALID_LOGIN=PASS
2026-12-23T18:35:24.9004082Z CRAI_EVIDENCE T03_VALID_LOGIN=PASS
2026-12-23T18:35:24.9465917Z CRAI_EVIDENCE T08_CATALOG_READ=PASS
2026-12-23T18:35:25.3495066Z CRAI_EVIDENCE T11_SYNTHETIC_SALE=PASS
2026-12-23T18:35:25.4204268Z CRAI_EVIDENCE T04_ANONYMOUS=PASS
2026-12-23T18:35:27.7331267Z CRAI_EVIDENCE T05_ROLE=PASS
2026-12-23T18:35:27.7901344Z CRAI_EVIDENCE T06_CSRF=PASS
2026-12-23T18:35:27.9078914Z CRAI_EVIDENCE T12_VALIDATION=PASS
2026-12-23T18:35:28.1656373Z CRAI_EVIDENCE T14_ROLLBACK=PASS
2026-12-23T18:35:29.6902278Z CRAI_EVIDENCE T10_EXPORT=PASS
2026-12-23T18:35:32.1810543Z CRAI_EVIDENCE T13_CONCURRENCY_DAO=PASS
2026-12-23T18:35:32.3267915Z CRAI_EVIDENCE T07_LOGOUT=PASS
2026-12-23T18:35:32.3278055Z CRAI_EVIDENCE RESULT=REGRESSION_PASS
```
T13: dos llamadas al DAO sincronizadas con barrera, una sola unidad disponible, exactamente una venta adicional, un detalle de ese libro y stock final cero; no es una prueba E2E de carga HTTP. T14: rollback verificado con dos líneas y stock cambiado en instancia aislada.
T03, T04, T05, T06, T07, T08 y T10 cubren escenarios seleccionados, no una auditoría de seguridad exhaustiva. T09, T15, T16 y T17 pendientes, además de ampliaciones de matriz. El plan de adopción/migración es propuesto y no se ha aplicado a BD existente.
## Siguiente paso
Ver TEST_MATRIX.md y scripts/phase3/README.md. Reproducir con scripts/phase3/Invoke-Regression.ps1. Mantener el informe detallado de riesgo en almacenamiento privado; no publicar detalles sensibles ni credenciales históricas. No fusionar a master sin aprobación.

## Verificaciones complementarias
Consultar [EVIDENCIAS_FASE3_COMPLEMENTARIAS.md](EVIDENCIAS_FASE3_COMPLEMENTARIAS.md) para resultados de CRUD, Excel, dependencias, fallo de exportación y bloqueos posteriores. F3 aún no cerrada.

## Revalidación posterior — 2026-12-24
Se resolvieron bloqueos de LocalDB y se verificaron pruebas técnicas prioritarias en run 51627526080. Ver [EVIDENCIAS_FASE3_REVALIDACION.md](EVIDENCIAS_FASE3_REVALIDACION.md); el relato anterior es histórico y no el estado actual.

## Cierre 2026-12-24
Consultar [EVIDENCIAS_FASE3_CIERRE.md](EVIDENCIAS_FASE3_CIERRE.md) como estado actual.
