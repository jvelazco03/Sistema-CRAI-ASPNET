using System;
using System.Web;
using System.Web.Mvc;
using DAO_Implement;
using System.Web.Security;

namespace Gestion_de_biblotecas_vFinal
{
    public class CraiAuthorizeAttribute : AuthorizeAttribute
    {
        protected override bool AuthorizeCore(HttpContextBase context)
        {
            if (!base.AuthorizeCore(context) || context.Session == null ||
                context.Session["IdUsuario"] == null ||
                !string.Equals(Convert.ToString(context.Session["NombreUsuario"]), context.User.Identity.Name, StringComparison.Ordinal))
                return false;
            var identity = context.User.Identity as FormsIdentity;
            if (identity == null || !string.Equals(identity.Ticket.UserData, context.Session.SessionID, StringComparison.Ordinal))
                return false;
            const string cacheKey = "CRAI.SessionCurrent";
            if (context.Items.Contains(cacheKey)) return (bool)context.Items[cacheKey];
            bool current = false;
            try {
                current = new UsuarioDAO().SessionIsCurrent(Convert.ToInt32(context.Session["IdUsuario"]),
                    context.User.Identity.Name, Convert.ToString(context.Session["SecurityStamp"]));
            } catch (Exception) { System.Diagnostics.Trace.TraceWarning("CRAI session validation unavailable"); }
            context.Items[cacheKey] = current;
            if (!current) { FormsAuthentication.SignOut(); context.Session.Clear(); context.Session.Abandon(); }
            return current;
        }
    }
    public class CraiAdminAttribute : CraiAuthorizeAttribute
    {
        protected override bool AuthorizeCore(HttpContextBase context)
        {
            return base.AuthorizeCore(context) && string.Equals(Convert.ToString(context.Session["Rol"]), "Admin", StringComparison.Ordinal);
        }
    }
    public class CraiErrorFilter : FilterAttribute, IExceptionFilter
    {
        public void OnException(ExceptionContext context)
        {
            if (context.ExceptionHandled) return;
            bool requestError = context.Exception is HttpAntiForgeryException;
            var id = context.HttpContext.Items["CRAI.RequestId"] as string ?? Guid.NewGuid().ToString("N");
            System.Diagnostics.Trace.TraceError("CRAI error {0}; type={1}", id, context.Exception.GetType().Name);
            context.ExceptionHandled = true;
            context.HttpContext.Response.StatusCode = requestError ? 400 : 500;
            context.HttpContext.Response.TrySkipIisCustomErrors = true;
            context.Result = new ContentResult { Content = "No se pudo completar la solicitud. Referencia: " + id, ContentType = "text/plain" };
        }
    }
    public class FilterConfig
    {
        public static void RegisterGlobalFilters(GlobalFilterCollection filters)
        {
            filters.Add(new CraiAuthorizeAttribute());
            filters.Add(new CraiErrorFilter());
        }
    }
}
