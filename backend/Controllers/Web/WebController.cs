using Cinema.Api.Common;
using Microsoft.AspNetCore.Mvc;

namespace Cinema.Api.Controllers.Web;

// Base class for every server-rendered (MVC) controller.
// - [AutoValidateAntiforgeryToken]: every POST/PUT/PATCH/DELETE form must carry
//   the __RequestVerificationToken rendered by @Html.AntiForgeryToken() (CSRF).
// - TempData flash messages for the Post/Redirect/Get pattern.
// - Maps service-layer ApiException validation details onto ModelState so the
//   same business rules show up next to the right form field.
[AutoValidateAntiforgeryToken]
public abstract class WebController : Controller
{
    public const string FlashSuccess = "Flash.Success";
    public const string FlashError = "Flash.Error";

    protected void Success(string message) => TempData[FlashSuccess] = message;
    protected void Error(string message) => TempData[FlashError] = message;

    protected Guid CurrentUserId() =>
        Guid.TryParse(User.FindFirst("uid")?.Value, out var id) ? id : Guid.Empty;

    protected string Lang() => Request.Cookies["cp.lang"] == "en" ? "en" : "vi";

    // Only same-site paths are allowed as post-login/lang-switch targets (no open redirect).
    protected IActionResult SafeRedirect(string? returnUrl, string fallback)
        => !string.IsNullOrEmpty(returnUrl) && Url.IsLocalUrl(returnUrl)
            ? LocalRedirect(returnUrl)
            : LocalRedirect(fallback);

    // snake_case service keys -> view-model property names (poster_url -> PosterUrl).
    protected void AddServiceErrors(ApiException ex)
    {
        if (ex.Details is { Count: > 0 })
            foreach (var (key, message) in ex.Details)
                ModelState.AddModelError(PascalCase(key), message);
        else
            ModelState.AddModelError(string.Empty, ex.Message);
    }

    private static string PascalCase(string snake) =>
        string.Concat(snake.Split('_', StringSplitOptions.RemoveEmptyEntries)
            .Select(p => char.ToUpperInvariant(p[0]) + p[1..]));
}
