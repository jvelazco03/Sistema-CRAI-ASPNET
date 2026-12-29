# Estado
Fecha: 2026-12-24 (Lima).
F1 y F2 completadas en alcance registrado; F3 cerrada técnicamente en laboratorio (bb906557894d036f73c51e435ebed931faa50525, run 51643845198, 4/4 jobs). F4 cierre técnico incremental (60c767f3ff13015db7a939ef27a8bf8421ed46d6, run 51651973197, 4/4 jobs, 44 T PASS por Windows).
F5 CERRADA TÉCNICAMENTE EN LABORATORIO: rama professionalization/phase-5-quality; base 6ced7c288f52db6d26b3e1eac1627dfb99a2e2c3; código probado 5ea8e9eb700f949b736dd0fa324b7ec35437d04e; run 51659010519 success 4/4 jobs. Segundo intento Windows 2022 job 159687157646: LocalDB listo al primer intento, 50 T PASS distintos por Windows, 120 GET exitosos por Windows, p95 46/67 ms, máximo 55/77 ms. SQL backup/restore y gate OSV aprobados. Incidencia inicial superada por reejecución, causa raíz no determinada. Ver EVIDENCIAS_FASE5.md y ADR 0006.
Master original: 300b64ecf422a545f5172c21af33802fe1b3ef52. No merge, despliegue, pago ni cambio de configuración. Sin cambios de código desde SHA probado, solo documentación.
Pendientes preproducción: estrés sostenido, sesiones/limitador distribuidos si multiworker, CSS/iconos/fuentes CDN, evaluación manual/accesibilidad, HTTPS, colector/alertas/retención, RPO/RTO y restauración real autorizada. No lista para producción. Marcador duplicado documentado, no bloqueante.
Siguiente F6: portafolio profesional verificable en rama independiente autorizada; no merge ni despliegue sin autorización.

F6 CERRADA EN ALCANCE DE PORTAFOLIO: professionalization/phase-6-portfolio desde 29bc3676e64c2843f43498b4ee644bf8d106729f, código/arnés probado d661359fa56b9f6763a9f1b9c18078d5601aafbc; run 51668293298 1/1 job success Windows 2025, 52 T PASS distintos, 4 capturas reales revisadas y SHA-256 comprobados. README, diagramas, caso, borrador LinkedIn, entrevista y galería. Sin cambio funcional, deploy, compra ni merge. Titularidad/licencia y publicación LinkedIn requieren decisión del propietario. No lista para producción. Ver EVIDENCIAS_FASE6.md.

F7 MATERIALES PREPARADOS; VALIDACIÓN FINAL PENDIENTE: professionalization/phase-7-positioning desde bd43fb3274d232dd4a2cd7bdca3b0a9b7a65e18c. Plantilla estática y documentación; kit personal, CV y presentación visual separados de Git. Validación estática, PDF/video y ZIP comprobados. Inspección responsive en navegador pendiente por binario local ausente; titular debe confirmar contacto, fechas, aportes y derechos antes de publicación. Sin cambio funcional, despliegue, pago, ni modificación de LinkedIn. Ver EVIDENCIAS_FASE7.md.

VALIDACIÓN LOCAL (2026-12-27 Lima, rama professionalization/local-validation): código F7 probado en Windows local 920ffe0264b09356d1c624e80e2681719a8bf34e. Compilación 0 errores/advertencias, 3.62 s (salida comunicada); RESULT=REGRESSION_PASS, 2.000 libros/120 solicitudes/6 clientes, p95 54 ms y máximo 82 ms (captura). Demo STARTUP PASS con LocalDB 2019, 6 tablas/11 procedimientos; catálogo Admin interactivo visible. Evidencia completa del log, restantes pruebas manuales y confirmación de limpieza pendientes. No equivale a validación del portafolio F7 ni a producción. Ver EVIDENCIAS_VALIDACION_LOCAL.md; sin cambios funcionales, pagos ni merge.

