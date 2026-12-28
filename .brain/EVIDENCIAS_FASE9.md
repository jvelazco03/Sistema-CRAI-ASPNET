# Evidencias F9A — 2026-12-28
Base F8: 9b9dd0bc6656dd835b8971b2b7ccd9f2a319ebbf. Implementación y revisión: a05c3593d9891b945cb0649235c6d252d46fd420. Rama: professionalization/phase-9-operational-hardening.
- Ejecución inicial 52329435347: dependencias aprobadas; contenedor se detuvo en la migración operacional. Se agregaron opciones SQL obligatorias para el índice filtrado y se reejecutó con historial completo.
- [Ejecución corregida 52329693682](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52329693682).
  - Job 161845249004: SUCCESS, 30 paquetes NuGet, 34 consultas OSV, 0 coincidencias, 45 commits con 0 indicadores heurísticos; T19_DEPENDENCY_GATE=PASS. No certificación de ausencia de vulnerabilidades o secretos.
  - Job 161845249252: SUCCESS, SQL Server 16.0.4335.5, T02_CONTAINER_LEGACY, T02_CONTAINER_REJECT_INVALID, T02_CONTAINER_MIGRATION, T10_CONTAINER_EXPORT_SQL, T23_CONTAINER_OPERATIONAL, T18_BACKUP_RESTORE=PASS; CONTAINER_RESULT=PASS.
  - Job 161845249269: regresión Windows terminó FAILURE: 64 marcadores T PASS (64 distintos), 9 T22; compilación, esquema T23 y migración T23 PASS. P95 43 ms, máximo 61 ms. T23_PROCESS_REPLAY=FAIL_OR_BLOCKED (RuntimeException); RESULT=NOT_PASS. No certifica concurrencia F9.
- Diff F8→F9A: 20 archivos de código, pruebas y documentación; sin modificaciones de configuración de producción, sin datos reales. master comprobado en 300b64ecf422a545f5172c21af33802fe1b3ef52. No merge, deploy ni compras.
- Rotación SessionID y autenticación/sesión/throttle distribuidos: pendientes F9B/F9C. No se equipara concurrencia SQL con despliegue multiworker.

- [Tercera ejecución 52330401553](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52330401553), SHA 24a5a7b67a18d181a410e4412de2bcc831c7f2fa. Ajuste del arnés de procesos, no del código funcional. Dependencias y backup/migración SUCCESS; regresión Windows en curso al registrar esta nota. No cerrar F9A hasta verificar T23 y RESULT.

- Cierre F9A: run 52330401553 SUCCESS 3/3, Windows job 161847697510, 69 marcadores T PASS distintos, T23_PROCESS_RACE / PROCESS_REPLAY / PAYLOAD_CONFLICT / OWNER_SCOPE / STALE_REVISION PASS, RESULT=REGRESSION_PASS. F9B/C en ejecución.

Cierre F9B/C: ver [EVIDENCIAS_FASE9_CIERRE.md](EVIDENCIAS_FASE9_CIERRE.md), run 52349064104 3/3 SUCCESS, 76 T PASS.
