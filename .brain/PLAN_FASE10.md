# F10 — Preparación para producción
Base: F9 cerrada; rama independiente; 76 pruebas aprobadas. No merge, despliegue o pago.
## F10A laboratorio
- Revalidar F9; carga 60 s, 6 sesiones, 2.000 libros sintéticos, alternancia IIS, mínimo 360 solicitudes, P95 <= 3 s, máximo <= 10 s, cero respuestas inesperadas, sin mutación.
- Detener un solo proceso IIS, verificar sesión y reserva en el superviviente, reiniciar y repetir la operación sin duplicación. Medir tiempos; no confundir con RTO de host.
- Revocación mediante copia de cookies y límite de origen 40 entre procesos.
- Gate de estructura de configuración privada; rechaza configuración de desarrollo, no certifica HTTPS ni descifrado real.
## F10B preproducción (pendiente del propietario)
Validación local Windows sobre copia sintética; inventario de host, dominio y certificados, versión soportada, capacidad, SQL, cuentas de servicio y topología. Selección y autorización de infraestructura. Probar TLS real, cifrado y validación de certificado SQL, claves protegidas, recuperación de host/StateServer, backup restaurado, estrés prolongado y observabilidad. Sin secretos en Git.
## F10C candidato
Artefacto reproducible con SHA, migraciones ensayadas, responsable y ventana de cambio, plan de reversión y checklist GO/NO-GO. Objetivos RPO/RTO se acuerdan antes de producción. No publicación sin autorización expresa.

## Avance 2026-12-29
F10A cerrada en alcance sintético. F10B: ejecutar Get-LabReadiness.ps1 sin modificar Windows, confirmar objetivo laboratorio/servidor, decidir infraestructura y luego validar configuración/TLS en staging. F10C candidato sigue pendiente. Ver EVIDENCIAS_FASE10.md.
