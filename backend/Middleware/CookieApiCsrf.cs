using Microsoft.AspNetCore.Antiforgery;

namespace Cinema.Api.Middleware;

// CSRF protection for the JSON API when it is called with the Razor console's
// auth cookie. Browsers attach cookies automatically, so a state-changing
// request authenticated only by the "cinema.web" cookie must also carry the
// antiforgery token (header X-CSRF-TOKEN, emitted by _Layout and sent by api.js).
// Requests that authenticate with "Authorization: Bearer" (React, Swagger,
// mobile) are not exposed to CSRF - a browser never adds that header on its own.
public sealed class CookieApiCsrfMiddleware
{
    public const string HeaderName = "X-CSRF-TOKEN";
    private static readonly HashSet<string> Safe = new(StringComparer.OrdinalIgnoreCase)
        { "GET", "HEAD", "OPTIONS", "TRACE" };

    private readonly RequestDelegate _next;
    private readonly IAntiforgery _antiforgery;
    private readonly ILogger<CookieApiCsrfMiddleware> _log;

    public CookieApiCsrfMiddleware(RequestDelegate next, IAntiforgery antiforgery,
        ILogger<CookieApiCsrfMiddleware> log)
    {
        _next = next; _antiforgery = antiforgery; _log = log;
    }

    public async Task InvokeAsync(HttpContext ctx)
    {
        if (NeedsCheck(ctx) && !await _antiforgery.IsRequestValidAsync(ctx))
        {
            _log.LogWarning("CSRF token missing/invalid for cookie-authenticated {Method} {Path} from {Ip}",
                ctx.Request.Method, ctx.Request.Path, ctx.Connection.RemoteIpAddress);
            ctx.Response.StatusCode = StatusCodes.Status403Forbidden;
            ctx.Response.ContentType = "application/json";
            await ctx.Response.WriteAsync(
                """{"code":40300,"message":"invalid or missing CSRF token","reason":"csrf_failed"}""");
            return;
        }
        await _next(ctx);
    }

    private static bool NeedsCheck(HttpContext ctx) =>
        ctx.Request.Path.StartsWithSegments("/api")
        && !Safe.Contains(ctx.Request.Method)
        && !ctx.Request.Headers.ContainsKey("Authorization")
        && ctx.Request.Cookies.ContainsKey(WebAuth.CookieName);
}

public static class WebAuth
{
    public const string Scheme = "Web";
    public const string CookieName = "cinema.web";
}
