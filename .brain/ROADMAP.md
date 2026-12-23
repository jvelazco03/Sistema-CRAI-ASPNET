# Roadmap con criterios de salida
F1 Diagnóstico: SHA fijado, brain y plan; completado, commit 1cb9bdad22e4c4765b9fb7b713f6a2653428d535.
F2 Entorno reproducible: línea base de smoke completada; restore, build, esquema aislado, fixtures y smoke de login, catálogo y venta registrados. CRUD completo y pruebas restantes pendientes.
F3 Seguridad e integridad: controles principales implementados y regresión crítica aprobada en run 51408118473. CRUD e importación Excel aprobados en 51414561649. Exportación corregida, revalidación bloqueada por LocalDB; migración, caída/recuperación BD y remediación de un aviso de dependencia pendientes. No cerrar F3 todavía.
F4 Calidad de arquitectura: separar responsabilidades sólo con evidencia; ADR y regresión.
F5 CI y pruebas: build y suite crítica verdes; validar cuotas antes de activar recursos.
F6 Portafolio: README verificable, capturas sintéticas, diagrama, demo previa autorización y revisión de titularidad.
No merge a master, despliegue ni cambio de configuración sin autorización. Estimación inicial F2–F6: 9–20 jornadas, a revisar tras compilación.
