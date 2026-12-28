namespace Gestion_de_Biblioteca.Models
{
    // Presentation data, not markup or executable JavaScript.
    [System.Serializable]
    public sealed class FlashMessage
    {
        public string Text { get; private set; }
        public string Title { get; private set; }
        public string CssClass { get; private set; }

        private FlashMessage(string title, string text, string cssClass)
        { Title = title; Text = text; CssClass = cssClass; }

        public static FlashMessage Info(string text) { return new FlashMessage("Información", text, "alert-info"); }
        public static FlashMessage Success(string text) { return new FlashMessage("Exitoso", text, "alert-success"); }
        public static FlashMessage Error(string text) { return new FlashMessage("Error", text, "alert-danger"); }
    }
}
