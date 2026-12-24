using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Xml;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;
using ClosedXML.Excel;
using DAO_Implement;
using Gestion_de_biblotecas_vFinal;
using Dominio.Dominio;
using Gestion_de_Biblioteca.Models;

namespace Gestion_de_Biblioteca.Controllers
{
    [Authorize]
    public class LibroController : Controller
    {
        private static LibroDAO _libro = new LibroDAO();
        private static EditorialDAO _editorial = new EditorialDAO();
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
                TempData["AlertMessage"] = Alert.SweetAlertError("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
            return View();
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Crear(Libro reg)
        {
            ModelState.Remove("Editorial"); // Derived from the selected editorial ID.
            if (!ValidBook(reg) || !ModelState.IsValid) return new HttpStatusCodeResult(400);
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            int resultado = _libro.Insertar(reg);

            if (resultado == -1)
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("El codigo de libro ya existe");
                ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
                return View(reg);
            }
            if (resultado == 0)
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("No se pudo registrar el producto");
                ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
                return View(reg);
               
            }
            
            TempData["AlertMessage"] = Alert.SweetAlertSuccess("Libro registrado correctamente");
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
                TempData["AlertMessage"] = Alert.SweetAlertError("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
            return View(_libro.Find(id));
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Editar(Libro reg)
        {
            ModelState.Remove("Editorial"); // Derived from the selected editorial ID.
            if (!ValidBook(reg) || !ModelState.IsValid) return new HttpStatusCodeResult(400);
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("Acceso denegado. Se requieren permisos de Administrador.");
                return RedirectToAction("Index");
            }

            int resultado = _libro.Actualizar(reg);

            if (resultado == 0)
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("No se pudo actualizar el producto");
                ViewBag.editorial = new SelectList(_editorial.GetList(new Editorial()), "CodigoEditorial", "Nombre");
                return View(reg);

            }

            TempData["AlertMessage"] = Alert.SweetAlertSuccess("Libro registrado correctamente");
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
                TempData["AlertMessage"] = Alert.SweetAlertError("No tienes permisos de Administrador para eliminar libros.");
                return RedirectToAction("Index");
            }

            Libro libro = _libro.Find(id);

