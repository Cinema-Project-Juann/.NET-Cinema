using System.Net.Http.Json;
using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Npgsql;

namespace Cinema.Api.Tests.Integration;

// Hosts the real application (Development environment, so the connection string
// and secrets come from `dotnet user-secrets` or environment variables) against
// the PostgreSQL database it is configured for. Startup applies EF migrations
// and seeds an empty database, exactly like `dotnet run`.
public sealed class CinemaAppFactory : WebApplicationFactory<Program>
{
    protected override void ConfigureWebHost(IWebHostBuilder builder)
    {
        builder.UseEnvironment("Development");
        builder.UseContentRoot(BackendDir());
        // Never touch the development database: run against "<db>_test" on the same
        // server. Startup creates it, applies the migrations and seeds it.
        builder.UseSetting("ConnectionStrings:CinemaDb", TestConnectionString());
    }

    private static string TestConnectionString()
    {
        var cfg = new ConfigurationBuilder()
            .AddUserSecrets("cinema-api-dev-secrets")
            .AddEnvironmentVariables()
            .Build();
        var cs = new NpgsqlConnectionStringBuilder(cfg.GetConnectionString("CinemaDb")
            ?? throw new InvalidOperationException(
                "ConnectionStrings:CinemaDb is not set (dotnet user-secrets or env ConnectionStrings__CinemaDb)"));
        if (!cs.Database!.EndsWith("_test")) cs.Database += "_test";
        return cs.ConnectionString;
    }

    public HttpClient Client() => CreateClient(new WebApplicationFactoryClientOptions
    {
        AllowAutoRedirect = false,
        HandleCookies = true,
    });

    private static string BackendDir()
    {
        var dir = new DirectoryInfo(AppContext.BaseDirectory);
        while (dir is not null && !File.Exists(Path.Combine(dir.FullName, "Cinema.sln"))) dir = dir.Parent;
        return Path.Combine(dir?.FullName ?? throw new InvalidOperationException("Cinema.sln not found"), "backend");
    }
}

// Integration tests need PostgreSQL; set CINEMA_SKIP_DB_TESTS=1 to skip them.
public sealed class DbFactAttribute : FactAttribute
{
    public DbFactAttribute()
    {
        if (Environment.GetEnvironmentVariable("CINEMA_SKIP_DB_TESTS") == "1")
            Skip = "CINEMA_SKIP_DB_TESTS=1";
    }
}

public static class Http
{
    public const string Admin = "admin@cinema.local";
    public const string AdminPassword = "admin123";
    public const string Customer = "customer@cinema.local";
    public const string CustomerPassword = "customer123";

    public static async Task<JsonElement> Json(this HttpResponseMessage r)
        => JsonDocument.Parse(await r.Content.ReadAsStringAsync()).RootElement;

    public static async Task<string> BearerToken(HttpClient c, string email, string password)
    {
        var r = await c.PostAsJsonAsync("/api/v1/auth/login",
            new { email, password, device_id = "xunit" });
        r.EnsureSuccessStatusCode();
        return (await r.Json()).GetProperty("data").GetProperty("access_token").GetString()!;
    }

    // Hidden __RequestVerificationToken of the first form, or the layout <meta> token.
    public static string AntiforgeryToken(string html)
    {
        var m = Regex.Match(html, "name=\"__RequestVerificationToken\" type=\"hidden\" value=\"([^\"]+)\"");
        if (!m.Success) m = Regex.Match(html, "<meta name=\"csrf-token\" content=\"([^\"]+)\"");
        Assert.True(m.Success, "antiforgery token not found in page");
        return m.Groups[1].Value;
    }

    // MVC cookie sign-in through the real login form.
    public static async Task<HttpResponseMessage> FormLogin(HttpClient c, string email, string password,
        string? returnUrl = null)
    {
        var token = AntiforgeryToken(await c.GetStringAsync("/account/login"));
        var form = new Dictionary<string, string>
        {
            ["__RequestVerificationToken"] = token,
            ["Email"] = email,
            ["Password"] = password,
        };
        if (returnUrl is not null) form["ReturnUrl"] = returnUrl;
        return await c.PostAsync("/account/login", new FormUrlEncodedContent(form));
    }
}

// One application instance for every integration test class: startup migrates and
// seeds the database once (two hosts racing on an empty database would collide).
[CollectionDefinition(Name)]
public sealed class AppCollection : ICollectionFixture<CinemaAppFactory>
{
    public const string Name = "app";
}
