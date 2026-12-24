using System;

namespace Dominio.Dominio
{
    public static class LibroRules
    {
        public static bool IsValid(Libro x)
        {
            return x != null && !string.IsNullOrWhiteSpace(x.CodigoLibro) && x.CodigoLibro.Length <= 7 &&
                !string.IsNullOrWhiteSpace(x.Titulo) && x.Titulo.Length <= 100 &&
                !string.IsNullOrWhiteSpace(x.ISBN) && x.ISBN.Length <= 50 &&
                x.CodigoEditorial > 0 && x.Precio >= 0 && x.Precio <= 99999999.99m && decimal.Round(x.Precio, 2) == x.Precio && x.Stock >= 0;
        }
    }
}
