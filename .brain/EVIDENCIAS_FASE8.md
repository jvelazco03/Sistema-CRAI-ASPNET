# Evidencias F8 — implementación inicial
Base: 72a45faaa0b6df151738d9be2068dbf294298b3f. Rama professionalization/phase-8-ux.
- Verificación estática local de contratos: POST y antiforgery en login, reserva y salida; clases/selector de paginación preservados; ausencia de enlaces HTTPS externos en login/layout/catálogo.
- node --check OK para Verify-Browser.cjs y Verify-Quality.cjs.
- Regresión ampliada: consistencia de métricas, filtro vacío, ocultación de acciones lector, acceso admin a 320px; prueba de carga conserva 2000 resultados/5 por página. No aprobada aún hasta obtener ejecución.
- Workflow dedicado a runner Windows 2025 estándar, condicionado a repositorio público, sin artefactos de almacenamiento de pago y sin despliegue. Capturas sintéticas mediante arnés F6.
- Pendiente: resultado de CI, revisión de capturas reales, validación manual en PC y limpieza de demo anterior. No modificar master.
