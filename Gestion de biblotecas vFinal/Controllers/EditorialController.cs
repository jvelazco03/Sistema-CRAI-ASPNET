using DAO_Implement;
using Gestion_de_biblotecas_vFinal;
using DocumentFormat.OpenXml.Drawing;
using Dominio.Dominio;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Net;
using System.Web;
using System.Web.Mvc;

namespace Gestion_de_Biblioteca.Controllers
{
    [CraiAuthorize]
    public class EditorialController : Controller
    {
        private static EditorialDAO _editorial = new EditorialDAO();

        // TempData["AlertMessage"] = Alert.SweetAlertInfo("Bienvenido");
        public ActionResult Index()
        {
            return View(_editorial.GetList(new Editorial()));
        }
        // Mostrar formulario de creación
        [HttpGet, CraiAdmin]
        public ActionResult Create()
        {
            return View();
        }

        // Procesar formulario de creación
        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Create(Editorial editorial)
        {
            if (!ModelState.IsValid || editorial == null || editorial.CodigoEditorial <= 0 || string.IsNullOrWhiteSpace(editorial.Nombre) || editorial.Nombre.Length > 150 || string.IsNullOrWhiteSpace(editorial.Pais) || editorial.Pais.Length > 150) return new HttpStatusCodeResult(400);
            int resultado = _editorial.Insertar(editorial);

            if (resultado == -1)
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("El codigo de editorial ya existe");
                return View(editorial);
            }
            if (resultado == 0)
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("No se pudo registrar la editorial");
                return View(editorial);

            }

            TempData["AlertMessage"] = Alert.SweetAlertSuccess("editorial registrado correctamente");
            return RedirectToAction("Index");
        }

        // Mostrar formulario de edición
        [HttpGet, CraiAdmin]
        public ActionResult Edit(int id)
        {
            Editorial edi = _editorial.Find(id);
            return View(edi);
        }

        // Procesar edición
        [HttpPost, CraiAdmin, ValidateAntiForgeryToken]
        public ActionResult Edit(Editorial editorial)
        {
            if (!ModelState.IsValid || editorial == null || editorial.CodigoEditorial <= 0 || string.IsNullOrWhiteSpace(editorial.Nombre) || editorial.Nombre.Length > 150 || string.IsNullOrWhiteSpace(editorial.Pais) || editorial.Pais.Length > 150) return new HttpStatusCodeResult(400);
            int resultado = _editorial.Actualizar(editorial);

            if (resultado == 0)
            {
                TempData["AlertMessage"] = Alert.SweetAlertError("No se pudo Actualizar la editorial");
                return View(editorial);

            }

            TempData["AlertMessage"] = Alert.SweetAlertSuccess("editorial Actualizado correctamente");
            return RedirectToAction("Index");
        }


        // Ver detalles
        public ActionResult Details(int id)
        {
            Editorial edi = _editorial.Find(id);
            return View(edi);
        }
    }
}