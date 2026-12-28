using System;
using System.Data;
using System.Data.SqlClient;
using System.Security.Cryptography;
using System.Text;
using Dominio.Dominio;

namespace DAO_Implement
{
    // Shared database clock and bounded counters, not process memory.
    public sealed class OperationalAuthDAO
    {
        private static byte[] Hash(string scope, string value)
        {
            using (var sha = SHA256.Create()) return sha.ComputeHash(Encoding.UTF8.GetBytes(scope + ":" + (value ?? "")));
        }
        private static byte[] Account(string name) { return Hash("account", (name ?? "").Trim().ToUpperInvariant()); }
        private static byte[] Origin(string address) { return Hash("origin", address ?? "unknown"); }
        private static void Binary(SqlCommand cmd, string name, byte[] value) { cmd.Parameters.Add(name, SqlDbType.Binary, 32).Value = value; }
        private static void Lock(SqlConnection cn, SqlTransaction tx, string key)
        {
            using (var cmd = new SqlCommand("DECLARE @r int; EXEC @r=sys.sp_getapplock @Resource=@key,@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=5000; SELECT @r;", cn, tx))
            {
                cmd.Parameters.Add("@key", SqlDbType.NVarChar, 255).Value = key;
                if (Convert.ToInt32(cmd.ExecuteScalar()) < 0) throw new InvalidOperationException("Authentication state unavailable.");
            }
        }

        public bool TryAcquire(string name, string address)
        {
            using (var cn = new SqlConnection(ConexionDAO.cn))
            {
                cn.Open();
                using (var tx = cn.BeginTransaction())
                {
                    Lock(cn, tx, "CRAI:auth:throttle");
                    using (var cmd = new SqlCommand(@"
DECLARE @now datetime2=SYSUTCDATETIME(), @expires datetime2;
SET @expires=DATEADD(minute,15,@now);
DELETE FROM dbo.CraiAuthBucket WHERE Expires<=@now;
IF (SELECT COUNT(*) FROM dbo.CraiAuthBucket)>=4094
 OR EXISTS(SELECT 1 FROM dbo.CraiAuthBucket WHERE BucketKey=@account AND Attempts>=5)
 OR EXISTS(SELECT 1 FROM dbo.CraiAuthBucket WHERE BucketKey=@origin AND Attempts>=40)
 BEGIN SELECT CAST(0 AS bit); RETURN; END;
IF NOT EXISTS(SELECT 1 FROM dbo.CraiAuthBucket WHERE BucketKey=@account)
 INSERT dbo.CraiAuthBucket(BucketKey,Attempts,Expires) VALUES(@account,0,@expires);
IF NOT EXISTS(SELECT 1 FROM dbo.CraiAuthBucket WHERE BucketKey=@origin)
 INSERT dbo.CraiAuthBucket(BucketKey,Attempts,Expires) VALUES(@origin,0,@expires);
UPDATE dbo.CraiAuthBucket SET Attempts=Attempts+1 WHERE BucketKey IN (@account,@origin);
SELECT CAST(1 AS bit);", cn, tx))
                    {
                        Binary(cmd, "@account", Account(name)); Binary(cmd, "@origin", Origin(address));
                        bool allowed = Convert.ToBoolean(cmd.ExecuteScalar());
                        tx.Commit(); return allowed;
                    }
                }
            }
        }

        public void Success(string name)
        {
            using (var cn = new SqlConnection(ConexionDAO.cn))
            {
                cn.Open();
                using (var tx = cn.BeginTransaction())
                {
                    Lock(cn, tx, "CRAI:auth:throttle");
                    using (var cmd = new SqlCommand("DELETE FROM dbo.CraiAuthBucket WHERE BucketKey=@account", cn, tx))
                    { Binary(cmd, "@account", Account(name)); cmd.ExecuteNonQuery(); }
                    tx.Commit();
                }
            }
        }

        public string IssueGrant(Usuario user, string sessionId)
        {
            byte[] bytes = new byte[32];
            using (var rng = RandomNumberGenerator.Create()) rng.GetBytes(bytes);
            string token = Convert.ToBase64String(bytes).Replace('+','-').Replace('/','_').TrimEnd('=');
            using (var cn = new SqlConnection(ConexionDAO.cn))
            {
                cn.Open();
                using (var tx = cn.BeginTransaction())
                {
                    Lock(cn, tx, "CRAI:auth:grant");
                    using (var cmd = new SqlCommand(@"
DELETE FROM dbo.CraiLoginGrant WHERE Expires<=SYSUTCDATETIME();
IF (SELECT COUNT(*) FROM dbo.CraiLoginGrant)>=4096 THROW 51001,'Authentication handoff unavailable',1;
INSERT dbo.CraiLoginGrant(TokenHash,SessionHash,UserId,LoginName,RoleName,SecurityStamp,Expires)
VALUES(@token,@session,@user,@login,@role,@stamp,DATEADD(minute,2,SYSUTCDATETIME()));", cn, tx))
                    {
                        Binary(cmd, "@token", Hash("grant", token)); Binary(cmd, "@session", Hash("session",sessionId));
                        cmd.Parameters.Add("@user",SqlDbType.Int).Value=user.IdUsuario;
                        cmd.Parameters.Add("@login",SqlDbType.VarChar,50).Value=user.NombreUsuario;
                        cmd.Parameters.Add("@role",SqlDbType.VarChar,100).Value=user.Rol.Nombre;
                        cmd.Parameters.Add("@stamp",SqlDbType.VarChar,100).Value=user.SecurityStamp;
                        cmd.ExecuteNonQuery();
                    }
                    tx.Commit();
                }
            }
            return token;
        }
        public Usuario ConsumeGrant(string token, string sessionId)
        {
            if (string.IsNullOrEmpty(token) || token.Length != 43 || string.IsNullOrEmpty(sessionId)) return null;
            using (var cn = new SqlConnection(ConexionDAO.cn))
            using (var cmd = new SqlCommand(@"DELETE FROM dbo.CraiLoginGrant
OUTPUT DELETED.UserId,DELETED.LoginName,DELETED.RoleName,DELETED.SecurityStamp
WHERE TokenHash=@token AND SessionHash=@session AND Expires>SYSUTCDATETIME();",cn))
            {
                Binary(cmd,"@token",Hash("grant",token)); Binary(cmd,"@session",Hash("session",sessionId));
                cn.Open();
                using(var r=cmd.ExecuteReader())
                {
                    if(!r.Read())return null;
                    return new Usuario {IdUsuario=r.GetInt32(0), NombreUsuario=r.GetString(1), Rol=new Rol{Nombre=r.GetString(2)}, SecurityStamp=r.GetString(3)};
                }
            }
        }
    }
}
