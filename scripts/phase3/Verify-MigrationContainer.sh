#!/usr/bin/env bash
# Ephemeral GitHub-hosted VM only. No published ports, volumes, or production database.
set -Eeuo pipefail
[[ "${GITHUB_ACTIONS:-}" == true && "${RUNNER_ENVIRONMENT:-}" == github-hosted ]] || { echo 'CI only'; exit 1; }
name="crai-migration-${GITHUB_RUN_ID}-${GITHUB_RUN_ATTEMPT}"
temp="$(mktemp -d)"
stage=CONTAINER_START
cleanup() { docker rm -f "$name" >/dev/null 2>&1 || true; rm -rf "$temp"; }
trap cleanup EXIT
trap 'echo "CRAI_EVIDENCE ${stage}=FAIL_OR_BLOCKED"; grep -hE "^Msg [0-9]+" "$temp/operational.log" "$temp/operation-check.log" 2>/dev/null | sed -E "s/^(Msg [0-9]+).*/CRAI_EVIDENCE SQL_ERROR=\1/" || true; exit 1' ERR
password="Aa1!$(openssl rand -hex 24)"
echo "::add-mask::$password"
docker run -d --name "$name" -e ACCEPT_EULA=Y -e MSSQL_PID=Developer -e "MSSQL_SA_PASSWORD=$password" mcr.microsoft.com/mssql/server:2022-latest >/dev/null
sqlcmd() { docker exec -i -e "SQLCMDPASSWORD=$password" "$name" /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -b "$@"; }
stage=CONTAINER_READY
ready=0
for i in $(seq 1 60); do
  if sqlcmd -Q 'SELECT 1' >"$temp/ready.log" 2>&1; then ready=1; break; fi
  sleep 5
