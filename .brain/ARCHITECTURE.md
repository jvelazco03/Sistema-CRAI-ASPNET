# Arquitectura observada
Razor/Bootstrap/jQuery → controladores ASP.NET MVC → entidades y contratos del dominio → DAO_Implement (ADO.NET) → SQL Server.
Proyectos: Gestion de biblotecas vFinal, Dominio.Dominio, Dominio.Repositorio, DAO_Implement.
Flujos: autenticación, libros, editoriales, importación/exportación Excel, carrito y ventas. Seis tablas: rol, usuario, editorial, libro, cabecera y detalle de venta. 11 procedimientos detectados. Verificar implementación y relaciones en fase 2.
No afirmar capas independientes desplegadas ni modernización sin comprobación. Las modificaciones de arquitectura necesitan ADR y pruebas previas.
