using System;
using System.Web;
using System.Web.Mvc;
using System.Web.Security;
using System.Web.SessionState;
using Gestion_de_Biblioteca.Models;
using DAO_Implement;

namespace Gestion_de_Biblioteca.Controllers
{
    public class UsuarioController : Controller
    {
        private const string GrantCookie = "CRAI.LoginGrant";
        private readonly UsuarioDAO usuarioDAO = new UsuarioDAO();
        private readonly OperationalAuthDAO operational = new OperationalAuthDAO();

        [AllowAnonymous, HttpGet]
        public ActionResult Login()
        {
            // Establish a real anonymous session before a credential transition.
            Session["CRAI.LoginReady"] = true;
            Response.Cache.SetNoStore();
            return View();
        }

        private void SetGrantCookie(string value, DateTime expires)
        {
            Response.Cookies.Set(new HttpCookie(GrantCookie, value) {
                HttpOnly = true, Secure = Request.IsSecureConnection, SameSite = SameSiteMode.Lax,
                Path = Request.ApplicationPath == "/" ? "/" : Request.ApplicationPath, Expires = expires
            });
        }

        [AllowAnonymous, HttpPost, ValidateAntiForgeryToken]
        public ActionResult Login(LoginViewModel modelo)
        {
            Response.Cache.SetNoStore();
            if (modelo != null && ModelState.IsValid)
            {
                try
                {
                    if (!operational.TryAcquire(modelo.Usuario, Request.UserHostAddress))
                    {
                        Response.StatusCode = 429;
                        Response.TrySkipIisCustomErrors = true;
                        Response.AppendHeader("Retry-After", "900");
                        return Content("Demasiados intentos. Intente más tarde.", "text/plain");
                    }
                    var user = usuarioDAO.ValidarUsuario(modelo.Usuario, modelo.Password);
                    if (user != null)
                    {
                        operational.Success(modelo.Usuario);
                        // Never place authenticated state in the pre-login session.
                        var manager = new SessionIDManager();
                        manager.Initialize();
                        var nextId = manager.CreateSessionID(System.Web.HttpContext.Current);
                        var grant = operational.IssueGrant(user, nextId);
                        FormsAuthentication.SignOut();
                        Session.Clear();
                        Session.Abandon();
                        bool redirected, added;
                        manager.SaveSessionID(System.Web.HttpContext.Current, nextId, out redirected, out added);
                        if (redirected || !added) throw new InvalidOperationException("Cookie session rotation failed.");
                        if (Request.IsSecureConnection) Response.Cookies["ASP.NET_SessionId"].Secure = true;
                        SetGrantCookie(grant, DateTime.UtcNow.AddMinutes(2));
                        return RedirectToAction("CompletarLogin");
                    }
                    ViewBag.MensajeError = "Credenciales no válidas.";
                }
                catch (Exception)
                {
                    System.Diagnostics.Trace.TraceError("Authentication failed");
                    ViewBag.MensajeError = "No se pudo iniciar sesión.";
                }
            }
            ModelState.Remove("Password");
            if (modelo != null) modelo.Password = null;
            return View(modelo);
        }

        [AllowAnonymous, HttpGet]
        public ActionResult CompletarLogin()
        {
            Response.Cache.SetNoStore();
            var cookie = Request.Cookies[GrantCookie];
            if (cookie == null) return RedirectToAction("Login");
            SetGrantCookie("", DateTime.UtcNow.AddDays(-1));
            try
            {
                var user = cookie == null ? null : operational.ConsumeGrant(cookie.Value, Session.SessionID);
                if (user != null && usuarioDAO.SessionIsCurrent(user.IdUsuario, user.NombreUsuario, user.SecurityStamp))
                {
                    Session.Clear();
                    Session["NombreUsuario"] = user.NombreUsuario;
                    Session["IdUsuario"] = user.IdUsuario;
                    Session["SecurityStamp"] = user.SecurityStamp;
                    Session["Rol"] = user.Rol.Nombre;
                    var authCookie = FormsAuthentication.GetAuthCookie(user.NombreUsuario, false);
                    var ticket = FormsAuthentication.Decrypt(authCookie.Value);
                    authCookie.Value = FormsAuthentication.Encrypt(new FormsAuthenticationTicket(
                        ticket.Version, ticket.Name, ticket.IssueDate, ticket.Expiration, false, Session.SessionID, ticket.CookiePath));
                    authCookie.Secure = authCookie.Secure || Request.IsSecureConnection;
                    Response.Cookies.Set(authCookie);
                    return RedirectToAction("Index", "Libro");
                }
            }
            catch (Exception) { System.Diagnostics.Trace.TraceWarning("Authentication handoff unavailable"); }
            // An invalid/replayed grant cannot destroy an already authenticated session.
            return RedirectToAction("Login");
        }

        [HttpPost, ValidateAntiForgeryToken]
        public ActionResult Salir()
        {
            FormsAuthentication.SignOut();
            Session.Clear();
            Session.Abandon();
            SetGrantCookie("", DateTime.UtcNow.AddDays(-1));
            return RedirectToAction("Login");
        }
    }
}
