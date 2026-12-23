# Línea base estática
Fecha: 2026-12-23. SHA 300b64ecf422a545f5172c21af33802fe1b3ef52, árbol 3c463817821813601f2fab0abb73245329416256.
Fuente: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/tree/300b64ecf422a545f5172c21af33802fe1b3ef52
4 proyectos; C#, .NET Framework 4.8, MVC 5.2.9, SQL Server, ADO.NET, Bootstrap 5.2.3, jQuery 3.7.0, ClosedXML 0.105.0, packages.config.
Build Release y smoke verificados en dos ejecuciones Windows. Pruebas completas de regresión y seguridad pendientes. Entorno de referencia propuesto: Windows, VS/MSBuild, targeting pack 4.8, NuGet, SQL Server aislado, IIS Express local.
Procedimiento: checkout del SHA en copia desechable, restaurar NuGet, compilar Release, revisar y aplicar esquema exclusivamente en instancia de prueba, configurar credenciales locales ignoradas por Git, ejecutar matriz. Registrar versiones, duración, SHA, resultados y evidencias saneadas. Nunca usar datos reales.

## Línea base de ejecución F2
Fecha: 2026-12-23. SHA de pruebas: 954e1b7f1e8daf28a714aa9962a82456d7c124ed (sólo documentación y herramientas de pruebas sobre código original).
Windows Server 2022 (10.0.20348.0), imagen 20261213.394.1, MSBuild 17.14.60.43110, NuGet 8.0.1.101, SQL LocalDB 15.0.4382.1, IIS Express. Versiones observadas; imagen hospedada puede cambiar.
Resultado: restore, build Release, 6 tablas, 11 procedimientos, datos sintéticos, arranque, login, catálogo y venta interna: PASS. Evidencia: .brain/EVIDENCIAS_FASE2.md. No equivale a pruebas de producción.
