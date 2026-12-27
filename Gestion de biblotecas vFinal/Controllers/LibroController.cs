using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using DAO_Implement;
using Gestion_de_biblotecas_vFinal;
using Dominio.Dominio;
using Gestion_de_Biblioteca.Models;
using Gestion_de_Biblioteca.Services;

namespace Gestion_de_Biblioteca.Controllers
{
    [Authorize]
    public class LibroController : Controller
    {
        private readonly LibroDAO _libro = new LibroDAO();
        private readonly EditorialDAO _editorial = new EditorialDAO();
        public ActionResult Index(string searchString, int page = 1)
        {
            int pageSize = 5;
            if (page < 1 || page > 100000) return new HttpStatusCodeResult(400);
            int totalRegistros = _libro.ContarLibros(searchString);
            var libros = _libro.ListarLibrosPaginado(searchString, page, pageSize);

            // Mapeo a DTO (Data Transfer Object)
            var librosDTO = libros.Select(l => new Dominio.Dominio.DTO.LibroDTO
            {
                CodigoLibro = l.CodigoLibro,
                Titulo = l.Titulo,
                ISBN = l.ISBN,
                Editorial = l.Editorial,
                Precio = l.Precio,
                Stock = l.Stock
            }).ToList();

            var model = new LibroPaginadoViewModel
            {
                Libros = librosDTO,
                PaginaActual = page,
                TotalRegistros = totalRegistros,
                TotalPaginas = (int)Math.Ceiling((double)totalRegistros / pageSize),
                SearchString = searchString
            };

            return View(model);
        }

        [HttpGet, CraiAdmin]
        public ActionResult Crear()
        {
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = FlashMessage.Error("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
            return View();
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Crear(Libro reg)
        {
            ModelState.Remove("Editorial"); // Derived from the selected editorial ID.
            if (!LibroRules.IsValid(reg) || !ModelState.IsValid) return new HttpStatusCodeResult(400);
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = FlashMessage.Error("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            int resultado = _libro.Insertar(reg);

            if (resultado == -1)
            {
                TempData["AlertMessage"] = FlashMessage.Error("El codigo de libro ya existe");
                ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
                return View(reg);
            }
            if (resultado == 0)
            {
                TempData["AlertMessage"] = FlashMessage.Error("No se pudo registrar el producto");
                ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
                return View(reg);
               
            }
            
            TempData["AlertMessage"] = FlashMessage.Success("Libro registrado correctamente");
            return RedirectToAction("Index");

        }

        public ActionResult Detalle(String id)
        {
            return View(_libro.Find(id));
        }

        [HttpGet, CraiAdmin]
        public ActionResult Editar(String id)
        {
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = FlashMessage.Error("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
            return View(_libro.Find(id));
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Editar(Libro reg)
        {
            ModelState.Remove("Editorial"); // Derived from the selected editorial ID.
            if (!LibroRules.IsValid(reg) || !ModelState.IsValid) return new HttpStatusCodeResult(400);
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = FlashMessage.Error("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            int resultado = _libro.Actualizar(reg);

            if (resultado == 0)
            {
                TempData["AlertMessage"] = FlashMessage.Error("No se pudo actualizar el producto");
                ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
                return View(reg);

            }

            TempData["AlertMessage"] = FlashMessage.Success("Libro registrado correctamente");
            return RedirectToAction("Index");
        }

        [HttpGet, CraiAdmin]
        public ActionResult Eliminar(String id)
        {
            if (id == null)
            {
                return new HttpStatusCodeResult(HttpStatusCode.BadRequest);
            }

            // Seguridad de Rol: Solo Admin
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = FlashMessage.Error("No tienes permisos de Administrador para eliminar libros.");
                return RedirectToAction("Index");
            }

            Libro libro = _libro.Find(id);

            if (libro == null)
            {
                return HttpNotFound();
            }
            return View(libro);
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken, ActionName("Eliminar")]
        public ActionResult EliminarC(String id)
        {
            // Seguridad de Rol: Solo Admin
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = FlashMessage.Error("No tienes permisos de Administrador para eliminar libros.");
                return RedirectToAction("Index");
            }

            try 
            {
                bool resultado = _libro.Eliminar(id);

                if (resultado)
                {
                    TempData["AlertMessage"] = FlashMessage.Success("Libro eliminado correctamente");
                    return RedirectToAction("Index");
                }
                
                TempData["AlertMessage"] = FlashMessage.Error("No se encontró el libro a eliminar.");
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                if (ex.Message.Contains("REFERENCE") || ex.Message.Contains("FK_")) 
                {
                    TempData["AlertMessage"] = FlashMessage.Error("No se puede eliminar el libro porque tiene un Registro de Circulación (Ventas/Reservas) asociado en el sistema.");
                } 
                else 
                {
                    TempData["AlertMessage"] = FlashMessage.Error("No se pudo eliminar el libro.");
                }
                return RedirectToAction("Index");
            }
        }


        [HttpGet, CraiAdmin]
        public ActionResult Importar()
        {
            return View();
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Importar(HttpPostedFileBase archivoExcel)
        {
            if (archivoExcel == null || archivoExcel.ContentLength <= 0 || archivoExcel.ContentLength > 2 * 1024 * 1024 ||
                !string.Equals(System.IO.Path.GetExtension(archivoExcel.FileName), ".xlsx", StringComparison.OrdinalIgnoreCase))
                return new HttpStatusCodeResult(400);
            try
            {
                List<Libro> candidates;
                if (!ExcelCatalog.TryRead(archivoExcel.InputStream,
                    () => _editorial.GetList(new Editorial()).Select(x => x.CodigoEditorial), out candidates))
                    return new HttpStatusCodeResult(400);
                int imported = _libro.InsertarLote(candidates);
                TempData["mensaje"] = $"Importación: {imported} OK, lote confirmado.";
            }
            catch (Exception)
            {
                System.Diagnostics.Trace.TraceError("CRAI import failed");
                return new HttpStatusCodeResult(400, "No se pudo completar la importacion");
            }
            return RedirectToAction("Index");
        }

        [HttpGet, CraiAdmin]
        public ActionResult Exportar()
        {
            var libros = _libro.GetList(new Libro());

            return File(ExcelCatalog.Write(libros), "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "Libros.xlsx");
        }


    }
}