# Registro de trabajo
- 2026-12-23 — F1: revisión estática de 18 archivos y árbol al SHA 300b64ecf422a545f5172c21af33802fe1b3ef52; diagnóstico privado conservado fuera del repositorio.
- 2026-12-23 — F1: permiso de escritura validado creando la rama professionalization/phase-1-baseline desde el SHA original de master.
- 2026-12-23 — F1: incorporación de documentación y brain en esta rama. Consultar el historial de Git para identificar el commit documental; no se ha cambiado el código de aplicación. No hay resultados de ejecución.
- Próximo paso: F2, baseline reproducible y registro de pruebas.
- 2026-12-23 — F2: rama professionalization/phase-2-stabilization desde 1cb9bdad22e4c4765b9fb7b713f6a2653428d535; automatización Windows y script de baseline incorporados. Primera ejecución 51401256097: éxito (restore, build, esquema, arranque, login y lectura).
- 2026-12-23 — F2: prueba de venta interna sintética añadida; segunda ejecución 51401730028 en 954e1b7f1e8daf28a714aa9962a82456d7c124ed: éxito; registra cabecera/detalle y verifica stock. Sin operaciones de pago ni despliegue.
- 2026-12-23 — F2: evidencia saneada, línea base funcional de smoke y matriz actualizadas. F3 próxima; CRUD completo y pruebas de seguridad, concurrencia y regresión pendientes.
- 2026-12-23 — F3: rama independiente desde F2 2386b64aacc1d436bed1678d25202a271f1c9a53; controles de autenticación, autorización, solicitudes, integridad y validación incorporados. Pruebas en Windows, sin datos reales.
- 2026-12-23 — F3: primera ejecución detectó compilación CS0104; ajuste y repetición exitosos. Intentos ampliados revelaron bloqueos de arnés/entorno; se aisló el ejecutable de concurrencia fuera del directorio IIS.
- 2026-12-23 — F3: ejecución final 51408118473, 5d2646f4c4007a3549823f6d9ab82890a3c5e8eb, conclusión success y REGRESSION_PASS; detalles y pendientes en EVIDENCIAS_FASE3.md y TEST_MATRIX.md. No aplicar migración en producción sin autorización.

- 2026-12-23 — F3 complementaria: controles Excel ampliados, CRUD e importación aprobados en run 51414561649; exportación con ID editorial incorrecto corregida en ba6b0bb. Compiló; reintentos 51415081513 y 51415701761 bloqueados por LocalDB. OSV detectó un aviso; revisión histórica heurística sin indicadores en 18 commits. Pruebas de caída/recuperación y migración legada implementadas pero no alcanzadas. Evidencias complementarias y matriz actualizadas; mantener F3 abierta.

- 2026-12-24 — F3: LocalDB arrancado antes de build y matriz Windows 2022/2025; SQL Developer 2022 independiente. Run 51626731167 4/4 jobs aprobados; T10, T15, migración y reset aprobados. Aviso OSV identificado y jQuery.Validation actualizado a 1.21.0, JS debug/min y bundle alineados; run 51627089936 4/4 jobs aprobados, 0 avisos en alcance. Run 51627526080 cf9729a19bb1483ce21a91334a59a212ab42a3bc 4/4 jobs aprobados, matriz acceso/roles/CSRF y concurrencia web. Evidencias y ADR 0003 actualizados; pendientes operativos y endurecimiento registrados. Sin pago ni cambios a master.

- 2026-12-24 — F3 cierre técnico: límite login, recuperación offline, sellos sesión, importación Excel atómica/estricta, assets de login local; browser Edge y backup/restore SQL. Run 51643845198 bb906557894d036f73c51e435ebed931faa50525 4/4 jobs success y 39 marcadores T PASS por entorno Windows. Evidencias, runbook y ADR 0004 incorporados. Pendientes preproducción explicitados. Master intacta.

- 2026-12-24 F4: rama desde c038f910f9704725dc1e0fa13742e29116c7c036. Refactor incremental, alertas locales y harness T18; CI aún pendiente de registrar.

- 2026-12-24 F4: cierre técnico incremental, código 60c767f3ff13015db7a939ef27a8bf8421ed46d6, run 51651973197 4/4 jobs success. Evidencias F4 y límites registrados; master y F3 intactos.

- 2026-12-24 F5: rama propia base 6ced7c288f52db6d26b3e1eac1627dfb99a2e2c3. Paginación acotada, navegación semántica, correlación de solicitudes, gates y carga sintética; resultados pendientes.

