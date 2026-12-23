using System;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;
using DAO_Implement;
using Dominio.Dominio.DTO;

public static class ConcurrentSaleCheck
{
    // Only invoked by the isolated runner after creating the synthetic dataset.
    public static int Main()
    {
        using (var gate = new Barrier(2))
        {
            Func<bool> attempt = delegate
            {
                if (!gate.SignalAndWait(TimeSpan.FromSeconds(15))) throw new TimeoutException();
                return new VentaDAO().RegistrarVenta(new List<CarritoDTO> {
                    new CarritoDTO { CodigoLibro = "F200002", Cantidad = 1, Precio = 15m }
                }, 15m, 1);
            };
            var first = Task.Factory.StartNew(attempt, TaskCreationOptions.LongRunning);
            var second = Task.Factory.StartNew(attempt, TaskCreationOptions.LongRunning);
            if (!Task.WaitAll(new Task[] { first, second }, TimeSpan.FromSeconds(45))) return 2;
            return first.Result != second.Result ? 0 : 1;
        }
    }
}
