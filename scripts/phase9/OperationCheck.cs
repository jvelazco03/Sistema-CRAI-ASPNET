using System;
using System.Collections.Generic;
using DAO_Implement;
using Dominio.Dominio.DTO;

public static class OperationCheck
{
    public static int Main(string[] args)
    {
        if (args.Length != 3) return 2;
        var result = new VentaDAO().RegistrarVenta(new List<CarritoDTO> {
            new CarritoDTO { CodigoLibro = "OPS0001", Cantidad = int.Parse(args[2]) }
        }, int.Parse(args[1]), Guid.Parse(args[0]));
        return result ? 0 : 1;
    }
}
