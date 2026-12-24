# Guía para explicar CRAI en entrevista
- Explica el problema: catálogo, editoriales y circulación; distingue función interna de pago o préstamo real.
- Dibuja MVC → dominio/servicios → DAO → SQL. Explica por qué se mantuvo el monolito y no se introdujo ORM/microservicios.
- Muestra una transacción de venta: stock condicionado, precio del servidor, cabecera/detalle y rollback; describe qué ocurre si dos sesiones quieren el último recurso.
- Explica PBKDF2, CSRF, roles, revocación de sesión y límite por cuenta/origen. No afirmar seguridad absoluta ni escalado distribuido.
- Explica cómo se construyó un XLSX válido y por qué se valida antes de persistir el lote.
- Describe CI y la incidencia LocalDB: fallo de disponibilidad, reintento exitoso, causa raíz desconocida. No ocultar fallos.
- Distingue 50 marcadores de pruebas de cobertura porcentual; resultados sintéticos de SLA real.
- Si te preguntan por contribuciones, separa autoría original, decisiones propias y mejoras asistidas por IA. Practica leyendo el código de cada flujo; no memorices afirmaciones que no puedas demostrar.
- Próxima mejora: despliegue solo autorizado con HTTPS, monitoreo, restauración ensayada y pruebas de carga sostenidas.
