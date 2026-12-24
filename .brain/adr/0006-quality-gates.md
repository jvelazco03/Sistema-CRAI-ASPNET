# ADR 0006 — gates y pruebas sintéticas
Fecha 2026-12-24. Estado: aceptado y verificado en laboratorio, run 51659010519 success 4/4 en segundo intento.
Decisión: extender CI existente en rama exclusiva con carga HTTP local acotada, pruebas de accesibilidad semántica y concurrencia del limitador, correlación mínima sin datos identificables, y falla explícita ante hallazgo OSV o consulta incompleta. Sin plataformas de pago, almacenamiento real o cambio de esquema.
Alternativas: herramienta comercial, prueba sobre producción, despliegue de colector; rechazadas en este alcance. Criterios/limitaciones: PLAN_FASE5.md.

Decisión de cierre: conservar el SHA probado y registrar la incidencia LocalDB y duplicación de marcador como limitaciones del arnés. No cambiar código funcional por un bloqueo de entorno resuelto al reintentar; investigar causa raíz si recurre.
