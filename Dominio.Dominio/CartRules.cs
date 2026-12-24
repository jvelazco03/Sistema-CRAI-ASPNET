using System;
using System.Collections.Generic;
using System.Linq;
using Dominio.Dominio.DTO;

namespace Dominio.Dominio
{
    public enum CartAddResult { Added, Invalid, NotFound }

    // Pure domain rules: no MVC, session, SQL or client-supplied price.
    public static class CartRules
    {
        public const int MaxQuantity = 10000;
        public static bool ValidRequest(string code, int quantity)
        {
            return !string.IsNullOrWhiteSpace(code) && code.Length <= 7 &&
                quantity > 0 && quantity <= MaxQuantity;
        }

        public static CartAddResult Add(List<CarritoDTO> cart, Libro book, int quantity)
        {
            if (quantity <= 0 || quantity > MaxQuantity) return CartAddResult.Invalid;
            if (book == null || book.Precio < 0) return CartAddResult.NotFound;
            var line = cart.FirstOrDefault(x => string.Equals(x.CodigoLibro, book.CodigoLibro, StringComparison.OrdinalIgnoreCase));
            long total = quantity + (line == null ? 0L : line.Cantidad);
            if (total > book.Stock || total > MaxQuantity) return CartAddResult.Invalid;
            if (line == null)
                cart.Add(new CarritoDTO { CodigoLibro = book.CodigoLibro, Titulo = book.Titulo, Precio = book.Precio, Cantidad = quantity });
            else { line.Cantidad = (int)total; line.Precio = book.Precio; }
            return CartAddResult.Added;
        }
    }
}
