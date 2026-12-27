# ADR 0009 — Panel de catálogo incremental
Estado: aceptado para laboratorio F8, validado en Windows 2025 (run 52179556351, 54 T PASS).
## Contexto
La base validada pagina cinco títulos por consulta. Ya calcula totalRegistros mediante ContarLibros. Venta/Index redirige al carrito, por lo que un dashboard histórico exigiría nuevos contratos y políticas de acceso.
## Decisión
Conservar DAO, SQL, dominio, roles, endpoints y tamaño de página. Exponer totalRegistros al ViewModel y calcular indicadores de página en Razor sobre la lista materializada. Etiquetar su alcance explícitamente. No gráficos ni totales de transacciones inventados. CSS local y tipografía del sistema, sin nuevos paquetes ni CDN en layout/login. Paleta azul marino, blanco y oro discreto; estados con texto además de color. Navegación enlaza recursos existentes.
## Consecuencias
No hay carga SQL adicional; el conteo de búsqueda puede cambiar ante escrituras concurrentes como antes. El panel no sustituye un inventario global ni reportes históricos. Se verificará el contrato de HTML y regresión en Windows estándar público. No se certifica WCAG ni producción.
