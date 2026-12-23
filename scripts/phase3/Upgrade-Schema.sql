-- PROPUESTA: sólo base de ensayo respaldada, tras revisión manual. No ejecutar en producción automáticamente.
-- Conserva datos y bloquea credenciales anteriores sin reutilizarlas.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF EXISTS (SELECT 1 FROM tb_libro WHERE Stock IS NULL OR Stock < 0 OR Precio IS NULL OR Precio < 0)
    OR EXISTS (SELECT 1 FROM tb_venta_detalle WHERE Cantidad <= 0 OR PrecioUnitario < 0)
    OR EXISTS (SELECT 1 FROM tb_venta_cabecera WHERE Total < 0)
BEGIN
    ROLLBACK TRANSACTION;
    THROW 50001, 'Revisar datos antes de migrar.', 1;
END;
UPDATE tb_usuario SET Clave='RESET_REQUIRED' WHERE Clave NOT LIKE 'pbkdf2-sha256$600000$%';
ALTER TABLE tb_libro ALTER COLUMN Stock INT NOT NULL;
ALTER TABLE tb_libro ALTER COLUMN Precio DECIMAL(10,2) NOT NULL;
ALTER TABLE tb_libro WITH CHECK ADD CONSTRAINT CK_CRAI_Stock CHECK (Stock>=0), CONSTRAINT CK_CRAI_Precio CHECK (Precio>=0);
ALTER TABLE tb_venta_detalle WITH CHECK ADD CONSTRAINT CK_CRAI_Cantidad CHECK (Cantidad>0), CONSTRAINT CK_CRAI_PrecioUnitario CHECK (PrecioUnitario>=0);
ALTER TABLE tb_venta_cabecera WITH CHECK ADD CONSTRAINT CK_CRAI_Total CHECK (Total>=0);
EXEC(N'CREATE OR ALTER PROCEDURE usp_validarUsuario @NombreUsuario VARCHAR(50) AS BEGIN SET NOCOUNT ON; SELECT u.IdUsuario,u.NombreUsuario,u.IdRol,u.Clave,r.Nombre AS RolNombre FROM tb_usuario u INNER JOIN tb_rol r ON u.IdRol=r.IdRol WHERE u.NombreUsuario=@NombreUsuario AND u.Activo=1; END;');
EXEC(N'CREATE OR ALTER PROCEDURE usp_listarLibro AS BEGIN SELECT l.CodigoLibro, l.Titulo, l.ISBN, l.CodigoEditorial, e.Nombre, l.Precio, l.Stock FROM tb_libro l INNER JOIN tb_editorial e ON l.CodigoEditorial=e.CodigoEditorial; END;');
COMMIT TRANSACTION;
