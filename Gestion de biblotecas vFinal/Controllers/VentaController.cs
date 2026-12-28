using DAO_Implement;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using Dominio.Dominio;
using Dominio.Dominio.DTO;
using Gestion_de_Biblioteca.Models;

namespace Gestion_de_biblotecas_vFinal.Controllers
{
    [Authorize]
    public class VentaController : Controller
    {
        /// <summary>
        /// Muestra la interfaz principal del carrito de compras.
        /// Transita los DTOs cacheados hacia el modelo visual VentaViewModel.
        /// </summary>
        /// <returns>Vista renderizada del carrito</returns>
        [HttpGet]
        public ActionResult VerCarrito()
        {
            var modeloVenta = new VentaViewModel();
            
            // Si la sesión del carrito ya existe, la cargamos en el modelo
            if (Session["Carrito"] != null)
            {
                modeloVenta.LineasCarrito = (List<CarritoDTO>)Session["Carrito"];
            }

            if (modeloVenta.LineasCarrito.Any())
            {
                if (!(Session["OperacionReserva"] is Guid)) Session["OperacionReserva"] = Guid.NewGuid();
                modeloVenta.OperacionId = (Guid)Session["OperacionReserva"];
            }
            return View(modeloVenta);
        }

        /// <summary>
        /// Analiza e incorpora un producto a la memoria temporal (Session).
        /// Si el libro ya existe en el carrito, se amalgaman las cantidades.
        /// </summary>
        /// <param name="codigo">ID primario del libro</param>
        /// <param name="titulo">Nombre literario del libro</param>
        /// <param name="precio">Costo unitario extraído de BDD</param>
        /// <param name="cantidad">Ejemplares a sustraer</param>
        /// <returns>Refresco de la pantalla de carrito</returns>
        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult AgregarCarrito(string codigo, int cantidad)
        {
            if (!ModelState.IsValid || !CartRules.ValidRequest(codigo, cantidad))
                return new HttpStatusCodeResult(400);
            var book = new LibroDAO().Find(codigo);
            var carrito = Session["Carrito"] as List<CarritoDTO> ?? new List<CarritoDTO>();
            var result = CartRules.Add(carrito, book, cantidad);
            if (result == CartAddResult.NotFound) return HttpNotFound();
            if (result != CartAddResult.Added) return new HttpStatusCodeResult(400);
            Session["Carrito"] = carrito;
            Session["OperacionReserva"] = Guid.NewGuid();
            return RedirectToAction("VerCarrito");
        }

        /// <summary>
        /// Punto de anclaje de legacy. Redirige el tráfico genérico al carrito.
        /// </summary>
        /// <returns>Redirección (302)</returns>
        public ActionResult Index()
        {
            return RedirectToAction("VerCarrito");
        }

        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult QuitarCarrito(string codigo)
        {
            if (Session["Carrito"] != null)
            {
                var carrito = (List<CarritoDTO>)Session["Carrito"];
                var item = carrito.FirstOrDefault(x => x.CodigoLibro == codigo);
                if (item != null)
                {
                    carrito.Remove(item);
                    Session["Carrito"] = carrito;
                    Session["OperacionReserva"] = Guid.NewGuid();
                    TempData["AlertMessage"] = FlashMessage.Info("Material retirado de la bandeja");
                }
            }
            return RedirectToAction("VerCarrito");
        }

        /// <summary>
        /// Orquesta el "Checkout" validando los tokens y variables de sesión.
        /// Invoca a VentaDAO de forma segura para garantizar la transacción ACID de la compra.
        /// Vacia la cesta en caso de éxito.
        /// </summary>
        /// <returns>Redirección asertiva basada en el Commit o Rollback SQL</returns>
        [HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult ProcesarVenta(Guid? operacionId)
        {
            try
            {
                if (!ModelState.IsValid || !operacionId.HasValue || operacionId.Value == Guid.Empty)
                    return new HttpStatusCodeResult(400);
                if (Session["IdUsuario"] == null) return RedirectToAction("Login", "Usuario");
                int idUsuario = Convert.ToInt32(Session["IdUsuario"]);
                var dao = new VentaDAO();
                var current = Session["OperacionReserva"] as Guid?;
                var listaCarrito = Session["Carrito"] as List<CarritoDTO>;
                // Replaying a committed revision must never consume a newer cart.
                if (current != operacionId)
                {
                    if (!dao.ExisteOperacion(idUsuario, operacionId.Value)) return new HttpStatusCodeResult(409);
                    TempData["AlertMessage"] = FlashMessage.Success("La reserva ya fue registrada.");
                    return RedirectToAction("Index", "Libro");
                }
                if (listaCarrito == null || listaCarrito.Count == 0) return new HttpStatusCodeResult(409);
                bool exito = dao.RegistrarVenta(listaCarrito, idUsuario, operacionId.Value);

                if (exito)
                {
                    // Fase final manual: Vaciamos el Carrito global
                    Session["Carrito"] = null;
                    Session.Remove("OperacionReserva");

                    // Alerta nativa de éxito y ruta al Catálogo
                    TempData["AlertMessage"] = FlashMessage.Success("¡Venta registrada con éxito!");
                    return RedirectToAction("Index", "Libro");
                }
                else
                {
                    TempData["AlertMessage"] = FlashMessage.Error("No se pudo registrar la venta. Revise el carrito.");
                    return RedirectToAction("VerCarrito");
                }
            }
            catch (Exception)
            {
                // Mostrando captura estricta del Transaction.Rollback() a la vista sin romperla
                TempData["AlertMessage"] = FlashMessage.Error("No se pudo procesar la venta.");
                return RedirectToAction("VerCarrito");
            }
        }
    }
}