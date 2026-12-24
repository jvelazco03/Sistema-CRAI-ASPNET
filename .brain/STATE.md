# Estado
Fecha: 2026-12-24 (Lima).
F1 y F2 completadas en alcance registrado; F3 cerrada técnicamente en laboratorio (bb906557894d036f73c51e435ebed931faa50525, run 51643845198, 4/4 jobs).
F4 CERRADA TÉCNICAMENTE EN ALCANCE INCREMENTAL DE LABORATORIO: rama professionalization/phase-4-architecture, base c038f910f9704725dc1e0fa13742e29116c7c036, código probado 60c767f3ff13015db7a939ef27a8bf8421ed46d6, run 51651973197 success 4/4 jobs, 44 T PASS por Windows.
Master original: 300b64ecf422a545f5172c21af33802fe1b3ef52. No merge, despliegue, pago ni cambio de configuración.
Ver ARQUITECTURA_FASE4.md, EVIDENCIAS_FASE4.md y ADR 0005. Dominio, Excel, limitador, alertas tipadas y una lectura redundante refactorizados y regresión verificada. Sin nuevas dependencias ni cambio de esquema.
Pendientes: pruebas de carga y optimización medida, sesiones/limitador compartidos según topología (prueba de origen y expiración ahora cubierta por reloj simulado), CSS/iconos/fuentes CDN, accesibilidad y revisión manual, HTTPS, monitoreo, recuperación/retención real autorizada y condiciones de adopción de F3. No lista para producción.
Siguiente: F5 CI y pruebas ampliadas en rama independiente, con autorización; sin merge a master.

F5 EN EJECUCIÓN: professionalization/phase-5-quality, base 6ced7c288f52db6d26b3e1eac1627dfb99a2e2c3. Calidad y rendimiento sintéticos, ver PLAN_FASE5.md. CI run 51659010519: 3/4 jobs success al corte; Windows 2022 intento 1 bloqueado en LocalDB tras 52 intentos; build/harness aprobados; reejecución aceptada (job 159687157646, en cola al corte). Windows 2025: 120 GET, p95 67 ms, máximo 77 ms, 50 marcadores T PASS distintos. Ver EVIDENCIAS_FASE5.md. F5 abierta hasta revisar último job. No despliegue ni configuración facturable.
