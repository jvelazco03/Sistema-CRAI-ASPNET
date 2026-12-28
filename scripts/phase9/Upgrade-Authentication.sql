-- Repeatable additive migration; execute only against reviewed backup or disposable fixture.
SET XACT_ABORT ON;
BEGIN TRY
 BEGIN TRANSACTION;
 IF OBJECT_ID('dbo.CraiAuthBucket','U') IS NULL
 CREATE TABLE dbo.CraiAuthBucket(
  BucketKey binary(32) NOT NULL PRIMARY KEY, Attempts int NOT NULL CHECK(Attempts BETWEEN 0 AND 40),
  Expires datetime2 NOT NULL);
 IF OBJECT_ID('dbo.CraiLoginGrant','U') IS NULL
 CREATE TABLE dbo.CraiLoginGrant(
  TokenHash binary(32) NOT NULL PRIMARY KEY, SessionHash binary(32) NOT NULL, UserId int NOT NULL,
  LoginName varchar(50) NOT NULL, RoleName varchar(100) NOT NULL, SecurityStamp varchar(100) NOT NULL, Expires datetime2 NOT NULL);
 COMMIT;
END TRY
BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
