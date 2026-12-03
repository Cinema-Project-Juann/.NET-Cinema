using System.Security.Claims;
using Cinema.Api.Common;
using Cinema.Api.Dtos;
using Cinema.Api.Middleware;
using Cinema.Api.Services;
using Cinema.Api.ViewModels;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Cinema.Api.Controllers.Web;

// Server-rendered login for the operator console (staff/admin).
// Reuses the SAME AuthService as the JSON API: lockout + bcrypt + active checks.
public sealed class AccountController : WebController
{
    private readonly AuthService _svc;
    private readonly ILogger<AccountController> _log;
    public AccountController(AuthService svc, ILogger<AccountController> log) { _svc = svc; _log = log; }

    [HttpGet("/account/login")]
    [AllowAnonymous]
    public IActionResult Login(string? returnUrl = null)
    {
        if (User.Identity?.IsAuthenticated == true) return SafeRedirect(returnUrl, "/admin");
        return View(new LoginViewModel { ReturnUrl = returnUrl });
    }

    [HttpPost("/account/login")]
    [AllowAnonymous]
    public async Task<IActionResult> LoginPost(LoginViewModel model)
    {
        if (!ModelState.IsValid) return View("Login", model);
        try
        {
            var ip = HttpContext.Connection.RemoteIpAddress?.ToString() ?? "";
            var res = await _svc.LoginAsync(new LoginRequest(model.Email, model.Password, model.DeviceId ?? "web"),
                ip, Request.Headers.UserAgent.ToString());
            if (res.User.Role == "customer")
            {
                _log.LogWarning("Customer {Email} tried to sign in to the operator console", model.Email);
                ModelState.AddModelError(string.Empty, "Web console is for staff/admin.");
                return View("Login", model);
            }
            var claims = new[]
            {
                new Claim("uid", res.User.Id.ToString()),
                new Claim(ClaimTypes.Name, res.User.Email),
                new Claim(ClaimTypes.Role, res.User.Role),
                new Claim("role", res.User.Role),
            };
            await HttpContext.SignInAsync(WebAuth.Scheme,
                new ClaimsPrincipal(new ClaimsIdentity(claims, WebAuth.Scheme)),
                new AuthenticationProperties { IsPersistent = true });
            _log.LogInformation("Console sign-in {Email} ({Role})", res.User.Email, res.User.Role);
            return SafeRedirect(model.ReturnUrl, "/admin");
        }
        catch (ApiException ex)
        {
            ModelState.AddModelError(string.Empty, ex.Message);
            return View("Login", model);
        }
    }

    // One-click language toggle (state kept in the cp.lang cookie).
    [HttpGet("/account/lang")]
    [AllowAnonymous]
    public IActionResult SetLang(string? l = null, string? returnUrl = null)
    {
        Response.Cookies.Append("cp.lang", l == "en" ? "en" : "vi", new CookieOptions
        {
            Path = "/",
            MaxAge = TimeSpan.FromDays(365),
            SameSite = SameSiteMode.Lax,
            HttpOnly = false, // read by the console JS to pick its dictionary
        });
        return SafeRedirect(returnUrl, "/admin");
    }

    // POST + antiforgery so another site cannot log the operator out.
    [HttpPost("/account/logout")]
    public async Task<IActionResult> Logout()
    {
        _log.LogInformation("Console sign-out {Email}", User.Identity?.Name);
        await HttpContext.SignOutAsync(WebAuth.Scheme);
        return LocalRedirect("/account/login");
    }

    [HttpGet("/account/denied")]
    [AllowAnonymous]
    public IActionResult Denied() => View();
}
