-- Additive, repeatable upgrade. Run on a backed-up, reviewed CRAI schema in maintenance.
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    IF COL_LENGTH('dbo.tb_venta_cabecera','OperacionId') IS NULL
        ALTER TABLE dbo.tb_venta_cabecera ADD OperacionId uniqueidentifier NULL;
    IF COL_LENGTH('dbo.tb_venta_cabecera','OperacionHuella') IS NULL
        ALTER TABLE dbo.tb_venta_cabecera ADD OperacionHuella binary(32) NULL;
    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints WHERE name='CK_CRAI_OperacionPair' AND parent_object_id=OBJECT_ID('dbo.tb_venta_cabecera'))
        EXEC(N'ALTER TABLE dbo.tb_venta_cabecera WITH CHECK ADD CONSTRAINT CK_CRAI_OperacionPair CHECK ((OperacionId IS NULL AND OperacionHuella IS NULL) OR (OperacionId IS NOT NULL AND OperacionHuella IS NOT NULL))');
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE name='UX_CRAI_Operacion' AND object_id=OBJECT_ID('dbo.tb_venta_cabecera'))
        EXEC(N'CREATE UNIQUE INDEX UX_CRAI_Operacion ON dbo.tb_venta_cabecera(IdUsuario,OperacionId) WHERE OperacionId IS NOT NULL');
    COMMIT;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK;
    THROW;
END CATCH;
