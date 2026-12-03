using System.Net;
using System.Net.Http.Headers;
using System.Net.Http.Json;
using System.Text;

namespace Cinema.Api.Tests.Integration;

// JSON API (/api/v1): validation envelope, JWT auth, roles, lockout.
[Collection(AppCollection.Name)]
public class ApiTests
{
    private readonly CinemaAppFactory _app;
    public ApiTests(CinemaAppFactory app) => _app = app;

    [DbFact] // TC-I01
    public async Task Health_IsUp()
    {
        var r = await _app.Client().GetAsync("/api/v1/health");
        Assert.Equal(HttpStatusCode.OK, r.StatusCode);
    }

    [DbFact] // TC-I02
    public async Task Register_InvalidBody_Returns40001WithFieldDetails()
    {
        var r = await _app.Client().PostAsJsonAsync("/api/v1/auth/register",
            new { email = "bad", password = "1", full_name = "" });
        Assert.Equal(HttpStatusCode.BadRequest, r.StatusCode);
        var body = await r.Json();
        Assert.Equal(40001, body.GetProperty("code").GetInt32());
        var details = body.GetProperty("details");
        foreach (var field in new[] { "email", "password", "full_name" })
            Assert.True(details.TryGetProperty(field, out _), $"details.{field} missing");
    }

    [DbFact] // TC-I03
    public async Task MalformedJson_Returns40001WithoutInternalNames()
    {
        var r = await _app.Client().PostAsync("/api/v1/auth/login",
            new StringContent("{bad json", Encoding.UTF8, "application/json"));
        Assert.Equal(HttpStatusCode.BadRequest, r.StatusCode);
        var text = await r.Content.ReadAsStringAsync();
        Assert.Contains("\"code\":40001", text);
        Assert.DoesNotContain("System.", text);
        Assert.DoesNotContain("\"r\"", text);
    }

    [DbFact] // TC-I04
    public async Task Login_WrongPassword_Returns401()
    {
        var r = await _app.Client().PostAsJsonAsync("/api/v1/auth/login",
            new { email = Http.Admin, password = "wrong-password", device_id = "xunit" });
        Assert.Equal(HttpStatusCode.Unauthorized, r.StatusCode);
    }

    [DbFact] // TC-I05
    public async Task Login_FiveFailures_LocksAccountWith429()
    {
        var c = _app.Client();
        var email = $"lock{Guid.NewGuid():N}@test.local";
        for (var i = 0; i < 5; i++)
            await c.PostAsJsonAsync("/api/v1/auth/login", new { email, password = "nope123", device_id = "x" });
        var r = await c.PostAsJsonAsync("/api/v1/auth/login", new { email, password = "nope123", device_id = "x" });
        Assert.Equal((HttpStatusCode)429, r.StatusCode);
        Assert.Equal("login_locked", (await r.Json()).GetProperty("reason").GetString());
    }

    [DbFact] // TC-I06
    public async Task RegisterThenLogin_ReturnsProfile()
    {
        var c = _app.Client();
        var email = $"it{Guid.NewGuid():N}@test.local";
        var reg = await c.PostAsJsonAsync("/api/v1/auth/register",
            new { email, password = "secret123", full_name = "Integration Test" });
        Assert.True(reg.IsSuccessStatusCode, await reg.Content.ReadAsStringAsync());
        var token = await Http.BearerToken(c, email, "secret123");
        c.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer", token);
        var me = await (await c.GetAsync("/api/v1/users/me")).Json();
        Assert.Equal(email, me.GetProperty("data").GetProperty("email").GetString());
        Assert.Equal("customer", me.GetProperty("data").GetProperty("role").GetString());
    }

    [DbFact] // TC-I07
    public async Task AdminEndpoint_WithoutToken_Returns401()
    {
        var r = await _app.Client().GetAsync("/api/v1/admin/users");
        Assert.Equal(HttpStatusCode.Unauthorized, r.StatusCode);
    }

    [DbFact] // TC-I08
    public async Task AdminEndpoint_AsCustomer_Returns403()
    {
        var c = _app.Client();
        c.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer",
            await Http.BearerToken(c, Http.Customer, Http.CustomerPassword));
        var r = await c.GetAsync("/api/v1/admin/users");
        Assert.Equal(HttpStatusCode.Forbidden, r.StatusCode);
    }

    [DbFact] // TC-I09
    public async Task MovieCreate_Bearer_ValidatesThenCreatesAndDeletes()
    {
        var c = _app.Client();
        c.DefaultRequestHeaders.Authorization = new AuthenticationHeaderValue("Bearer",
            await Http.BearerToken(c, Http.Admin, Http.AdminPassword));
        var bad = await c.PostAsJsonAsync("/api/v1/movies", new { title = "", duration = 0 });
        Assert.Equal(HttpStatusCode.BadRequest, bad.StatusCode);
        var details = (await bad.Json()).GetProperty("details");
        Assert.True(details.TryGetProperty("title", out _));
        Assert.True(details.TryGetProperty("duration", out _));

        var ok = await c.PostAsJsonAsync("/api/v1/movies", new
        {
            title = "xUnit Movie", genre = "Drama", duration = 100, director = "Test",
            release_date = "2026-12-01", status = "draft", age_rating = "P", poster_url = "/media/test.png",
        });
        Assert.Equal(HttpStatusCode.Created, ok.StatusCode);
        var id = (await ok.Json()).GetProperty("data").GetProperty("id").GetString();
        Assert.Equal(HttpStatusCode.OK, (await c.GetAsync($"/api/v1/movies/{id}")).StatusCode);
        Assert.True((await c.DeleteAsync($"/api/v1/movies/{id}")).IsSuccessStatusCode);
        Assert.Equal(HttpStatusCode.NotFound, (await c.GetAsync($"/api/v1/movies/{id}")).StatusCode);
    }

    [DbFact] // TC-I10
    public async Task PublicMovieList_HidesDrafts()
    {
        var r = await (await _app.Client().GetAsync("/api/v1/movies?page_size=50")).Json();
        foreach (var m in r.GetProperty("data").GetProperty("items").EnumerateArray())
            Assert.Equal("showing", m.GetProperty("status").GetString());
    }
}
