using Cinema.Api.Common;
using Cinema.Api.Controllers.Web;
using Cinema.Api.Middleware;
using Cinema.Api.Services;
using Cinema.Api.ViewModels;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Cinema.Api.Areas.Admin.Controllers;

// Movie management, classic ASP.NET Core MVC:
//   list (server-side search/filter/paging) -> GET form -> POST (model binding,
//   data-annotation validation, antiforgery) -> PRG redirect + TempData flash.
// Business rules (status/duration locks while showtimes exist, soft delete)
// live in CatalogService and are shared with the JSON API.
[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin,staff")]
[Route("admin/movies")]
public sealed class MovieManagementController : WebController
{
    private const string ListUrl = "/admin/catalog?tab=movies";
    private readonly CatalogService _catalog;
    private readonly MediaStorage _media;
    private readonly ILogger<MovieManagementController> _log;

    public MovieManagementController(CatalogService catalog, MediaStorage media,
        ILogger<MovieManagementController> log)
    {
        _catalog = catalog; _media = media; _log = log;
    }

    // Used by the Catalog page to render the Movies tab on the server.
    public static async Task<MovieListViewModel> LoadListAsync(
        CatalogService catalog, string? search, string? status, int? page, int? pageSize)
    {
        var (p, ps) = PagerModel.Normalize(page, pageSize);
        var st = MovieFormViewModel.Statuses.Contains(status) ? status : null;
        var q = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
        var (items, total) = await catalog.ListAsync(st, null, q, "created_at", "desc", p, ps, isOperator: true);
        var query = new List<string> { "tab=movies" };
        if (q != null) query.Add("q=" + Uri.EscapeDataString(q));
        if (st != null) query.Add("status=" + st);
        return new MovieListViewModel
        {
            Items = items,
            Search = q,
            Status = st,
            Pager = new PagerModel
            {
                Page = p, PageSize = ps, Total = total,
                BaseUrl = "/admin/catalog?" + string.Join("&", query),
            },
        };
    }

    // The form is shown the way the console always showed it: the catalog page
    // (Movies tab) with the create/edit modal open on top - rendered by the server.
    private async Task<IActionResult> FormView(MovieFormViewModel model)
    {
        ViewData["Tab"] = "movies";
        ViewData["NavPath"] = "/admin/catalog";
        ViewData["Movies"] = await LoadListAsync(_catalog, null, null, null, null);
        ViewData["MovieForm"] = model;
        return View("/Areas/Admin/Views/Catalog/Index.cshtml");
    }

    [HttpGet("create")]
    public Task<IActionResult> Create() => FormView(new MovieFormViewModel
    {
        ReleaseDate = DateOnly.FromDateTime(DateTime.UtcNow),
    });

    [HttpPost("create")]
    public async Task<IActionResult> Create(MovieFormViewModel model)
    {
        model.Id = null;
        if (!await PrepareAsync(model)) return await FormView(model);
        try
        {
            var created = await _catalog.CreateAsync(model.ToRequest());
            _log.LogInformation("Movie {MovieId} '{Title}' created by {User}", created.Id, created.Title, User.Identity?.Name);
            Success("x.movieSaved");
            return LocalRedirect(ListUrl);
        }
        catch (ApiException ex)
        {
            AddServiceErrors(ex);
            return await FormView(model);
        }
    }

    [HttpGet("{id:guid}/edit")]
    public async Task<IActionResult> Edit(Guid id)
    {
        try
        {
            return await FormView(MovieFormViewModel.From(await _catalog.GetAsync(id, isOperator: true)));
        }
        catch (ApiException ex) when (ex.Status == StatusCodes.Status404NotFound)
        {
            return NotFound();
        }
    }

    [HttpPost("{id:guid}/edit")]
    public async Task<IActionResult> Edit(Guid id, MovieFormViewModel model)
    {
        model.Id = id;
        if (!await PrepareAsync(model)) return await FormView(model);
        try
        {
            await _catalog.UpdateAsync(id, model.ToRequest());
            _log.LogInformation("Movie {MovieId} updated by {User}", id, User.Identity?.Name);
            Success("x.movieSaved");
            return LocalRedirect(ListUrl);
        }
        catch (ApiException ex) when (ex.Status == StatusCodes.Status404NotFound)
        {
            return NotFound();
        }
        catch (ApiException ex)
        {
            AddServiceErrors(ex);
            return await FormView(model);
        }
    }

    // Quick status promotion from the list (draft -> coming_soon -> showing).
    [HttpPost("{id:guid}/status")]
    public async Task<IActionResult> ChangeStatus(Guid id, string status, string? returnUrl)
    {
        try
        {
            var current = MovieFormViewModel.From(await _catalog.GetAsync(id, isOperator: true));
            current.Status = status;
            if (!TryValidateModel(current))
            {
                Error("v.invalidOption");
            }
            else
            {
                await _catalog.UpdateAsync(id, current.ToRequest());
                _log.LogInformation("Movie {MovieId} status -> {Status} by {User}", id, status, User.Identity?.Name);
                Success("x.movieSaved");
            }
        }
        catch (ApiException ex)
        {
            Error(ex.Message);
        }
        return SafeRedirect(returnUrl, ListUrl);
    }

    [HttpPost("{id:guid}/delete")]
    public async Task<IActionResult> Delete(Guid id, string? returnUrl)
    {
        try
        {
            await _catalog.DeleteAsync(id);
            _log.LogInformation("Movie {MovieId} deleted by {User}", id, User.Identity?.Name);
            Success("x.movieDeleted");
        }
        catch (ApiException ex)
        {
            _log.LogWarning("Movie {MovieId} delete refused: {Reason}", id, ex.Reason);
            Error(ex.Message);
        }
        return SafeRedirect(returnUrl, ListUrl);
    }

    // Validates annotations, then stores any uploaded images (secure upload) and
    // puts their URLs into the model. Returns false when the form must be redisplayed.
    private async Task<bool> PrepareAsync(MovieFormViewModel model)
    {
        if (!ModelState.IsValid) return false;
        if (model.PosterFile is { Length: > 0 })
            model.PosterUrl = await SaveUploadAsync(model.PosterFile, nameof(model.PosterFile)) ?? model.PosterUrl;
        if (model.BackdropFile is { Length: > 0 })
            model.BackdropUrl = await SaveUploadAsync(model.BackdropFile, nameof(model.BackdropFile)) ?? model.BackdropUrl;
        return ModelState.IsValid;
    }

    private async Task<string?> SaveUploadAsync(IFormFile file, string field)
    {
        try
        {
            // Absolute URL: the React site (other origin) shows the same poster.
            var path = await _media.SaveImageAsync(file, User.Identity?.Name);
            return $"{Request.Scheme}://{Request.Host}{path}";
        }
        catch (ApiException ex)
        {
            ModelState.AddModelError(field, ex.Reason == "bad_image" ? "movie.posterTypeInvalid" : "movie.posterTooLarge");
            return null;
        }
    }
}
