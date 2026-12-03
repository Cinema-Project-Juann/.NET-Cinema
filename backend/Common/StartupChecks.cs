namespace Cinema.Api.Common;

// Secrets are never stored in source control. They are supplied through
// environment variables (docker-compose reads .env), `dotnet user-secrets`
// (Development) or a deployment secret store. Fail fast with a clear message
// instead of starting with an empty/weak key.
public static class StartupChecks
{
    public static void RequireSecrets(IConfiguration cfg)
    {
        var problems = new List<string>();
        if (string.IsNullOrWhiteSpace(cfg.GetConnectionString("CinemaDb")))
            problems.Add("ConnectionStrings:CinemaDb (env ConnectionStrings__CinemaDb)");
        foreach (var key in new[] { "Jwt:AccessSecret", "Jwt:RefreshSecret" })
            if ((cfg[key] ?? "").Length < 32)
                problems.Add($"{key} (min 32 chars, env {key.Replace(":", "__")})");
        if (cfg.GetValue("Payment:MockEnabled", true) && string.IsNullOrWhiteSpace(cfg["Payment:MockSecret"]))
            problems.Add("Payment:MockSecret (env Payment__MockSecret)");

        if (problems.Count > 0)
            throw new InvalidOperationException(
                "Missing required secrets: " + string.Join("; ", problems) +
                ". Set them with `dotnet user-secrets set <key> <value>` (development) " +
                "or environment variables / .env (docker). See README > Configuration & secrets.");
    }
}
