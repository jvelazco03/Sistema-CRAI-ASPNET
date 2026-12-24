# Arquitectura observada
Razor/Bootstrap/jQuery → controladores ASP.NET MVC → entidades y contratos del dominio → DAO_Implement (ADO.NET) → SQL Server.
Proyectos: Gestion de biblotecas vFinal, Dominio.Dominio, Dominio.Repositorio, DAO_Implement.
Flujos: autenticación, libros, editoriales, importación/exportación Excel, carrito y ventas. Seis tablas: rol, usuario, editorial, libro, cabecera y detalle de venta. 11 procedimientos detectados. Verificar implementación y relaciones en fase 2.
No afirmar capas independientes desplegadas ni modernización sin comprobación. Las modificaciones de arquitectura necesitan ADR y pruebas previas.

## F4 (implementación verificada en laboratorio)
- MVC: rutas, ModelState, filtros, sesión y resultados HTTP.
- Dominio.Dominio: entidades, DTO, LibroRules y CartRules sin MVC ni conexión SQL.
- Servicios web: ExcelCatalog (formato y validación de paquetes), LoginThrottle (estado limitado por proceso y reloj inyectado).
- Presentación: FlashMessage (datos), Razor codifica contenido y Bootstrap presenta alertas locales.
- DAO_Implement: ADO.NET; VentaDAO mantiene stock/precio/total y cabecera/detalle en la transacción. InsertarLote mantiene atomicidad.
- No se introducen servicios remotos, ORM, nuevos paquetes ni un contenedor DI. Repositorios y procedimientos siguen existentes; la separación es gradual.
