# ADR 0003 — verificación aislada multiplataforma
Fecha: 2026-12-24. Estado: aceptada para rama F3.
Contexto: arranque intermitente de LocalDB; aviso de dependencia y pruebas de migración bloqueadas.
Decisión: arrancar LocalDB antes de restore/build y esperar con límite; matriz Windows 2022 y 2025 estándar; contenedor SQL Server Developer 2022 separado, exclusivamente GitHub-hosted público, sin puertos ni volúmenes persistentes. Auditoría OSV independiente. Conservar ambas distribuciones upstream de jQuery Validation 1.21.0 y bundle explícito, remover vsdoc antiguo.
Evidencia: cf9729a19bb1483ce21a91334a59a212ab42a3bc, run 51627526080, cuatro jobs success. Versiones de SQL e imágenes registradas; tag 2022-latest puede cambiar, por lo que no es reproducibilidad binaria absoluta. Futuro: fijar imagen por digest y revisar actualización periódica.
Costos: GitHub Actions runners estándar en repositorios públicos sin cargo de ejecución (https://docs.github.com/en/actions/concepts/billing-and-usage); SQL Developer únicamente para desarrollo/pruebas (https://learn.microsoft.com/sql/linux/quickstart-install-connect-docker). No servicios cloud pagados ni artefactos.
Consecuencias: dos entornos web y verificación SQL independiente mejoran cobertura; tiempos CI mayores. No equivale a prueba de producción, carga o recuperación formal.
