using Microsoft.AspNetCore.Html;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace Cinema.Api.Views;

// Server-side validation output for MVC forms. Annotation messages are i18n
// keys ("v.required"); service messages are plain text - both pass through T().
public static class FormHelpers
{
    public static bool HasError(this IHtmlHelper html, string field)
        => html.ViewData.ModelState.TryGetValue(field, out var e) && e.Errors.Count > 0;

    public static IHtmlContent FieldError(this IHtmlHelper html, string field)
    {
        if (!html.ViewData.ModelState.TryGetValue(field, out var entry) || entry.Errors.Count == 0)
            return HtmlString.Empty;
        var tag = new TagBuilder("div");
        tag.AddCssClass("ant-form-item-explain");
        tag.Attributes["data-valmsg-for"] = field;
        tag.InnerHtml.Append(html.T(entry.Errors[0].ErrorMessage));
        return tag;
    }

    // Red border on invalid inputs (same token the JS forms use).
    public static string ErrorStyle(this IHtmlHelper html, string field)
        => html.HasError(field) ? "border-color:#D22F27" : "";
}
