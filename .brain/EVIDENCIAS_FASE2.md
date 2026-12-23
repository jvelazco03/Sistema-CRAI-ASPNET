# Evidencias F2 — 2026-12-23
Repositorio público. Se utilizó runner estándar windows-2022, sin runner premium, artefactos ni despliegues. El script trabaja sobre aplicación local y datos sintéticos.
## Primera ejecución
- Commit: 23de280e082c2f8e888ffdf2f00a391c08b9e4b4.
- Run: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51401256097
- Job 158820905869, conclusión success, log CRAI_EVIDENCE RESULT=SMOKE_PASS.
- Restore, build Release, schema, fixtures, arranque, login válido/inválido y lectura de catálogo: PASS.
## Segunda ejecución
- Commit: 954e1b7f1e8daf28a714aa9962a82456d7c124ed.
- Run: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/51401730028
- Job 158822538532, conclusión success, todos sus pasos completados.
- Marcadores observados (UTC):
```text
2026-12-23T18:03:26.7340825Z CRAI_EVIDENCE OS=10.0.20348.0
2026-12-23T18:03:26.7714109Z CRAI_EVIDENCE SHA=954e1b7f1e8daf28a714aa9962a82456d7c124ed
2026-12-23T18:03:26.7726824Z CRAI_EVIDENCE IMAGE=20261213.394.1
2026-12-23T18:03:27.4050223Z CRAI_EVIDENCE MSBUILD=17.14.60.43110
2026-12-23T18:03:27.4123629Z CRAI_EVIDENCE NUGET=8.0.1.101
2026-12-23T18:03:44.2647908Z CRAI_EVIDENCE T01_RESTORE=PASS
2026-12-23T18:03:58.1309558Z CRAI_EVIDENCE T01_BUILD=PASS
2026-12-23T18:04:07.8359360Z CRAI_EVIDENCE TABLES=6
2026-12-23T18:04:07.8370070Z CRAI_EVIDENCE PROCEDURES=11
2026-12-23T18:04:07.8387733Z CRAI_EVIDENCE SQL_VERSION=15.0.4382.1
2026-12-23T18:04:07.8398071Z CRAI_EVIDENCE T02_SCHEMA=PASS
2026-12-23T18:04:07.8599642Z CRAI_EVIDENCE FIXTURES=PASS
2026-12-23T18:04:22.8494361Z CRAI_EVIDENCE STARTUP=PASS
2026-12-23T18:04:23.4180757Z CRAI_EVIDENCE T03_INVALID_LOGIN=PASS
2026-12-23T18:04:24.7287554Z CRAI_EVIDENCE T03_VALID_LOGIN=PASS
2026-12-23T18:04:24.7769805Z CRAI_EVIDENCE T08_CATALOG_READ=PASS
2026-12-23T18:04:25.1265173Z CRAI_EVIDENCE T11_SYNTHETIC_SALE=PASS
2026-12-23T18:04:25.1275657Z CRAI_EVIDENCE RESULT=SMOKE_PASS
```
## Alcance de resultados
T01 restore y build: aprobados. T02: DDL verificado y esquema coherente; no se ejecutaron los datos originales ni el reset. T03: login positivo/negativo aprobado en smoke; revisión detallada de seguridad pendiente. T08: lectura de catálogo aprobada, CRUD completo pendiente. T11: venta interna ficticia con registros y consistencia de stock aprobada, sin transacción financiera. No hay pruebas de seguridad, concurrencia o UI exhaustivas ni despliegues.
Fuente de verdad: ejecuciones y commit exacto, no sólo estado del workflow. Para repetir, ver RUNBOOK_FASE2.md y scripts/phase2/README.md.
