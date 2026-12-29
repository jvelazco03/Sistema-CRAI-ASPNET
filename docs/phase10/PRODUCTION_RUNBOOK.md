# CRAI — Runbook de preproducción
## 1. Inventario y aprobación
No ejecutar en producción. Confirmar Windows/IIS/.NET 4.8 soportados, SQL Server licenciado o autorizado, capacidad, dominio, certificado, cuenta de servicio y ambiente separado. Definir propietario de datos, monitoreo, retención y presupuesto; ningún recurso de pago sin aprobación.
## 2. Validación local
Clonar la rama F10 en un laboratorio nuevo, no sobre una copia con cambios. Ejecutar `powershell -NoProfile -File scripts/phase3/Invoke-Regression.ps1` en Windows con MSBuild, NuGet, .NET 4.8, LocalDB, IIS Express, ASP.NET State Service, Node y Edge. Este arnés usa datos sintéticos y restaura Web.config; no activar CRAI_PHASE10 en local (pruebas extra reservadas a CI hospedado).
## 3. Configuración privada
- IIS: binding HTTPS con certificado válido para el dominio, cadena confiable, renovación y redirección HTTP antes de autenticar; verificar cookies Secure, HttpOnly, SameSite y protección CSRF en tráfico real. HSTS solo al verificar HTTPS completo. Ninguna suplantación de X-Forwarded-For; definir origen confiable si proxy.
- SQL: cuenta mínima de ejecución sin DDL; cuenta de migración separada. TLS y certificado validado (Encrypt=true; TrustServerCertificate=false), sin credenciales en Git ni logs.
- Proteger connectionStrings y machineKey mediante mecanismo de configuración protegida soportado y ACL; en múltiples hosts coordinar claves cifradas y permisos con administrador. Nunca reutilizar claves de pruebas. No copiar secretos al informe.
- StateServer es un punto único de fallo; evaluar almacén compartido soportado y protegido, segmentación, persistencia y alta disponibilidad. Pruebas de F10A solo simulan caída de proceso en mismo host.
- Ejecutar `powershell -NoProfile -File scripts/phase10/Test-ProductionConfig.ps1 -ConfigPath <ruta privada>`: salida de estructura únicamente. Aun con PASS, exigir ensayo HTTPS real, descifrado autorizado, acceso SQL y revisión ACL.
Referencias: Microsoft Learn [protected configuration](https://learn.microsoft.com/en-us/aspnet/web-forms/overview/data-access/advanced-data-access-scenarios/protecting-connection-strings-and-other-configuration-information-vb), [SQL TLS](https://learn.microsoft.com/en-us/troubleshoot/sql/database-engine/connect/error-message-when-you-connect?view=sql-server-ver17).
## 4. Instalación y cambio
1. Compilar Release desde SHA aprobado, conservar hash de artefacto y dependencias.
2. Copiar respaldo comprobado y restaurar en entorno separado; registrar duración, integridad, capacidad y RPO/RTO acordados.
3. En copia existente: revisar esquema, aplicar F3 si corresponde, luego `scripts/phase9/Upgrade-Operational.sql` y `Upgrade-Authentication.sql`. No ejecutar el reset destructivo de Libreria.sql en una base existente.
4. Configurar staging privado con permisos mínimos y ensayar inicio, login, catálogo, CRUD, Excel, reserva, idempotencia y restauración. Los tickets previos requieren nuevo login.
5. Solo con GO del responsable y ventana autorizada, aplicar plan de cambio; conservar versión anterior, respaldo y scripts de reversión ensayados. En fallo detener escritura y decidir rollback de binario o restauración con reconciliación de transacciones; no revertir DB a ciegas.
## 5. GO/NO-GO
NO-GO mientras falte infraestructura, TLS verificado, claves seguras, respaldo restaurado, RPO/RTO aprobados, failover real, pruebas de carga representativas, revisión de seguridad, monitorización/alertas, validación funcional del propietario o aprobación del responsable. Sin SLA ni certificación de producción a partir de CI.

## Inventario previo a la validación local
Desde la raíz de una copia F10 ejecutar `powershell -NoProfile -File scripts/phase10/Get-LabReadiness.ps1`. Salida CRAI_HOST sin nombre de equipo, rutas, credenciales, IP ni datos reales. Comprueba presencia de herramientas, servicio y permisos, puertos del laboratorio y capacidad básica; no instala ni inicia nada. PASS permite intentar la regresión, no demuestra compatibilidad ni seguridad. MISSING requiere resolver con el propietario antes de ejecutar. Separar equipo de desarrollo del host de producción; no abrir puertos ni contratar hosting sin aprobación.
