using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Reflection;
using DAO_Implement;
using Dominio.Dominio.DTO;

public static class OperationCheck
{
    public static int Main(string[] args)
    {
        if (args.Length == 4 && args[0] == "race")
        {
            var executable = Assembly.GetExecutingAssembly().Location;
            var arguments = Guid.Parse(args[1]).ToString() + " " + int.Parse(args[2]) + " " + int.Parse(args[3]);
            using (var first = Process.Start(new ProcessStartInfo(executable, arguments) { UseShellExecute=false, CreateNoWindow=true }))
            using (var second = Process.Start(new ProcessStartInfo(executable, arguments) { UseShellExecute=false, CreateNoWindow=true }))
            {
                try
                {
                    if (!first.WaitForExit(45000) || !second.WaitForExit(45000)) return 3;
                    return first.ExitCode == 0 && second.ExitCode == 0 ? 0 : 4;
                }
                finally
                {
                    if (!first.HasExited) first.Kill();
                    if (!second.HasExited) second.Kill();
                }
            }
        }
        if (args.Length != 3) return 2;
        var result = new VentaDAO().RegistrarVenta(new List<CarritoDTO> {
            new CarritoDTO { CodigoLibro = "OPS0001", Cantidad = int.Parse(args[2]) }
        }, int.Parse(args[1]), Guid.Parse(args[0]));
        return result ? 0 : 1;
    }
}
