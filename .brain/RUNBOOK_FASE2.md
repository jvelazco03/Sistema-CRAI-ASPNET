# Fase 2 — procedimiento de línea base funcional (verificado)
1. Preparar Windows con VS/MSBuild, .NET Framework 4.8 targeting pack, NuGet, SQL Server LocalDB e IIS Express. Usar sólo máquina desechable.
2. Clonar repositorio; seleccionar la rama F2 y fijar el SHA de pruebas 954e1b7f1e8daf28a714aa9962a82456d7c124ed. No modificar master.
3. En raíz ejecutar `powershell -NoProfile -File scripts/phase2/Invoke-Baseline.ps1`. GitHub Actions ejecuta sobre windows-2022 y sólo ante cambios de scripts/workflow en rama F2 pública.
4. El script restaura y compila Release, inicializa una instancia LocalDB única, utiliza únicamente los lotes DDL revisados y crea datos ficticios. No ejecuta reset ni datos iniciales originales. Sustituye la conexión sólo en copia temporal, restaura configuración al finalizar y detiene la instancia.
5. Verifica arranque local, inicio de sesión, lectura de catálogo y una venta interna ficticia (sin pago); comprueba cabecera, detalle y stock. No prueba todos los CRUD ni seguridad integral.
6. Conservar marcadores CRAI_EVIDENCE y enlace de ejecución sin logs crudos, credenciales ni datos personales. Si hay error, registrar etapa y resolver con evidencia, no marcar aprobado.
Criterio mínimo de salida F2 satisfecho en ejecuciones 51401256097 y 51401730028. Pendientes: pruebas integrales de seguridad, CRUD, exportación/importación, casos extremos y regresión. No desplegar.
