using Cinema.Api.Common;
using Cinema.Api.Dtos;
using Cinema.Api.Services;
using Cinema.Api.ViewModels;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace Cinema.Api.Tests.Unit;

public class CommonTests
{
    private static IConfiguration Config(Dictionary<string, string?> values)
        => new ConfigurationBuilder().AddInMemoryCollection(values).Build();

    private static readonly string Secret32 = new('k', 32);

    // ---------- upload checks
    [Theory] // TC-U15
    [InlineData(".png", new byte[] { 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0 }, true)]
    [InlineData(".jpg", new byte[] { 0xFF, 0xD8, 0xFF, 0xE0 }, true)]
    [InlineData(".webp", new byte[] { (byte)'R', (byte)'I', (byte)'F', (byte)'F', 0, 0, 0, 0, (byte)'W', (byte)'E', (byte)'B', (byte)'P', 0 }, true)]
    [InlineData(".png", new byte[] { (byte)'<', (byte)'s', (byte)'v', (byte)'g', 0, 0, 0, 0, 0 }, false)]
    [InlineData(".jpg", new byte[] { 0x89, 0x50, 0x4E, 0x47 }, false)]
    [InlineData(".gif", new byte[] { (byte)'G', (byte)'I', (byte)'F', (byte)'8' }, false)]
    public void MediaStorage_ChecksMagicBytes(string ext, byte[] bytes, bool ok)
        => Assert.Equal(ok, MediaStorage.LooksLikeImage(ext, bytes));

    // ---------- error envelope field names
    [Theory] // TC-U16
    [InlineData("$.release_date", "release_date")]
    [InlineData("ReleaseDate", "release_date")]
    [InlineData("r.FullName", "full_name")]
    [InlineData("$.seat_ids[0]", "seat_ids")]
    [InlineData("$", "body")]
    public void ValidationResponse_FieldName_IsSnakeCase(string key, string expected)
        => Assert.Equal(expected, ValidationResponse.FieldName(key));

    [Fact] // TC-U17
    public void ValidationResponse_HidesParameterNameAndJsonTypeErrors()
    {
        var state = new ModelStateDictionary();
        state.AddModelError("r", "The r field is required.");
        state.AddModelError("$.seat_ids[0]", "The JSON value could not be converted to System.Guid.");
        var details = ValidationResponse.ToDetails(state, new HashSet<string> { "r" });
        Assert.Equal(new Dictionary<string, string> { ["seat_ids"] = "invalid value" }, details);
    }

    // ---------- login lockout
    [Fact] // TC-U18
    public void LoginLockout_LocksAfterMaxFailures_AndResetClears()
    {
        var lockout = new LoginLockout(Config(new() { ["RateLimit:LoginMaxFailures"] = "3" }),
            NullLogger<LoginLockout>.Instance);
        for (var i = 0; i < 2; i++) lockout.Fail("User@Mail.com", "1.2.3.4");
        lockout.Check("user@mail.com", "1.2.3.4"); // 2 < 3: still allowed
        lockout.Fail("user@mail.com ", "1.2.3.4"); // email is trimmed/lower-cased
        var ex = Assert.Throws<ApiException>(() => lockout.Check("user@mail.com", "1.2.3.4"));
        Assert.Equal(429, ex.Status);
        Assert.Equal("login_locked", ex.Reason);
        Assert.True(int.Parse(ex.Details!["retry_after_seconds"]) > 0);
        lockout.Check("user@mail.com", "5.6.7.8"); // other IP is not locked
        lockout.Reset("user@mail.com", "1.2.3.4");
        lockout.Check("user@mail.com", "1.2.3.4");
    }

    // ---------- JWT
    private static JwtService Jwt(string access = "", string refresh = "") => new(Config(new()
    {
        ["Jwt:AccessSecret"] = access == "" ? Secret32 : access,
        ["Jwt:RefreshSecret"] = refresh == "" ? new string('r', 32) : refresh,
    }));

    [Fact] // TC-U19
    public void Jwt_RoundTripsClaims()
    {
        var jwt = Jwt();
        var uid = Guid.NewGuid().ToString();
        var pair = jwt.GeneratePair(uid, "a@b.vn", "admin");
        var c = jwt.ValidateAccess(pair.Access);
        Assert.Equal((uid, "a@b.vn", "admin"), (c.UserId, c.Email, c.Role));
        Assert.Equal(pair.RefreshId, jwt.ValidateRefresh(pair.Refresh).TokenId);
    }

    [Fact] // TC-U20
    public void Jwt_RejectsRefreshAsAccess_AndForeignSignature()
    {
        var jwt = Jwt();
        var pair = jwt.GeneratePair(Guid.NewGuid().ToString(), "a@b.vn", "customer");
        Assert.Equal(401, Assert.Throws<ApiException>(() => jwt.ValidateAccess(pair.Refresh)).Status);
        var other = Jwt(access: new string('z', 32));
        Assert.Equal(401, Assert.Throws<ApiException>(() => other.ValidateAccess(pair.Access)).Status);
        Assert.Equal(401, Assert.Throws<ApiException>(() => jwt.ValidateAccess("not.a.jwt")).Status);
    }

    // ---------- startup secrets
    [Fact] // TC-U21
    public void StartupChecks_FailsWithoutSecrets()
    {
        var ex = Assert.Throws<InvalidOperationException>(() => StartupChecks.RequireSecrets(Config(new()
        {
            ["Jwt:AccessSecret"] = "short",
        })));
        Assert.Contains("ConnectionStrings:CinemaDb", ex.Message);
        Assert.Contains("Jwt:AccessSecret", ex.Message);
        Assert.Contains("Jwt:RefreshSecret", ex.Message);
        Assert.Contains("Payment:MockSecret", ex.Message);
    }

    [Fact] // TC-U22
    public void StartupChecks_PassesWithAllSecrets()
        => StartupChecks.RequireSecrets(Config(new()
        {
            ["ConnectionStrings:CinemaDb"] = "Host=x",
            ["Jwt:AccessSecret"] = Secret32,
            ["Jwt:RefreshSecret"] = Secret32,
            ["Payment:MockSecret"] = "m",
        }));

    // ---------- small helpers
    [Theory] // TC-U23
    [InlineData(null, null, 1, 10)]
    [InlineData(3, 20, 3, 20)]
    [InlineData(-1, 999, 1, 10)]
    public void Pager_Normalize(int? page, int? size, int expPage, int expSize)
        => Assert.Equal((expPage, expSize), PagerModel.Normalize(page, size));

    [Fact] // TC-U24
    public void Pager_TotalPagesAndUrls()
    {
        var p = new PagerModel { Page = 2, PageSize = 10, Total = 21, BaseUrl = "/admin/users?q=a" };
        Assert.Equal(3, p.TotalPages);
        Assert.Equal("/admin/users?q=a&page=3&page_size=10", p.UrlFor(3));
        Assert.Equal("/x?page=1&page_size=50", new PagerModel { BaseUrl = "/x" }.UrlFor(1, 50));
    }

    [Theory] // TC-U25
    [InlineData(1, "A")]
    [InlineData(26, "Z")]
    [InlineData(27, "AA")]
    public void SeatLabels_RowLabel(int n, string label) => Assert.Equal(label, SeatLabels.RowLabel(n));

    [Theory] // TC-U26
    [InlineData("nguyen.van.a@gmail.com", "n***@gmail.com")]
    [InlineData("noatsign", "***")]
    [InlineData(null, "(empty)")]
    public void LogMask_HidesEmailLocalPart(string? email, string masked)
        => Assert.Equal(masked, LogMask.Email(email));
}
