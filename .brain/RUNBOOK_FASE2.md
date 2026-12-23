# Fase 2 — procedimiento de línea base funcional (propuesto, no ejecutado)
1. Preparar Windows con herramientas ASP.NET clásico, targeting pack .NET Framework 4.8, MSBuild, NuGet y SQL Server aislado localmente. Confirmar versiones y disponibilidad antes de empezar.
2. Clonar el repositorio en un directorio de prueba. Verificar SHA de master y rama de trabajo. Para reproducir el comportamiento original, usar una copia separada en checkout detached al SHA base; no modificar master.
3. Restaurar paquetes con NuGet y compilar la solución Release con MSBuild. Registrar resultado, versiones y duración. No modificar dependencias sin diagnóstico y pruebas.
4. Revisar el script SQL completo antes de ejecutarlo. Usar instancia desechable, datos sintéticos y credenciales locales no versionadas. No conectar bases de producción.
5. Arrancar localmente con IIS Express, sin exponer puerto público. Ejecutar smoke tests T01–T03, T08 y T11 de TEST_MATRIX, y registrar resultados. Pruebas adicionales según prioridades del diagnóstico privado y el entorno.
6. Documentar SHA, entorno, resultado esperado/observado, errores y evidencias saneadas. Conservar evidencia detallada en almacenamiento privado.
Criterio de salida: pasos reproducibles y resultados verificados; si hay errores, documentar el bloqueo original y crear un plan de corrección. No declarar éxito si faltan pruebas.
