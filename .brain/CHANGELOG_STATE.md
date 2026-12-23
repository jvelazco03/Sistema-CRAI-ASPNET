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
