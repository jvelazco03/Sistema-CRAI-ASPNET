# F5 — calidad, CI y pruebas avanzadas
Fecha 2026-12-24 (Lima); base 6ced7c288f52db6d26b3e1eac1627dfb99a2e2c3.
Alcance: no producción ni despliegue ni operaciones de pago. GitHub público; runners estándar únicamente, cada job protegido por condición de repo público. No artefactos ni servicios facturables. Fuente de costos: https://docs.github.com/en/actions/concepts/billing-and-usage.
## Criterios
- Cuatro jobs verdes con regresión F3/F4; build en Windows 2022/2025, recuperación y migración SQL en Linux.
- Carga controlada: 2.000 libros ficticios, 6 sesiones autenticadas separadas, 120 GET repartidos en 400 páginas, verificar 5 tarjetas, correlaciones únicas, 0 errores, p95 <= 3000 ms, máximo <= 10000 ms; métricas solo agregadas. Umbrales elegidos para CI, no SLA. Calentamiento durante login, sin carga de ventas adicional (se conserva concurrencia previa).
- Paginación acotada y enlaces suficientes; antes se renderizaban los 400 enlaces, ahora máximo 9 activos (ventana de cinco, extremos y anterior/siguiente). No comparar latencia con F4 sin medir la misma carga en F4.
- Accesibilidad parcial: idioma, encabezado, landmark, nombre accesible, navegación con teclado y enlace de salto en Edge emulado móvil. No certificación WCAG ni evaluación manual/lector de pantalla.
- Telemetría mínima: ID aleatorio del servidor en respuesta, mismo ID en error MVC, Trace de estado/latencia sin URL, identidad, cuerpo o secretos. No instalar colector, alerta ni almacenamiento; configurar retención/acceso en preproducción. Trace no garantiza persistencia.
- Rate limit concurrente y capacidad por proceso con reloj simulado; no multiworker.
- Estrategia CI: concurrencia cancela runs obsoletos, permisos read, gate OSV falla si fallo o hallazgo. Heurística de secretos solo indicativa. No cobertura porcentual ni análisis estático exhaustivo.
## Recuperación operacional
Antes de producción: acordar RPO/RTO, responsable y destino cifrado; verificar respaldo con checksum y restaurar en DB aislada; medir recuperación y validar cuentas/stock/ventas; no copiar credenciales/datos reales a Git. Si fallan checks, no desplegar ni fusionar. Referencia: RUNBOOK_FASE3_RECUPERACION.md.
## Pendientes
HTTPS y configuración real, monitoreo con alertas, retención, dispositivos físicos y lectores de pantalla, CSS/font CDN y licencias, pruebas de estrés sostenido y múltiples workers, medición de RPO/RTO sobre datos autorizados. No cambios de configuración de repositorio ni cobertura certificada.

## Resultado de cierre
Run 51659010519 success 4/4 tras reejecución del entorno Windows 2022. Criterios de laboratorio aprobados en el mismo SHA de código; ver EVIDENCIAS_FASE5.md. Pendientes operacionales se conservan, no equivalen a gate de laboratorio.
