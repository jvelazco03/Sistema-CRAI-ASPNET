# Línea base estática
Fecha: 2026-12-23. SHA 300b64ecf422a545f5172c21af33802fe1b3ef52, árbol 3c463817821813601f2fab0abb73245329416256.
Fuente: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/tree/300b64ecf422a545f5172c21af33802fe1b3ef52
4 proyectos; C#, .NET Framework 4.8, MVC 5.2.9, SQL Server, ADO.NET, Bootstrap 5.2.3, jQuery 3.7.0, ClosedXML 0.105.0, packages.config.
Build: pendiente. Tests: pendientes. Entorno de referencia propuesto: Windows, VS/MSBuild, targeting pack 4.8, NuGet, SQL Server aislado, IIS Express local.
Procedimiento: checkout del SHA en copia desechable, restaurar NuGet, compilar Release, revisar y aplicar esquema exclusivamente en instancia de prueba, configurar credenciales locales ignoradas por Git, ejecutar matriz. Registrar versiones, duración, SHA, resultados y evidencias saneadas. Nunca usar datos reales.
