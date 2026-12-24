# ADR 0004 — controles de cierre F3
Fecha: 2026-12-24. Aceptada en alcance laboratorio.
- Autenticación: limitador en memoria por cuenta y origen, ventana fija y tamaño acotado. Ventaja: sin alterar esquema ni añadir servicio de pago; límite: se reinicia con proceso y no comparte entre instancias; bloqueo temporal puede ser abusado. Futuro: almacenamiento compartido/proxy confiable, prueba expiración/origen, métricas y análisis de carga.
- Recuperación: herramienta offline con identidad integrada SQL, atestación previa y ticket privado, PBKDF2; no credenciales ni usuarios reales. Sello derivado de hash y rol valida sesión en consultas protegidas. No despliegue de recuperación pública, falta aprobación institucional y evidencia durable de identidad.
- Excel: validar completamente y transaccionar lote, comprobar bytes expandidos, entradas, relaciones externas, hojas y precisión; duplicado aborta todo lote, no importación parcial. 
- Browser: Edge headless con Playwright-core 1.66.1 de prueba, red externa bloqueada y credenciales sintéticas. Copias locales jQuery de login, no CDN antigua. No cobertura UI universal ni inspección visual manual.
- Backups: SQL Developer en contenedor desechable crea, verifica y restaura copia separada; no retención de archivos reales. RPO/RTO dependen de infraestructura autorizada.
Fuentes de referencia: https://cheatsheetseries.owasp.org/cheatsheets/Authentication_Cheat_Sheet.html ; https://playwright.dev/docs/browsers ; https://docs.github.com/en/actions/concepts/billing-and-usage.
Evidencia bb906557894d036f73c51e435ebed931faa50525, run 51643845198, 4/4 jobs success. Cierre técnico F3 y puerta F4; no producción ni merge.
