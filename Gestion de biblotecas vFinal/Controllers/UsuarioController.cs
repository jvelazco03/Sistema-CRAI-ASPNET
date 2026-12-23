using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using Gestion_de_Biblioteca.Models;
using DAO_Implement;
using Dominio.Dominio;

namespace Gestion_de_Biblioteca.Controllers
{
    public class UsuarioController : Controller
    {
        private UsuarioDAO usuarioDAO = new UsuarioDAO();

        // GET: Usuario/Login
        [AllowAnonymous, HttpGet]
        public ActionResult Login()
        {
            return View();
        }

        // POST: Usuario/Login
        [AllowAnonymous, HttpPost]
        [ValidateAntiForgeryToken]
        public ActionResult Login(LoginViewModel modelo)
        {
            if (ModelState.IsValid)
            {
                try
                {
                    Usuario oUsuario = usuarioDAO.ValidarUsuario(modelo.Usuario, modelo.Password);

                    if (oUsuario != null)
                    {
                        Session.Clear();
                        FormsAuthentication.SetAuthCookie(oUsuario.NombreUsuario, false);

                        Session["NombreUsuario"] = oUsuario.NombreUsuario;
                        Session["IdUsuario"] = oUsuario.IdUsuario;
                        
                        if (oUsuario.Rol != null)
                        {
                            Session["Rol"] = oUsuario.Rol.Nombre;
                        }

                        return RedirectToAction("Index", "Libro");
                    }
                    else
                    {
                        ViewBag.MensajeError = "Credenciales no válidas.";
                    }
                }
                catch (Exception)
                {
                    System.Diagnostics.Trace.TraceError("Authentication failed");
                    ViewBag.MensajeError = "No se pudo iniciar sesión." ;
                }
            }

            // Si hay error en validación del modelo o falló la autenticación
            ModelState.Remove("Password");
            modelo.Password = null;
            return View(modelo);
        }

        // GET: Usuario/Salir
        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Salir()
        {
            // Cerramos la sesión de FormsAuthentication
            FormsAuthentication.SignOut();
            
            // Limpieza de las variables de sesión creadas
            Session.Clear();
            Session.Abandon();

            // Redirigir devuelta a la vista de Login
            return RedirectToAction("Login", "Usuario");
        }
    }
}
