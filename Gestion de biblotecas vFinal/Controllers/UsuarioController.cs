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
    // Bounded single-worker limiter. A distributed deployment needs shared counters.
    internal static class LoginThrottle
    {
        private sealed class Bucket { public DateTime Expires; public int Count; }
        private static readonly object Gate = new object();
        private static readonly Dictionary<string,Bucket> Counters = new Dictionary<string,Bucket>(StringComparer.Ordinal);
        private static readonly TimeSpan Window = TimeSpan.FromMinutes(15);
        private static string Account(string name) { return "account:" + (name ?? "").Trim().ToUpperInvariant(); }
        private static string Origin(string address) { return "origin:" + (address ?? "unknown"); }
        private static Bucket Get(string key, DateTime now)
        {
            Bucket b;
            if (!Counters.TryGetValue(key, out b) || b.Expires <= now)
                Counters[key] = b = new Bucket { Expires = now.Add(Window) };
            return b;
        }
        public static bool TryAcquire(string name, string address)
        {
            lock (Gate)
            {
                DateTime now = DateTime.UtcNow;
                if (Counters.Count >= 4094)
                    foreach (string key in Counters.Where(x => x.Value.Expires <= now).Select(x => x.Key).ToList()) Counters.Remove(key);
                if (Counters.Count >= 4094) return false; // fail closed until a bucket expires
                var account = Get(Account(name), now);
                var origin = Get(Origin(address), now);
                if (account.Count >= 5 || origin.Count >= 40) return false;
                account.Count++; origin.Count++;
                return true;
            }
        }
        public static void Success(string name)
        {
            lock (Gate) Counters.Remove(Account(name));
        }
    }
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
            if (modelo != null && ModelState.IsValid)
            {
                if (!LoginThrottle.TryAcquire(modelo.Usuario, Request.UserHostAddress))
                {
                    Response.StatusCode = 429;
                    Response.TrySkipIisCustomErrors = true;
                    Response.AppendHeader("Retry-After", "900");
                    return Content("Demasiados intentos. Intente más tarde.", "text/plain");
                }
                try
                {
                    Usuario oUsuario = usuarioDAO.ValidarUsuario(modelo.Usuario, modelo.Password);

                    if (oUsuario != null)
                    {
                        LoginThrottle.Success(modelo.Usuario);
                        Session.Clear();
                        FormsAuthentication.SetAuthCookie(oUsuario.NombreUsuario, false);

                        Session["NombreUsuario"] = oUsuario.NombreUsuario;
                        Session["IdUsuario"] = oUsuario.IdUsuario;
                        Session["SecurityStamp"] = oUsuario.SecurityStamp;
                        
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
            if (modelo != null) modelo.Password = null;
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
