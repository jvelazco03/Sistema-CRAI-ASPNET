# F8 — cierre técnico en laboratorio
Fecha 2026-12-27 (Lima). Base 72a45faaa0b6df151738d9be2068dbf294298b3f; código/arnés probado 3c6fcb0dbfb5eada72848c9d5652a5ae6a4d8546; rama professionalization/phase-8-ux.
Run: https://github.com/jvelazco03/Sistema-CRAI-ASPNET/actions/runs/52179556351; job 161353488511 Windows 2025, status completed, conclusion success (1/1). RESULT=REGRESSION_PASS; 54 marcadores T PASS distintos. LocalDB listo al primer intento, 6 tablas, 11 procedimientos, SQL 17.0.4025.3, MSBuild 18.13.1.56102.
## Verificaciones
- Contratos estáticos y node --check de scripts JS: PASS. El ejecutor Linux no pudo iniciar Chromium (binario ausente); no se cuenta como prueba visual.
- Restore, build Release, autenticación, roles, CSRF, sesión, catálogo, CRUD, Excel, concurrencia, rollback, fallo SQL, migración y cuentas: marcadores de regresión PASS.
- T21_CATALOG_DESKTOP y T21_CATALOG_MOBILE: PASS, indicadores consistentes con página, búsqueda sin coincidencias, estilos locales; visibilidad por rol y administrador a 320 px verificados dentro del arnés.
- T17_BROWSER_DESKTOP/MOBILE y T17_BROWSER: PASS. T19_PAGINATION y T19_KEYBOARD_ACCESSIBILITY: PASS. Consulta de 2000 resultados y 5 tarjetas por página; sin cambios en SQL/DAO.
- T20_PORTFOLIO PASS y cuatro capturas reales de Edge, recuperadas de los logs, longitud y SHA-256 coincidentes. Revisión visual: login escritorio, catálogo Admin con cinco resultados (2 stock bajo, 1 agotado), bandeja con recurso sintético y catálogo lector a 390 px. Sin desbordes visibles; la cabecera de indicadores ocupa parte del primer viewport móvil, aceptable en alcance (no auditoría WCAG). Las capturas no contienen contraseñas ni datos reales.
## Carga sintética
2000 libros, 120 GET exitosos, 6 clientes; p95 51 ms, máximo 74 ms, tiempo total 743 ms. T19_LOAD_INTEGRITY PASS. Umbrales de laboratorio p95 <=3000 ms y máximo <=10000 ms. No SLA ni comparación controlada entre máquinas.
## Capturas verificadas
| Archivo | Bytes | SHA-256 |
|---|---:|---|
| login.jpg | 28906 | 8a07efd224dc7632c9ff6a82db3a6c9013723747219374e78ec90d60601a0583 |
| catalog.jpg | 72745 | ff58847d05b4a2ea88c8b13ccbdf36e498c02d7fffae387e6577ff7e0547d183 |
| cart.jpg | 39605 | 966c663dd6a3611c8d16a6d1346e25b97f9655fe94f48f47968621e5389bab1a |
| mobile.jpg | 31262 | 14b4295ed8de8b251b1eede31e4020a7108a0a8ed54571686d76db4d850c0547 |
Galería: [F8](../docs/phase8/README.md).
## Límites
No nueva ejecución en el PC del propietario, pruebas manuales pendientes. No historial de circulación global ni reportes nuevos: exportación de libros existente, indicadores por consulta/página. Sin nuevos paquetes, cambio de SQL, deploy, merge ni pago. Runner estándar condicionado a repositorio público (GitHub Actions gratuito en este alcance, sin runners grandes ni subida de artifacts). No se reejecutaron jobs independientes OSV y SQL container/backup de F5; mantienen evidencia histórica. No producción certificada. Master de referencia 300b64ecf422a545f5172c21af33802fe1b3ef52.
