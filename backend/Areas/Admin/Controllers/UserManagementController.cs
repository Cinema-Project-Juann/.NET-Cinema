using Cinema.Api.Common;
using Cinema.Api.Controllers.Web;
using Cinema.Api.Middleware;
using Cinema.Api.Services;
using Cinema.Api.ViewModels;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Cinema.Api.Areas.Admin.Controllers;

// User management (admin only), classic MVC: server-rendered list with
// search/role/status filters and paging; create-operator form; role change and
// lock/unlock as small POST forms. Guards (cannot demote/lock yourself, keep at
// least one active admin) are enforced by AdminService on the server.
[Area("Admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin")]
[Route("admin/users")]
public sealed class UserManagementController : WebController
{
    private static readonly string[] Roles = ["customer", "staff", "admin"];
    private readonly AdminService _admin;
    private readonly ILogger<UserManagementController> _log;

    public UserManagementController(AdminService admin, ILogger<UserManagementController> log)
    {
        _admin = admin; _log = log;
    }

    [HttpGet("")]
    public async Task<IActionResult> Index(string? q, string? role, string? status, int? page, int? page_size)
        => View("/Areas/Admin/Views/Users/Index.cshtml", await LoadListAsync(q, role, status, page, page_size));

    private async Task<UserListViewModel> LoadListAsync(string? q, string? role, string? status, int? page, int? page_size)
    {
        var (p, ps) = PagerModel.Normalize(page, page_size);
        var r = Roles.Contains(role) ? role : null;
        var st = status is "active" or "locked" ? status : "all";
        bool? active = st == "all" ? null : st == "active";
        var search = string.IsNullOrWhiteSpace(q) ? null : q.Trim();
        var (items, total) = await _admin.FindUsersAsync(r, active, search, p, ps);

        var query = new List<string>();
        if (search != null) query.Add("q=" + Uri.EscapeDataString(search));
        if (r != null) query.Add("role=" + r);
        if (st != "all") query.Add("status=" + st);
        return new UserListViewModel
        {
            Items = items,
            Search = search,
            Role = r,
            Status = st,
            CurrentUserId = CurrentUserId(),
            Pager = new PagerModel
            {
                Page = p, PageSize = ps, Total = total,
                BaseUrl = "/admin/users" + (query.Count > 0 ? "?" + string.Join("&", query) : ""),
            },
        };
    }

    // The create form is the users page with the "Create account" modal open (as the
    // console always showed it), rendered by the server.
    private async Task<IActionResult> CreateView(CreateUserViewModel model)
    {
        ViewData["CreateForm"] = model;
        ViewData["NavPath"] = "/admin/users";
        return View("/Areas/Admin/Views/Users/Index.cshtml", await LoadListAsync(null, null, null, null, null));
    }

    [HttpGet("create")]
    public Task<IActionResult> Create() => CreateView(new CreateUserViewModel());

    [HttpPost("create")]
    public async Task<IActionResult> Create(CreateUserViewModel model)
    {
        if (!ModelState.IsValid) return await CreateView(model);
        try
        {
            var u = await _admin.CreateUserAsync(new AdminService.CreateUserRequest(
                model.Email.Trim(), model.Password, model.FullName.Trim(), model.Role));
            _log.LogInformation("Operator account {UserId} ({Role}) created by {Admin}", u.Id, u.Role, User.Identity?.Name);
            Success("x.userCreated");
            return LocalRedirect("/admin/users?q=" + Uri.EscapeDataString(u.Email));
        }
        catch (ApiException ex)
        {
            if (ex.Reason == "email_already_exists")
                ModelState.AddModelError(nameof(model.Email), ex.Message);
            else
                AddServiceErrors(ex);
            return await CreateView(model);
        }
    }

    [HttpPost("{id:guid}/role")]
    public async Task<IActionResult> ChangeRole(Guid id, ChangeRoleViewModel model, string? returnUrl)
    {
        if (!ModelState.IsValid)
        {
            Error("v.invalidOption");
            return SafeRedirect(returnUrl, "/admin/users");
        }
        await ApplyAsync(id, new AdminService.UpdateUserRequest(model.Role, null), "x.roleChanged",
            $"role -> {model.Role}");
        return SafeRedirect(returnUrl, "/admin/users");
    }

    [HttpPost("{id:guid}/active")]
    public async Task<IActionResult> SetActive(Guid id, bool active, string? returnUrl)
    {
        await ApplyAsync(id, new AdminService.UpdateUserRequest(null, active),
            active ? "x.userUnlocked" : "x.userLocked", active ? "unlocked" : "locked");
        return SafeRedirect(returnUrl, "/admin/users");
    }

    private async Task ApplyAsync(Guid id, AdminService.UpdateUserRequest change, string okMessage, string what)
    {
        try
        {
            await _admin.UpdateUserAsync(CurrentUserId(), id, change);
            _log.LogInformation("User {UserId} {Change} by {Admin}", id, what, User.Identity?.Name);
            Success(okMessage);
        }
        catch (ApiException ex)
        {
            _log.LogWarning("User {UserId} change ({Change}) refused: {Reason}", id, what, ex.Reason);
            Error(ex.Reason switch
            {
                "cannot_demote_self" => "user.cannotChangeOwnRole",
                "cannot_lock_self" => "user.cannotLockSelf",
                _ => ex.Message,
            });
        }
    }
}