- 2026-12-24 F5: run 51659010519, 3/4 jobs aprobados al corte; métricas Windows 2025 registradas, cierre pendiente de Windows 2022.

- 2026-12-24 F5: Windows 2022 intento 1 bloqueado en LocalDB; restore, build y harness PASS. Reejecución gratuita del job fallido aceptada; revisar job 159687157646. No declarar cierre.

- 2026-12-24 F5 cierre técnico: segundo intento Windows 2022 job 159687157646, LOCALDB_ATTEMPTS=1 y REGRESSION_PASS. Run 51659010519 success 4/4, código 5ea8e9eb700f949b736dd0fa324b7ec35437d04e; 50 marcadores T PASS distintos por Windows, 120 GET exitosos por Windows. p95 46/67 ms. Documentación posterior sin cambio de código. Master y ramas anteriores intactas. Siguiente F6.

- 2026-12-24 F6 iniciada desde 29bc3676e64c2843f43498b4ee644bf8d106729f; documentación profesional y captura reproducible de datos sintéticos. No modificación de código funcional ni master.

- 2026-12-24 F6 cierre de portafolio: run 51668293298, d661359fa56b9f6763a9f1b9c18078d5601aafbc, 52 T PASS, 4 capturas revisadas con SHA-256 coincidente. README, diagramas, caso de estudio y brain cerrados; sin despliegue ni publicación en LinkedIn.

- 2026-12-24 F7: rama professionalization/phase-7-positioning desde bd43fb3274d232dd4a2cd7bdca3b0a9b7a65e18c. Plantilla estática y documentación, kit personal privado, CV y video visual preparados. Revisión estática; navegador local ausente. Publicación y validación final pendientes. Master y aplicación sin cambios.

- 2026-12-27 Validación local: rama professionalization/local-validation desde 920ffe0264b09356d1c624e80e2681719a8bf34e. Evidencia aportada por propietario de compilación, regresión PASS, arranque SQL y catálogo Admin; métricas y límites en EVIDENCIAS_VALIDACION_LOCAL.md. Sin cambio funcional ni nuevo CI solicitado. Pendiente pruebas manuales restantes y limpieza de demo.

- F8: implementación inicial UX en rama independiente desde 72a45faaa0b6df151738d9be2068dbf294298b3f; total de consulta y métricas por página, navegación, login, formularios/bandeja, CSS local; pruebas ampliadas. Sin cambios SQL/dominio ni master. CI pendiente.
- F8 cierre técnico: 3c6fcb0dbfb5eada72848c9d5652a5ae6a4d8546, run 52179556351 1/1 success, 54 T PASS y cuatro capturas verificadas. Validación local manual F8 pendiente. Sin master, deploy ni pago.

- 2026-12-28 Revisión F8: rama professionalization/phase-8-abuse-review desde d483004dfeaf8d82aa651279478f8aad55cf175f; diff UX revisado, arnés T22 ampliado sin cambio funcional. Run 52318148009 1/1 success, 62 T PASS, 9 nuevos T22; master sin cambios. Ver EVIDENCIAS_REVISION_FASE8.md.

- 2026-12-28: F9A, migración aditiva, clave persistente, pruebas T23 y workflow de regresión/dependencias/restauración. Pendiente evidencia de ejecución.

- 2026-12-28: corrección opciones de índice filtrado; SQL Server 2022 y dependencia OSV aprobados. Evidencia de regresión Windows aún pendiente.

- 2026-12-28: segundo run registra 64 PASS y bloqueo T23_PROCESS_REPLAY. Se sustituye supervisión Start-Process por arnés de procesos gestionado; tercera ejecución en curso.

- F9A: 69 T PASS y 3/3 jobs. F9B/C: transición de sesión mediante grant SQL efímero, ticket vinculado al SID, limitador SQL y arnés IIS doble. Pendiente CI.

- 2026-12-28: F9 cierre laboratorio; run 52348673212 75 T PASS, run 52349064104 76 T PASS, 3/3 jobs cada uno. Grant de un solo uso probado en último SHA; rotación, sesión compartida y limitador de cuenta aprobado. No despliegue.

- 2026-12-28: F10A iniciada desde F9, simulación de caída/reinicio, carga sostenida, límite de origen, replay de logout y gate de configuración, pendiente ejecución.

- F10A: 3 jobs aprobados de run 52402958696, pendiente regresión completa Windows.

- 2026-12-29: cierre F10A con 4/4 jobs, 83 T PASS Windows; F10B inventario local de solo lectura y decisiones pendientes.

- 2026-12-29: verificación de formato de inventario T26 aprobada en Windows CI (52626289715); pendiente ejecutar en PC real.