done
[[ "$ready" == 1 ]] || { echo 'CRAI_EVIDENCE CONTAINER_READY=FAIL_OR_BLOCKED'; exit 1; }
echo 'CRAI_EVIDENCE CONTAINER_READY=PASS'
sqlcmd -Q 'SELECT CONVERT(varchar(30), SERVERPROPERTY('\''ProductVersion'\'')) AS SqlVersion' -h -1 -W | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | sed 's/^/CRAI_EVIDENCE CONTAINER_SQL_VERSION=/'
stage=T02_CONTAINER_LEGACY
git show 300b64ecf422a545f5172c21af33802fe1b3ef52:Libreria.sql > "$temp/legacy.sql"
python3 - "$temp/legacy.sql" "$temp/ddl.sql" <<'PY'
import re,sys
src=open(sys.argv[1],encoding='utf-8-sig').read()
batches=[b for b in re.split(r'(?im)^\s*GO\s*$',src) if re.search(r'(?im)^\s*CREATE\s+(?:TABLE|OR\s+ALTER\s+PROCEDURE)\s+',b)]
assert len(batches)==17
open(sys.argv[2],'w',encoding='utf-8').write('\nGO\n'.join(batches)+'\nGO\n')
PY
sqlcmd -Q 'CREATE DATABASE CRAI_MIGRATION_TEST' >"$temp/create.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST < "$temp/ddl.sql" >"$temp/schema.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST >"$temp/fixture.log" 2>&1 <<'SQL'
INSERT INTO tb_rol(IdRol,Nombre) VALUES (1,'Admin');
INSERT INTO tb_usuario(NombreUsuario,Clave,IdRol) VALUES ('migration_fixture','SYNTHETIC_LEGACY_ONLY',1);
INSERT INTO tb_editorial(CodigoEditorial,Nombre,Pais) VALUES (1,'Migration Press','PE');
INSERT INTO tb_libro(CodigoLibro,Titulo,ISBN,CodigoEditorial,Precio,Stock) VALUES ('MIG0001','Migration book','MIG-ISBN',1,10,-1);
INSERT INTO tb_venta_cabecera(IdUsuario,Total) SELECT IdUsuario,10 FROM tb_usuario WHERE NombreUsuario='migration_fixture';
INSERT INTO tb_venta_detalle(IdVenta,CodigoLibro,Cantidad,PrecioUnitario) SELECT IdVenta,'MIG0001',1,10 FROM tb_venta_cabecera;
SQL
echo 'CRAI_EVIDENCE T02_CONTAINER_LEGACY=PASS'
stage=T02_CONTAINER_REJECT_INVALID
if sqlcmd -d CRAI_MIGRATION_TEST < scripts/phase3/Upgrade-Schema.sql >"$temp/reject.log" 2>&1; then echo 'CRAI_EVIDENCE T02_CONTAINER_REJECT_INVALID=FAIL'; exit 1; fi
grep -q 'Msg 50001' "$temp/reject.log"
sqlcmd -d CRAI_MIGRATION_TEST >"$temp/assert.log" 2>&1 <<'SQL'
IF EXISTS (SELECT 1 FROM sys.check_constraints WHERE name LIKE 'CK_CRAI_%') OR NOT EXISTS (SELECT 1 FROM tb_usuario WHERE NombreUsuario='migration_fixture' AND Clave='SYNTHETIC_LEGACY_ONLY') THROW 51000,'Legacy state changed',1;
UPDATE tb_libro SET Stock=2 WHERE CodigoLibro='MIG0001';
SQL
echo 'CRAI_EVIDENCE T02_CONTAINER_REJECT_INVALID=PASS'
stage=T02_CONTAINER_MIGRATION
sqlcmd -d CRAI_MIGRATION_TEST < scripts/phase3/Upgrade-Schema.sql >"$temp/upgrade.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST >"$temp/verify.log" 2>&1 <<'SQL'
IF (SELECT COUNT(*) FROM sys.check_constraints WHERE name LIKE 'CK_CRAI_%' AND is_not_trusted=0) <> 5 THROW 51000,'Missing constraints',1;
IF NOT EXISTS (SELECT 1 FROM tb_usuario WHERE NombreUsuario='migration_fixture' AND Clave='RESET_REQUIRED') THROW 51000,'Reset marker absent',1;
IF NOT EXISTS (SELECT 1 FROM tb_venta_detalle WHERE CodigoLibro='MIG0001' AND Cantidad=1 AND PrecioUnitario=10) THROW 51000,'Sale lost',1;
IF NOT EXISTS (SELECT 1 FROM tb_libro WHERE CodigoLibro='MIG0001' AND Stock=2 AND Precio=10) THROW 51000,'Book mismatch',1;
DECLARE @libros TABLE(CodigoLibro varchar(7),Titulo varchar(200),ISBN varchar(30),CodigoEditorial int,Nombre varchar(100),Precio decimal(10,2),Stock int);
INSERT INTO @libros EXEC usp_listarLibro;
IF NOT EXISTS (SELECT 1 FROM @libros WHERE CodigoLibro='MIG0001' AND CodigoEditorial=1) THROW 51000,'Export SQL mapping mismatch',1;
BEGIN TRY
 UPDATE tb_libro SET Stock=-1 WHERE CodigoLibro='MIG0001';
 THROW 51000,'Constraint not enforced',1;
END TRY
BEGIN CATCH
 IF ERROR_NUMBER()<>547 THROW;
