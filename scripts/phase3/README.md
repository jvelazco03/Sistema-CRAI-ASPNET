# F3 — seguridad y regreso funcional
Rama de trabajo independiente, no producción. Ejecutar en Windows desechable:
`powershell -NoProfile -File scripts/phase3/Invoke-Regression.ps1`.
El script restaura, compila y prueba con LocalDB, IIS Express y datos generados. No utiliza ningún dato ni credencial real. No ejecuta migraciones en bases existentes.
## Adopción en una instalación existente (pendiente de autorización)
- Hacer respaldo privado y validar restauración; ensayar en copia aislada.
- Revisar el esquema y la migración de contraseña, mantener aplicación y procedimiento de autenticación sincronizados. No ejecutar Libreria.sql sobre una base real: contiene inicialización destructiva.
- La aplicación sólo acepta hashes PBKDF2-HMAC-SHA256 con salt individual (600 000 rondas); las claves legadas no permiten login. No se convierte ni reutiliza una clave antigua.
- Para cada usuario, organizar restablecimiento mediante canal autorizado y asignar el resultado de UsuarioDAO.HashPassword en Clave, mediante procedimiento administrativo seguro y parametrizado, sin registrar la clave. Se requiere diseño/validación del proceso de identidad y rotación antes de cualquier producción. No hay cuenta predeterminada.
- Revisar datos históricos antes de aplicar restricciones de precio/cantidad/stock. No borrar registros para forzar la migración.
- Requiere HTTPS en Release publicado, revisión de configuración, roles y dependencias, y confirmar que no existen credenciales reutilizadas en historial. No se modifica historial ni configuración de GitHub.
