using Cinema.Api.Controllers.Web;
using Cinema.Api.Middleware;
using Cinema.Api.Services;
using Cinema.Api.ViewModels;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Cinema.Api.Areas.Admin.Controllers;

// Catalog group: Movies / Halls / Showtimes / Concessions tabs under one menu entry.
// Movies is fully server-rendered (MVC list + forms, see MovieManagementController);
// the other tabs load their data with Ajax from /api/v1.
[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin,staff")]
public sealed class CatalogController : WebController
{
    private readonly CatalogService _catalog;
    public CatalogController(CatalogService catalog) => _catalog = catalog;

    [HttpGet("/admin/catalog")]
    public async Task<IActionResult> Index(string? tab, string? q, string? status, int? page, int? page_size)
    {
        ViewData["Tab"] = tab is "movies" or "halls" or "showtimes" or "concessions" ? tab : "movies";
        ViewData["Movies"] = await MovieManagementController.LoadListAsync(_catalog, q, status, page, page_size);
        return View("/Areas/Admin/Views/Catalog/Index.cshtml");
    }
}

// Legacy per-page routes (kept so bookmarks/tests keep working): redirect into the tabs.
[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin,staff")]
public sealed class CatalogRedirectsController : WebController
{
    [HttpGet("/admin/movies")] public IActionResult Movies() => Redirect("/admin/catalog?tab=movies");
    [HttpGet("/admin/halls")] public IActionResult Halls() => Redirect("/admin/catalog?tab=halls");
    [HttpGet("/admin/showtimes")] public IActionResult Showtimes() => Redirect("/admin/catalog?tab=showtimes");
    [HttpGet("/admin/combos")] public IActionResult Combos() => Redirect("/admin/catalog?tab=concessions");
}

[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin")]
public sealed class OrdersController : WebController
{
    [HttpGet("/admin/orders")]
    public IActionResult Index() => Redirect("/admin/bookings");
}

[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin")]
public sealed class PromotionsController : WebController
{
    [HttpGet("/admin/promotions")]
    public IActionResult Index() => View();
}

[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin")]
public sealed class PricingConsoleController : WebController
{
    [HttpGet("/admin/pricing")]
    public IActionResult Index() => View("/Areas/Admin/Views/Pricing/Index.cshtml");
}

[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin")]
public sealed class MonitoringController : WebController
{
    [HttpGet("/admin/monitoring")]
    public IActionResult Index() => View();
}

[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin,staff")]
public sealed class CounterController : WebController
{
    [HttpGet("/admin/counter")]
    public IActionResult Index() => View("/Areas/Admin/Views/Counter/Index.cshtml");
}

// Bookings (React: features/booking/BookingsPage + OrderDetailDrawer).
[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin")]
public sealed class BookingsConsoleController : WebController
{
    [HttpGet("/admin/bookings")]
    public IActionResult Index() => View("/Areas/Admin/Views/Bookings/Index.cshtml");
}
