# F9 — Endurecimiento operativo incremental (2026-12-28)
Base: revisión F8, rama independiente. No merge ni despliegue.
1. F9A: identificador persistente por usuario/revisión; huella de cantidades y códigos; bloqueo SQL transaccional y unicidad. Compatibilidad de registros anteriores. Aplicar scripts/phase9/Upgrade-Operational.sql tras F3 en laboratorio; antes de cualquier despliegue, copia comprobada, ventana de mantenimiento y ensayo de restauración. No aplicar a producción.
2. Reejecutar regresión F1–F8, T23 migración repetible, dos procesos concurrentes, replay tras reinicio de proceso, conflicto de contenido, propietario y revisión obsoleta, dependencias y backup/restauración con clave de operación.
3. F9B pendiente: rotación real de SessionID al autenticar; diseño de transición de sesión de un solo uso, test de cookie anterior no autorizada y CSRF nuevo. No confundir Session.Clear/Abandon con rotación verificada.
4. F9C pendiente: dos instancias IIS independientes, almacén de sesión y limitación de intentos compartidos, claves protegidas, failover y pruebas de cookie/roles cruzados. Dos procesos DAO no acreditan un clúster web. 
Cierre condicionado a evidencias CI y validación local. Sin datos reales.

## Resultado
Cerrada técnicamente en laboratorio: run 52349064104, 3/3 jobs aprobados, 76 T PASS. F9A/B/C validadas en alcance de las cinco tareas solicitadas. Validación F9 local, failover de host, TLS real y requisitos preproducción no ejecutados. Ver EVIDENCIAS_FASE9_CIERRE.md.
