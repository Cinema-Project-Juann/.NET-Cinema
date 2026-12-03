using System.Net;
using System.Text.RegularExpressions;

namespace Cinema.Api.Tests.Integration;

// Razor MVC side: cookie auth, antiforgery (CSRF), server-side validation, PRG, roles.
[Collection(AppCollection.Name)]
public class MvcTests
{
    private readonly CinemaAppFactory _app;
    public MvcTests(CinemaAppFactory app) => _app = app;

    private async Task<HttpClient> AdminClient()
    {
        var c = _app.Client();
        var r = await Http.FormLogin(c, Http.Admin, Http.AdminPassword);
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        return c;
    }

    [DbFact] // TC-I11
    public async Task AdminPage_Anonymous_RedirectsToLogin()
    {
        var r = await _app.Client().GetAsync("/admin");
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        Assert.Contains("/account/login", r.Headers.Location!.ToString());
    }

    [DbFact] // TC-I12
    public async Task LoginForm_WithoutAntiforgeryToken_Returns400()
    {
        var r = await _app.Client().PostAsync("/account/login", new FormUrlEncodedContent(
            new Dictionary<string, string> { ["Email"] = Http.Admin, ["Password"] = Http.AdminPassword }));
        Assert.Equal(HttpStatusCode.BadRequest, r.StatusCode);
    }

    [DbFact] // TC-I13
    public async Task LoginForm_InvalidInput_RendersFieldErrors()
    {
        var r = await Http.FormLogin(_app.Client(), "not-an-email", "");
        Assert.Equal(HttpStatusCode.OK, r.StatusCode);
        var html = await r.Content.ReadAsStringAsync();
        Assert.Contains("data-valmsg-for=\"Email\"", html);
        Assert.Contains("data-valmsg-for=\"Password\"", html);
    }

    [DbFact] // TC-I14
    public async Task LoginForm_ExternalReturnUrl_IsIgnored()
    {
        var r = await Http.FormLogin(_app.Client(), Http.Admin, Http.AdminPassword, "https://evil.example/");
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        Assert.DoesNotContain("evil.example", r.Headers.Location!.ToString());
    }

    [DbFact] // TC-I15
    public async Task ConsoleLogin_AsCustomer_IsRefused()
    {
        var c = _app.Client();
        var login = await Http.FormLogin(c, Http.Customer, Http.CustomerPassword);
        Assert.Equal(HttpStatusCode.OK, login.StatusCode); // form re-rendered, no cookie issued
        var r = await c.GetAsync("/admin/users");
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        Assert.Contains("/account/login", r.Headers.Location!.ToString());
    }

    [DbFact] // TC-I16
    public async Task Dashboard_ShowsUpcomingShowtimes()
    {
        var html = await (await AdminClient()).GetStringAsync("/admin");
        Assert.Contains("id=\"db_upcoming\"", html);
    }

