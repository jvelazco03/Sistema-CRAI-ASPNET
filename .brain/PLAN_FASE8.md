# F8 — Experiencia de usuario y modernización visual
Base: 72a45faaa0b6df151738d9be2068dbf294298b3f (validación local). Rama: professionalization/phase-8-ux.
## Alcance
- Navegación compacta, marca CRAI, escritorio y móvil; acceso con teclado y roles visibles.
- Catálogo con indicadores calculados a partir del total de la consulta ya existente y los cinco títulos de la página. Stock bajo = 1–10; agotado <=0; no vender ni reservar sin stock. No presentar estas cifras como inventario global.
- Tarjetas compactas, búsqueda, estado vacío y controles descriptivos. Reutilizar rutas y formularios POST con antiforgery.
- Actualización visual compartida de formularios, editoriales, bandeja y acceso; enlaces de escritura ocultos a no administradores sin sustituir autorización del servidor.
- El histórico de circulación no se implementa en esta etapa: Venta/Index redirige a bandeja. No simular registros ni gráficos. El Excel existente permanece como exportación del catálogo.
## Criterios de salida
1. Compilación y regresión completa en Windows aislado.
2. Métricas coherentes con filtro/paginación, sin nueva consulta SQL; 0 resultados correcto, 2000 resultados con 5 fichas/página.
3. Vista Admin y Alumno, 1280 y 390 px; admin 320 px sin desbordamiento, foco, navegación con teclado, validación, POST protegidos.
4. Capturas sintéticas (sin credenciales) y revisión visual; no pago ni publicación de aplicación.
5. Brain con evidencia diferenciada de ejecución histórica.
