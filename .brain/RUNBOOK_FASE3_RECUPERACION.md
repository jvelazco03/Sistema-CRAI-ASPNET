# Runbook F3 — recuperación y respaldo (no ejecutar contra producción sin aprobación)
Fecha: 2026-12-24. Validación sintética: run 51643845198. No contiene datos, secretos o backups reales.
## Recuperación administrativa
1. Abrir caso privado, validar identidad por proceso institucional independiente (presencial o canal gestionado con verificación autorizada), confirmar identificador de cuenta, aprobación y operador. No usar preguntas de seguridad ni confiar sólo en un correo no verificado.
2. Usar sesión de administración restringida de SQL Server con autenticación integrada, derecho mínimo de actualización de Clave en cuentas activas. Revisar destino y backup; no usar credencial de aplicación compartida o identidad no autorizada. Proteger bitácora privada.
3. En consola local segura ejecutar scripts/phase3/Reset-CraiAccount.ps1 con -ConnectionString de base explícita con Integrated Security, -UserId, -Ticket y -IdentityVerified sólo tras verificación. El operador/usuario autorizado ingresa y confirma clave de 15–256 caracteres en prompts SecureString. No pasar claves como argumentos ni registrar texto plano, hash ni conexión. El script no envía correos ni tokens.
4. Confirmar RESET_OK, verificar acceso mediante canal seguro y cerrar sesión anterior. El filtro comprueba sello de credencial/rol en peticiones protegidas. Registrar en sistema privado identificador de caso, quién autorizó, fecha, resultado; el script no crea registro durable por sí solo. Si no se puede verificar identidad, no restablecer.
5. No instalar endpoint público de recuperación hasta diseñar identidad, entrega de token de un solo uso, expiración, tasa, notificación y auditabilidad. Sin pruebas con cuentas reales.
## Respaldo y restauración
1. Acordar RPO/RTO, frecuencia, retención, responsables, permisos, cifrado y almacenamiento privado; separar copias del servidor. No subir backups a Git público.
2. En destino aprobado realizar BACKUP DATABASE con CHECKSUM y COPY_ONLY para ensayo no disruptivo, comprobar RESTORE VERIFYONLY; verificar capacidad y versión destino.
3. Restaurar siempre inicialmente a nombre y rutas distintos con RESTORE ... WITH MOVE, CHECKSUM; ejecutar DBCC CHECKDB y verificar recuentos, referencias, stock, ventas, permisos, login y exportación en copia aislada.
4. Registrar duración, versión, integridad, inventario y resultado sin datos reales en repositorio. Ensayar reversión (recuperar copia previa) y decidir con responsable antes de afectar producción. No sobrescribir origen ni usar WITH REPLACE en ensayo.
5. Para prueba reproducible sintética solamente: scripts/phase3/Verify-MigrationContainer.sh vía GitHub-hosted público. No ejecuta pagos ni despliega servicio.
## Adopción
El cierre F3 sólo cubre laboratorio. Proteger tráfico con HTTPS, revisar configuración de IIS/sesión, credenciales históricas fuera del repo, limitar peticiones en proxy confiable, revisar logs y alertas, y validar migración/restauración sobre copia real sólo con autorización. No ejecutar Libreria.sql en base existente.
