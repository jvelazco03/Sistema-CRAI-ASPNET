using Dominio.Dominio.DTO;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Globalization;

namespace DAO_Implement
{
    public class VentaDAO
    {
        // Compatibility overload for existing callers; the total is never trusted.
        public bool RegistrarVenta(List<CarritoDTO> lineasCarrito, decimal totalVenta, int idUsuario)
        {
            return RegistrarVenta(lineasCarrito, idUsuario);
        }

        public bool RegistrarVenta(List<CarritoDTO> lineasCarrito, int idUsuario)
        {
            return RegistrarVenta(lineasCarrito, idUsuario, Guid.NewGuid());
        }

        public bool ExisteOperacion(int idUsuario, Guid operacionId)
        {
            using (var cn = new SqlConnection(ConexionDAO.cn))
            using (var cmd = new SqlCommand("SELECT 1 FROM dbo.tb_venta_cabecera WHERE IdUsuario=@user AND OperacionId=@op", cn))
            {
                cmd.Parameters.Add("@user", SqlDbType.Int).Value = idUsuario;
                cmd.Parameters.Add("@op", SqlDbType.UniqueIdentifier).Value = operacionId;
                cn.Open();
                return cmd.ExecuteScalar() != null;
            }
        }

        public bool RegistrarVenta(List<CarritoDTO> lineasCarrito, int idUsuario, Guid operacionId)
        {
            if (operacionId == Guid.Empty) return false;
            if (idUsuario <= 0 || lineasCarrito == null || lineasCarrito.Count == 0 ||
                lineasCarrito.Any(i => i == null || !Dominio.Dominio.CartRules.ValidRequest(i.CodigoLibro, i.Cantidad))) return false;
            var lines = lineasCarrito.GroupBy(x => x.CodigoLibro, StringComparer.OrdinalIgnoreCase)
                .Select(g => new { Codigo = g.Key, Cantidad = g.Sum(x => (long)x.Cantidad) })
                .OrderBy(x => x.Codigo, StringComparer.OrdinalIgnoreCase).ToList();
            if (lines.Any(x => x.Cantidad > Dominio.Dominio.CartRules.MaxQuantity)) return false;
            byte[] hash;
            using (var sha = SHA256.Create())
            {
                var canonical = string.Concat(lines.Select(x => x.Codigo.Length.ToString(CultureInfo.InvariantCulture) + ":" +
                    x.Codigo.ToUpperInvariant() + ":" + x.Cantidad.ToString(CultureInfo.InvariantCulture) + ";"));
                hash = sha.ComputeHash(Encoding.UTF8.GetBytes(canonical));
            }
            using (var cn = new SqlConnection(ConexionDAO.cn))
            {
                cn.Open();
                // Required connection options for DML on the filtered index.
                using (var settings = new SqlCommand("SET ANSI_NULLS ON; SET ANSI_PADDING ON; SET ANSI_WARNINGS ON; SET ARITHABORT ON; SET CONCAT_NULL_YIELDS_NULL ON; SET QUOTED_IDENTIFIER ON; SET NUMERIC_ROUNDABORT OFF;", cn))
                    settings.ExecuteNonQuery();
                using (var tx = cn.BeginTransaction())
                {
                    try
                    {
                        // Serialize retries across processes using the transaction-owned SQL lock.
                        using (var lockCmd = new SqlCommand("DECLARE @r int; EXEC @r=sys.sp_getapplock @Resource=@key,@LockMode='Exclusive',@LockOwner='Transaction',@LockTimeout=15000; SELECT @r;", cn, tx))
                        {
                            lockCmd.Parameters.Add("@key", SqlDbType.NVarChar, 255).Value =
                                "CRAI:reserve:" + idUsuario.ToString(CultureInfo.InvariantCulture) + ":" + operacionId.ToString("N");
                            if (Convert.ToInt32(lockCmd.ExecuteScalar()) < 0) { tx.Rollback(); return false; }
                        }
                        using (var prior = new SqlCommand("SELECT OperacionHuella FROM dbo.tb_venta_cabecera WHERE IdUsuario=@user AND OperacionId=@op", cn, tx))
                        {
                            prior.Parameters.Add("@user", SqlDbType.Int).Value = idUsuario;
                            prior.Parameters.Add("@op", SqlDbType.UniqueIdentifier).Value = operacionId;
                            var existing = prior.ExecuteScalar() as byte[];
                            if (existing != null)
                            {
                                if (!existing.SequenceEqual(hash)) { tx.Rollback(); return false; }
                                tx.Commit(); return true;
                            }
                        }
                        var details = new List<CarritoDTO>();
                        decimal total = 0;
                        foreach (var line in lines)
                        {
                            using (var cmd = new SqlCommand("UPDATE tb_libro SET Stock=Stock-@qty OUTPUT INSERTED.Precio WHERE CodigoLibro=@code AND Stock>=@qty AND Precio>=0;", cn, tx))
                            {
                                cmd.Parameters.Add("@qty", SqlDbType.Int).Value = (int)line.Cantidad;
                                cmd.Parameters.Add("@code", SqlDbType.VarChar, 7).Value = line.Codigo;
                                var value = cmd.ExecuteScalar();
                                if (value == null || value == DBNull.Value) { tx.Rollback(); return false; }
                                var price = Convert.ToDecimal(value);
                                total += price * line.Cantidad;
                                details.Add(new CarritoDTO { CodigoLibro=line.Codigo, Cantidad=(int)line.Cantidad, Precio=price });
                            }
                        }
                        if (total > 99999999.99m) { tx.Rollback(); return false; }
                        int sale;
                        using (var cmd = new SqlCommand("INSERT INTO tb_venta_cabecera (Fecha,IdUsuario,Total,OperacionId,OperacionHuella) VALUES (GETDATE(),@user,@total,@op,@hash); SELECT SCOPE_IDENTITY();", cn, tx))
                        {
                            cmd.Parameters.Add("@user", SqlDbType.Int).Value=idUsuario;
                            cmd.Parameters.Add("@op", SqlDbType.UniqueIdentifier).Value=operacionId;
                            cmd.Parameters.Add("@hash", SqlDbType.Binary, 32).Value=hash;
                            var amount=cmd.Parameters.Add("@total",SqlDbType.Decimal); amount.Precision=10; amount.Scale=2; amount.Value=total;
                            sale=Convert.ToInt32(cmd.ExecuteScalar());
                        }
                        foreach(var line in details)
                        {
                            using(var cmd=new SqlCommand("INSERT INTO tb_venta_detalle(IdVenta,CodigoLibro,Cantidad,PrecioUnitario) VALUES(@id,@code,@qty,@price);",cn,tx))
                            {
                                cmd.Parameters.Add("@id",SqlDbType.Int).Value=sale;
                                cmd.Parameters.Add("@code",SqlDbType.VarChar,7).Value=line.CodigoLibro;
                                cmd.Parameters.Add("@qty",SqlDbType.Int).Value=line.Cantidad;
                                var price=cmd.Parameters.Add("@price",SqlDbType.Decimal); price.Precision=10; price.Scale=2; price.Value=line.Precio;
                                if(cmd.ExecuteNonQuery()!=1) throw new InvalidOperationException("No se pudo registrar detalle.");
                            }
                        }
                        tx.Commit(); return true;
                    }
                    catch
                    {
                        try { tx.Rollback(); } catch (InvalidOperationException) { }
                        catch (SqlException) { }
                        throw;
                    }
                }
            }
        }
    }
}
