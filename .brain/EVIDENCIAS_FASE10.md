# Inicio F10 — 2026-12-28 (Lima)
Base F9: f96941444627fa49c06c3ff34053187f5091949e, SHA de arnés F10A: 437ee7950f606b10c2b735dfceac1f2574dd5575. Rama professionalization/phase-10-production-readiness.
[Ejecución 52402958696](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52402958696)
- Configuración: job 162095780847 SUCCESS; T25_CONFIG_REJECT_DEV y T25_CONFIG_STRUCTURAL PASS. Solo estructura XML, no prueba TLS real, secretos ni descifrado.
- Dependencias: job 162095781130 SUCCESS; 30 paquetes, 34 consultas OSV, 0 coincidencias en alcance, 52 commits y 0 indicadores heurísticos; gate PASS.
- SQL Server 2022: job 162095781182 SUCCESS; 16.0.4335.5, migraciones F3/F9, rechazo de estado inválido, export, T24_AUTH_CONTAINER, T18_BACKUP_RESTORE y CONTAINER_RESULT PASS.
- Windows 2025: job 162095781141 en curso al registrar; T25 carga sostenida, caída/reinicio de IIS, replay de logout, límite de origen aún sin evidencia final. No cerrar F10A hasta comprobar el log.
- Master verificada sin cambios: 300b64ecf422a545f5172c21af33802fe1b3ef52. No despliegue/pago. F10B/C necesitan entorno real y aprobación del propietario.

## Cierre F10A — comprobado el 2026-12-29 (Lima)
Run 52402958696 SUCCESS 4/4. Windows 2025 job 162095781141, SHA 437ee7950f606b10c2b735dfceac1f2574dd5575, 83 marcadores T PASS distintos, RESULT=REGRESSION_PASS. T25_PREFLIGHT y LOGOUT_REPLAY PASS; 1.147 solicitudes, 6 clientes, 60 s, P95 263 ms, máximo 632 ms, SOAK_HTTP e INTEGRITY PASS. Continuidad de proceso 209 ms (incluye checkout), reinicio 2.982 ms, T25_WORKER_FAILOVER y RESTART PASS; ORIGIN_LIMIT PASS (40 intentos alternados, 41 bloqueado). Prueba de proceso en un host, no caída de host/StateServer, RTO ni SLA. La regresión corta F9 en esta ejecución dio p95 123 ms y máximo 137 ms; no comparar pruebas de entornos distintos como mejora garantizada. F10A cerrada en laboratorio; F10B pendiente de inventario del propietario, HTTPS y configuración real.

## Inicio F10B — 2026-12-29
Inventario Windows de solo lectura, SHA 6a689fb05a92006473a6c8b2ecadcb327210064c, [run 52626289715](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52626289715), job 162853127426 SUCCESS; T26_HOST_INVENTORY_FORMAT=PASS. Confirma ejecución y formato limitado en Windows 2025 hospedado, no el estado del equipo del propietario. La reejecución general 52626289575 estaba en curso; ningún cambio en código de aplicación desde F10A. Requiere inventario local y selección del ambiente. No producción ni gasto.