END CATCH;
SQL
echo 'CRAI_EVIDENCE T02_CONTAINER_MIGRATION=PASS'
echo 'CRAI_EVIDENCE T10_CONTAINER_EXPORT_SQL=PASS'
stage=T23_CONTAINER_OPERATIONAL
sqlcmd -d CRAI_MIGRATION_TEST < scripts/phase9/Upgrade-Operational.sql >"$temp/operational.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST < scripts/phase9/Upgrade-Operational.sql >>"$temp/operational.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST >"$temp/operation-check.log" 2>&1 <<'SQL'
IF (SELECT COUNT(*) FROM tb_venta_cabecera WHERE OperacionId IS NULL AND OperacionHuella IS NULL) <> 1 THROW 51000,'Legacy operation altered',1;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
UPDATE tb_venta_cabecera SET OperacionId='11111111-1111-1111-1111-111111111111',OperacionHuella=CONVERT(binary(32),0x01);
SQL
echo 'CRAI_EVIDENCE T23_CONTAINER_OPERATIONAL=PASS'
stage=T24_AUTH_CONTAINER
sqlcmd -d CRAI_MIGRATION_TEST < scripts/phase9/Upgrade-Authentication.sql >"$temp/auth.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST < scripts/phase9/Upgrade-Authentication.sql >>"$temp/auth.log" 2>&1
sqlcmd -d CRAI_MIGRATION_TEST -Q "IF (SELECT COUNT(*) FROM sys.tables WHERE name IN ('CraiAuthBucket','CraiLoginGrant'))<>2 THROW 51000,'Authentication schema absent',1;" >"$temp/auth-check.log" 2>&1
echo 'CRAI_EVIDENCE T24_AUTH_CONTAINER=PASS'
stage=T18_BACKUP_RESTORE
sqlcmd -d master >"$temp/backup.log" 2>&1 <<'SQL'
BACKUP DATABASE CRAI_MIGRATION_TEST TO DISK=N'/var/opt/mssql/data/crai-synthetic.bak' WITH COPY_ONLY, CHECKSUM, INIT;
RESTORE VERIFYONLY FROM DISK=N'/var/opt/mssql/data/crai-synthetic.bak' WITH CHECKSUM;
RESTORE DATABASE CRAI_RESTORE_TEST FROM DISK=N'/var/opt/mssql/data/crai-synthetic.bak' WITH CHECKSUM,
 MOVE N'CRAI_MIGRATION_TEST' TO N'/var/opt/mssql/data/CRAI_RESTORE_TEST.mdf',
 MOVE N'CRAI_MIGRATION_TEST_log' TO N'/var/opt/mssql/data/CRAI_RESTORE_TEST_log.ldf';
SQL
sqlcmd -d CRAI_MIGRATION_TEST -Q "UPDATE tb_libro SET Stock=7 WHERE CodigoLibro='MIG0001'" >"$temp/change.log" 2>&1
sqlcmd -d CRAI_RESTORE_TEST >"$temp/restore.log" 2>&1 <<'SQL'
DBCC CHECKDB WITH NO_INFOMSGS;
IF NOT EXISTS (SELECT 1 FROM tb_libro WHERE CodigoLibro='MIG0001' AND Stock=2 AND Precio=10) THROW 51000,'Restored book mismatch',1;
IF NOT EXISTS (SELECT 1 FROM tb_venta_detalle WHERE CodigoLibro='MIG0001' AND Cantidad=1 AND PrecioUnitario=10) THROW 51000,'Restored sale mismatch',1;
IF NOT EXISTS (SELECT 1 FROM tb_usuario WHERE NombreUsuario='migration_fixture' AND Clave='RESET_REQUIRED') THROW 51000,'Restored account mismatch',1;
IF (SELECT COUNT(*) FROM sys.check_constraints WHERE name LIKE 'CK_CRAI_%' AND is_not_trusted=0) <> 6 THROW 51000,'Restored constraints missing',1;
IF NOT EXISTS(SELECT 1 FROM tb_venta_cabecera WHERE OperacionId='11111111-1111-1111-1111-111111111111' AND OperacionHuella=CONVERT(binary(32),0x01)) THROW 51000,'Restored operation missing',1;
IF (SELECT COUNT(*) FROM sys.tables WHERE name IN ('CraiAuthBucket','CraiLoginGrant'))<>2 THROW 51000,'Restored auth schema absent',1;
IF NOT EXISTS(SELECT 1 FROM sys.indexes WHERE name='UX_CRAI_Operacion' AND is_unique=1 AND has_filter=1) THROW 51000,'Restored operation index missing',1;
IF NOT EXISTS (SELECT 1 FROM CRAI_MIGRATION_TEST.dbo.tb_libro WHERE CodigoLibro='MIG0001' AND Stock=7) THROW 51000,'Source changed unexpectedly',1;
SQL
echo 'CRAI_EVIDENCE T18_BACKUP_RESTORE=PASS'
echo 'CRAI_EVIDENCE CONTAINER_RESULT=PASS'
