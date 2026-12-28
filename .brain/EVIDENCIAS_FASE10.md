# Inicio F10 — 2026-12-28 (Lima)
Base F9: f96941444627fa49c06c3ff34053187f5091949e, SHA de arnés F10A: 437ee7950f606b10c2b735dfceac1f2574dd5575. Rama professionalization/phase-10-production-readiness.
[Ejecución 52402958696](https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52402958696)
- Configuración: job 162095780847 SUCCESS; T25_CONFIG_REJECT_DEV y T25_CONFIG_STRUCTURAL PASS. Solo estructura XML, no prueba TLS real, secretos ni descifrado.
- Dependencias: job 162095781130 SUCCESS; 30 paquetes, 34 consultas OSV, 0 coincidencias en alcance, 52 commits y 0 indicadores heurísticos; gate PASS.
- SQL Server 2022: job 162095781182 SUCCESS; 16.0.4335.5, migraciones F3/F9, rechazo de estado inválido, export, T24_AUTH_CONTAINER, T18_BACKUP_RESTORE y CONTAINER_RESULT PASS.
- Windows 2025: job 162095781141 en curso al registrar; T25 carga sostenida, caída/reinicio de IIS, replay de logout, límite de origen aún sin evidencia final. No cerrar F10A hasta comprobar el log.
- Master verificada sin cambios: 300b64ecf422a545f5172c21af33802fe1b3ef52. No despliegue/pago. F10B/C necesitan entorno real y aprobación del propietario.