    [DbFact] // TC-I17
    public async Task CookieApiWrite_WithoutCsrfHeader_Returns403()
    {
        var c = await AdminClient();
        var r = await c.PostAsync("/api/v1/movies", new StringContent("{}", System.Text.Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.Forbidden, r.StatusCode);
        Assert.Equal("csrf_failed", (await r.Json()).GetProperty("reason").GetString());
    }

    [DbFact] // TC-I18
    public async Task CookieApiWrite_WithCsrfHeader_PassesCsrfCheck()
    {
        var c = await AdminClient();
        var token = Http.AntiforgeryToken(await c.GetStringAsync("/admin"));
        var req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/movies")
        {
            Content = new StringContent("{\"title\":\"\"}", System.Text.Encoding.UTF8, "application/json"),
        };
        req.Headers.Add("X-CSRF-TOKEN", token);
        var r = await c.SendAsync(req);
        Assert.Equal(HttpStatusCode.BadRequest, r.StatusCode); // reached validation
        Assert.Equal(40001, (await r.Json()).GetProperty("code").GetInt32());
    }

    [DbFact] // TC-I19
    public async Task MovieForm_CreateEditStatusDelete_RoundTrip()
    {
        var c = await AdminClient();
        var title = $"xUnit MVC {Guid.NewGuid():N}"[..24];

        // Invalid form is re-rendered with errors (no redirect).
        var token = Http.AntiforgeryToken(await c.GetStringAsync("/admin/movies/create"));
        var bad = await c.PostAsync("/admin/movies/create", Form(token, ("Title", ""), ("Duration", "0")));
        Assert.Equal(HttpStatusCode.OK, bad.StatusCode);
        Assert.Contains("data-valmsg-for=\"Title\"", await bad.Content.ReadAsStringAsync());

        // Valid form -> 302 (Post/Redirect/Get).
        var created = await c.PostAsync("/admin/movies/create", Form(token,
            ("Title", title), ("Genre", "Drama"), ("Duration", "101"), ("Director", "Tester"),
            ("ReleaseDate", "2026-12-20"), ("Status", "draft"), ("AgeRating", "T13")));
        Assert.Equal(HttpStatusCode.Redirect, created.StatusCode);

        var list = await c.GetStringAsync($"/admin/catalog?tab=movies&q={Uri.EscapeDataString(title)}");
        Assert.Contains(title, list);
        var id = Regex.Match(list, @"/admin/movies/([0-9a-f-]{36})/edit").Groups[1].Value;
        Assert.NotEmpty(id);

        var edit = await c.PostAsync($"/admin/movies/{id}/edit", Form(token,
            ("Title", title + " v2"), ("Genre", "Drama"), ("Duration", "102"), ("Director", "Tester"),
            ("ReleaseDate", "2026-12-20"), ("Status", "draft"), ("AgeRating", "T13")));
        Assert.Equal(HttpStatusCode.Redirect, edit.StatusCode);
        var status = await c.PostAsync($"/admin/movies/{id}/status", Form(token, ("status", "coming_soon")));
        Assert.Equal(HttpStatusCode.Redirect, status.StatusCode);
        var form = await c.GetStringAsync($"/admin/movies/{id}/edit");
        Assert.Contains(title + " v2", form);

        // Delete needs the antiforgery token.
        Assert.Equal(HttpStatusCode.BadRequest, (await c.PostAsync($"/admin/movies/{id}/delete", Form(null))).StatusCode);
        Assert.Equal(HttpStatusCode.Redirect, (await c.PostAsync($"/admin/movies/{id}/delete", Form(token))).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await c.GetAsync($"/admin/movies/{id}/edit")).StatusCode);
    }

    [DbFact] // TC-I20
    public async Task UserForm_CreateChangeRoleLock()
    {
        var c = await AdminClient();
        var email = $"mvc{Guid.NewGuid():N}"[..16] + "@test.local";
        var token = Http.AntiforgeryToken(await c.GetStringAsync("/admin/users/create"));

        var bad = await c.PostAsync("/admin/users/create", Form(token,
            ("Email", "not-an-email"), ("FullName", ""), ("Password", "123"), ("Role", "staff")));
        Assert.Equal(HttpStatusCode.OK, bad.StatusCode);
        var badHtml = await bad.Content.ReadAsStringAsync();
        Assert.Contains("id=\"us_modal\"", badHtml); // re-rendered inside the open modal
        foreach (var f in new[] { "Email", "FullName", "Password" })
            Assert.Contains($"data-valmsg-for=\"{f}\"", badHtml);

        var ok = await c.PostAsync("/admin/users/create", Form(token,
            ("Email", email), ("FullName", "Mvc User"), ("Password", "secret123"), ("Role", "staff")));
        Assert.Equal(HttpStatusCode.Redirect, ok.StatusCode);

        var list = await c.GetStringAsync($"/admin/users?q={Uri.EscapeDataString(email)}");
        var id = Regex.Match(list, @"/admin/users/([0-9a-f-]{36})/role").Groups[1].Value;
        Assert.NotEmpty(id);
        Assert.Equal(HttpStatusCode.Redirect,
            (await c.PostAsync($"/admin/users/{id}/role", Form(token, ("Role", "admin")))).StatusCode);
        Assert.Equal(HttpStatusCode.Redirect,
            (await c.PostAsync($"/admin/users/{id}/active", Form(token, ("active", "false")))).StatusCode);

        // Locked account can no longer sign in.
        var login = await Http.FormLogin(_app.Client(), email, "secret123");
        Assert.Equal(HttpStatusCode.OK, login.StatusCode);
    }

    [DbFact] // TC-I21
    public async Task Logout_RequiresPost()
    {
        var c = await AdminClient();
        Assert.Equal(HttpStatusCode.MethodNotAllowed, (await c.GetAsync("/account/logout")).StatusCode);
        var token = Http.AntiforgeryToken(await c.GetStringAsync("/admin"));
        var r = await c.PostAsync("/account/logout", Form(token));
        Assert.Equal(HttpStatusCode.Redirect, r.StatusCode);
        Assert.Equal(HttpStatusCode.Redirect, (await c.GetAsync("/admin")).StatusCode);
    }

    private static FormUrlEncodedContent Form(string? token, params (string Key, string Value)[] fields)
    {
        var d = fields.ToDictionary(f => f.Key, f => f.Value);
        if (token is not null) d["__RequestVerificationToken"] = token;
        return new FormUrlEncodedContent(d);
    }
}