F8 CERRADA TÉCNICAMENTE EN LABORATORIO: rama professionalization/phase-8-ux desde 72a45faaa0b6df151738d9be2068dbf294298b3f; código/arnés probado 3c6fcb0dbfb5eada72848c9d5652a5ae6a4d8546, run 52179556351 job 161353488511 success 1/1, 54 marcadores T PASS, 120 GET/6 clientes/2000 títulos, p95 51 ms, máximo 74 ms. Login y catálogo Admin/lector, navegación, bandeja, indicadores por consulta/página, CSS local; 4 capturas reales verificadas. Sin cambios DAO/SQL/reglas de reserva, sin historial de circulación nuevo y sin despliegue ni merge. Próximo paso: revisión interactiva F8 en Windows del propietario y definición de reportes globales según permisos. Ver EVIDENCIAS_FASE8.md y docs/phase8/README.md.

REVISIÓN F8 COMPLEMENTARIA COMPLETADA EN LABORATORIO: professionalization/phase-8-abuse-review desde d483004dfeaf8d82aa651279478f8aad55cf175f; arnés 6951097ab711fb72d0c61bcb1173623449e7ad99, run 52318148009 job 161805691071 success 1/1, RESULT=REGRESSION_PASS, 62 T PASS (9 T22), p95 42 ms y máximo 51 ms. Diff F8 revisado y escenarios de autorización, sesión, reintentos e integridad aprobados en alcance sintético. Sin cambios funcionales, merge ni pago. No certificación de producción. Ver EVIDENCIAS_REVISION_FASE8.md; próximos pasos revisión local y requisitos operativos adicionales.

F9A EN VALIDACIÓN: implementación incremental de idempotencia; CI pendiente. Rotación de sesión y topología multiworker web quedan como F9B/F9C. Ver PLAN_FASE9.md.

F9A: migración y restauración, dependencias aprobadas en run 52329693682; regresión Windows pendiente de conclusión. Ver EVIDENCIAS_FASE9.md.

F9A: segunda ejecución Windows 64 pruebas PASS, pero T23_PROCESS_REPLAY bloqueado; tercera ejecución 52330401553 en curso (dos jobs aprobados, Windows pendiente). F9A no cerrada.

F9A concluida en laboratorio: run 52330401553, 69 pruebas T PASS, 3/3 jobs. F9B/C: transición de ID, limitador compartido y arnés dos IIS en validación.

F9 CERRADA TÉCNICAMENTE EN LABORATORIO: código probado 18385621ddeb2640a7c544873a6c956b2c5d2a54, run 52349064104 3/3 SUCCESS, 76 T PASS distintos; dos IIS Express, grant único, SID rotado, límite de cuenta SQL compartido, T23 idempotencia, migración y restauración, gate OSV. Ver EVIDENCIAS_FASE9_CIERRE.md. No producción: validación local F9, HTTPS, failover real y estrés sostenido pendientes; no merge/despliegue/pago.

F10 INICIADA: rama independiente desde cierre F9; pruebas T25 y validación de configuración en CI; producción y validación local pendientes. Ver PLAN_FASE10.md.

F10A: run 52402958696, 3/4 jobs SUCCESS (configuración estructural, dependencias, backup/migración); Windows pendiente. No cerrar F10.

F10A CERRADA EN LABORATORIO: run 52402958696 4/4 SUCCESS, 83 marcadores Windows, 1147 solicitudes/60 s, P95 263 ms, máximo 632 ms; caída y reinicio de un proceso, replay logout y límite por origen PASS. F10B iniciada con inventario no invasivo; no infraestructura aprobada, HTTPS real ni validación local. F10 continúa abierta.

F10B: T26_HOST_INVENTORY_FORMAT PASS, run 52626289715. Esperar CRAI_HOST del equipo del propietario y decisión de topología antes de configuración real.
