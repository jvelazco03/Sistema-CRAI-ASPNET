using Dominio.Dominio.DTO;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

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
            if (idUsuario <= 0 || lineasCarrito == null || lineasCarrito.Count == 0 ||
                lineasCarrito.Any(i => i == null || !Dominio.Dominio.CartRules.ValidRequest(i.CodigoLibro, i.Cantidad))) return false;
            var lines = lineasCarrito.GroupBy(x => x.CodigoLibro, StringComparer.OrdinalIgnoreCase)
                .Select(g => new { Codigo = g.Key, Cantidad = g.Sum(x => (long)x.Cantidad) })
                .OrderBy(x => x.Codigo, StringComparer.OrdinalIgnoreCase).ToList();
            if (lines.Any(x => x.Cantidad > Dominio.Dominio.CartRules.MaxQuantity)) return false;
            using (var cn = new SqlConnection(ConexionDAO.cn))
            {
                cn.Open();
                using (var tx = cn.BeginTransaction())
                {
                    try
                    {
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
                        using (var cmd = new SqlCommand("INSERT INTO tb_venta_cabecera (Fecha,IdUsuario,Total) VALUES (GETDATE(),@user,@total); SELECT SCOPE_IDENTITY();", cn, tx))
                        {
                            cmd.Parameters.Add("@user", SqlDbType.Int).Value=idUsuario;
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