            if (libro == null)
            {
                return HttpNotFound();
            }
            return View(_libro.Find(id));
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken, ActionName("Eliminar")]
        public ActionResult EliminarC(String id)
        {
            // Seguridad de Rol: Solo Admin
            if (Session["Rol"] == null || Session["Rol"].ToString() != "Admin")
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("No tienes permisos de Administrador para eliminar libros.");
                return RedirectToAction("Index");
            }

            try 
            {
                bool resultado = _libro.Eliminar(id);

                if (resultado)
                {
                    TempData["AlertMessage"] = Alert.SweetAlertSuccess("Libro eliminado correctamente");
                    return RedirectToAction("Index");
                }
                
                TempData["AlertMessage"] = Alert.SweetAlertError("No se encontró el libro a eliminar.");
                return RedirectToAction("Index");
            }
            catch (Exception ex)
            {
                if (ex.Message.Contains("REFERENCE") || ex.Message.Contains("FK_")) 
                {
                    TempData["AlertMessage"] = Alert.SweetAlertError("No se puede eliminar el libro porque tiene un Registro de Circulación (Ventas/Reservas) asociado en el sistema.");
                } 
                else 
                {
                    TempData["AlertMessage"] = Alert.SweetAlertError("No se pudo eliminar el libro.");
                }
                return RedirectToAction("Index");
            }
        }


        [HttpGet, CraiAdmin]
        public ActionResult Importar()
        {
            return View();
        }

        private static bool ValidBook(Libro x)
        {
            return x != null && !string.IsNullOrWhiteSpace(x.CodigoLibro) && x.CodigoLibro.Length <= 7 &&
                !string.IsNullOrWhiteSpace(x.Titulo) && x.Titulo.Length <= 100 &&
                !string.IsNullOrWhiteSpace(x.ISBN) && x.ISBN.Length <= 50 &&
                x.CodigoEditorial > 0 && x.Precio >= 0 && x.Precio <= 99999999.99m && decimal.Round(x.Precio, 2) == x.Precio && x.Stock >= 0;
        }

        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Importar(HttpPostedFileBase archivoExcel)
        {
            if (archivoExcel == null || archivoExcel.ContentLength <= 0 || archivoExcel.ContentLength > 2 * 1024 * 1024 ||
                !string.Equals(System.IO.Path.GetExtension(archivoExcel.FileName), ".xlsx", StringComparison.OrdinalIgnoreCase))
                return new HttpStatusCodeResult(400);
            try
            {
                // Bound the expanded package before ClosedXML parses it.
                using (var archive = new ZipArchive(archivoExcel.InputStream, ZipArchiveMode.Read, true))
                {
                    if (archive.Entries.Count > 256 || archive.Entries.Sum(e => e.Length) > 16L * 1024 * 1024)
                        return new HttpStatusCodeResult(400);
                    var paths = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                    long expanded = 0;
                    var buffer = new byte[8192];
                    foreach (var entry in archive.Entries)
                    {
                        string name = entry.FullName.Replace('\\', '/');
                        if (name.StartsWith("/") || name.Contains(":") || name.Split('/').Contains("..") ||
                            !paths.Add(name) || name.StartsWith("xl/externalLinks/", StringComparison.OrdinalIgnoreCase) ||
                            name.StartsWith("xl/embeddings/", StringComparison.OrdinalIgnoreCase) ||
                            name.EndsWith("vbaProject.bin", StringComparison.OrdinalIgnoreCase))
                            return new HttpStatusCodeResult(400);
                        using (var input = entry.Open())
                        {
                            int read; long entryBytes = 0;
                            while ((read = input.Read(buffer, 0, buffer.Length)) > 0)
                            {
                                expanded += read; entryBytes += read;
                                if (expanded > 16L * 1024 * 1024) return new HttpStatusCodeResult(400);
                            }
                            if (entryBytes != entry.Length) return new HttpStatusCodeResult(400);
                        }
                        if (name.EndsWith(".rels", StringComparison.OrdinalIgnoreCase))
                        {
                            using (var input = entry.Open())
                            using (var xml = XmlReader.Create(input, new XmlReaderSettings { DtdProcessing = DtdProcessing.Prohibit, XmlResolver = null, MaxCharactersInDocument = 16L * 1024 * 1024 }))
                                while (xml.Read()) if (xml.NodeType == XmlNodeType.Element && string.Equals(xml.GetAttribute("TargetMode"), "External", StringComparison.OrdinalIgnoreCase))
                                    return new HttpStatusCodeResult(400);
                        }
                    }
                }
                archivoExcel.InputStream.Position = 0;
                var candidates = new List<Libro>();
                var codes = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                var allowed = new HashSet<int>(_editorial.GetList(new Editorial()).Select(x => x.CodigoEditorial));
                using (var workbook = new XLWorkbook(archivoExcel.InputStream))
                {
                    if (workbook.Worksheets.Count != 1) return new HttpStatusCodeResult(400);
                    var sheet = workbook.Worksheet(1);
                    if (sheet.LastColumnUsed() == null || sheet.LastColumnUsed().ColumnNumber() != 6) return new HttpStatusCodeResult(400);
                    var headers = new[] { "CodigoLibro", "Titulo", "ISBN", "CodigoEditorial", "Precio", "Stock" };
                    for (int col = 1; col <= headers.Length; col++)
                        if (sheet.Cell(1, col).HasFormula || sheet.Cell(1, col).GetString() != headers[col - 1])
                            return new HttpStatusCodeResult(400);
                    var last = sheet.LastRowUsed();
                    if (last == null || last.RowNumber() > 501) return new HttpStatusCodeResult(400);
                    for (int row = 2; row <= last.RowNumber(); row++)
                    {
                        for (int col = 1; col <= 6; col++)
                            if (sheet.Cell(row, col).HasFormula) return new HttpStatusCodeResult(400);
                        decimal editorialValue, stockValue, price;
                        if (!sheet.Cell(row,4).TryGetValue<decimal>(out editorialValue) ||
                            !sheet.Cell(row,5).TryGetValue<decimal>(out price) ||
                            !sheet.Cell(row,6).TryGetValue<decimal>(out stockValue) ||
                            editorialValue != decimal.Truncate(editorialValue) || editorialValue <= 0 || editorialValue > int.MaxValue ||
                            stockValue != decimal.Truncate(stockValue) || stockValue < 0 || stockValue > int.MaxValue)
                            return new HttpStatusCodeResult(400);
                        int editorial = (int)editorialValue, stock = (int)stockValue;
                        var item = new Libro { CodigoLibro = sheet.Cell(row,1).GetString().Trim(),
                            Titulo = sheet.Cell(row,2).GetString().Trim(), ISBN = sheet.Cell(row,3).GetString().Trim(),
                            CodigoEditorial = editorial, Precio = price, Stock = stock };
                        if (!ValidBook(item) || !allowed.Contains(editorial) || !codes.Add(item.CodigoLibro)) return new HttpStatusCodeResult(400);
                        candidates.Add(item);
                    }
                }
                if (candidates.Count == 0) return new HttpStatusCodeResult(400);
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

            using (var workbook = new XLWorkbook())
            {
                var ws = workbook.Worksheets.Add("Libros");
                ws.Cell(1, 1).Value = "CodigoLibro";
                ws.Cell(1, 2).Value = "Titulo";
                ws.Cell(1, 3).Value = "ISBN";
                ws.Cell(1, 4).Value = "CodigoEditorial";
                ws.Cell(1, 5).Value = "Precio";
                ws.Cell(1, 6).Value = "Stock";

                int fila = 2;
                foreach (var libro in libros)
                {
                    ws.Cell(fila, 1).Value = libro.CodigoLibro;
                    ws.Cell(fila, 2).Value = libro.Titulo;
                    ws.Cell(fila, 3).Value = libro.ISBN;
                    ws.Cell(fila, 4).Value = libro.CodigoEditorial;
                    ws.Cell(fila, 5).Value = libro.Precio;
                    ws.Cell(fila, 6).Value = libro.Stock;
                    fila++;
                }

                using (var stream = new MemoryStream())
                {
                    workbook.SaveAs(stream);
                    stream.Position = 0;
                    return File(stream.ToArray(), "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", "Libros.xlsx");
                }
            }
        }


    }
}