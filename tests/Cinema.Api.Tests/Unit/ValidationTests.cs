using System.ComponentModel.DataAnnotations;
using Cinema.Api.Common;
using Cinema.Api.Dtos;
using Cinema.Api.ViewModels;

namespace Cinema.Api.Tests.Unit;

// Data-annotation rules on request DTOs and MVC view models.
public class ValidationTests
{
    // Records carry their annotations on the primary-constructor parameters, which
    // MVC validates (like it does for the body of every /api request) but
    // Validator.TryValidateObject does not see - so check both places.
    private static List<ValidationResult> Validate(object model)
    {
        var results = new List<ValidationResult>();
        Validator.TryValidateObject(model, new ValidationContext(model), results, validateAllProperties: true);
        var ctor = model.GetType().GetConstructors().OrderByDescending(c => c.GetParameters().Length).First();
        foreach (var p in ctor.GetParameters())
        {
            var prop = model.GetType().GetProperty(p.Name!);
            if (prop is null) continue;
            var attrs = p.GetCustomAttributes(typeof(ValidationAttribute), true).Cast<ValidationAttribute>();
            var ctx = new ValidationContext(model) { MemberName = prop.Name, DisplayName = prop.Name };
            Validator.TryValidateValue(prop.GetValue(model)!, ctx, results, attrs);
        }
        return results;
    }

    private static string[] Fields(object model) =>
        Validate(model).SelectMany(r => r.MemberNames).Distinct().OrderBy(x => x).ToArray();

    private static MovieRequest ValidMovie() => new(
        "Dune", "Sci-Fi", 155, "Denis Villeneuve", null,
        "/media/poster.png", "https://example.com/bd.jpg", null, null, "T13", "2026-12-01", "showing");

    [Fact] // TC-U01
    public void RegisterRequest_Valid_HasNoErrors()
        => Assert.Empty(Validate(new RegisterRequest("a@b.vn", "secret123", "Nguyen Van A")));

    [Fact] // TC-U02
    public void RegisterRequest_Invalid_FlagsEmailPasswordAndName()
        => Assert.Equal(new[] { "Email", "FullName", "Password" },
            Fields(new RegisterRequest("not-an-email", "123", "")));

    [Fact] // TC-U03
    public void RegisterRequest_PasswordLongerThan72_IsRejected()
        => Assert.Contains("Password", Fields(new RegisterRequest("a@b.vn", new string('x', 73), "Name")));

    [Fact] // TC-U04
    public void MovieRequest_Valid_HasNoErrors() => Assert.Empty(Validate(ValidMovie()));

    [Theory] // TC-U05
    [InlineData(0)]
    [InlineData(601)]
    public void MovieRequest_DurationOutOfRange_IsRejected(int duration)
        => Assert.Contains("Duration", Fields(ValidMovie() with { Duration = duration }));

    [Theory] // TC-U06
    [InlineData("X18")]
    [InlineData("p")]
    public void MovieRequest_UnknownAgeRating_IsRejected(string rating)
        => Assert.Contains("AgeRating", Fields(ValidMovie() with { AgeRating = rating }));

    [Theory] // TC-U07
    [InlineData("01/12/2026")]
    [InlineData("2026-1-1")]
    public void MovieRequest_BadReleaseDate_IsRejected(string date)
        => Assert.Contains("ReleaseDate", Fields(ValidMovie() with { ReleaseDate = date }));

    [Fact] // TC-U08
    public void MovieRequest_UnknownStatus_IsRejected()
        => Assert.Contains("Status", Fields(ValidMovie() with { Status = "archived" }));

    [Fact] // TC-U09
    public void HoldRequest_NoSeats_IsRejected()
        => Assert.Contains("SeatIds", Fields(new HoldRequest(Guid.NewGuid(), [], null)));

    [Fact] // TC-U10
    public void CreateUserViewModel_BadEmailAndShortPassword_AreRejected()
    {
        var vm = new CreateUserViewModel
        {
            Email = "not-an-email", FullName = "Staff Two", Password = "12345", Role = "staff",
        };
        Assert.Equal(new[] { "Email", "Password" }, Fields(vm));
    }

    [Fact] // TC-U11
    public void CreateUserViewModel_CustomerRole_IsRejected()
    {
        // Admins create operator accounts only; customers self-register.
        var vm = new CreateUserViewModel
        {
            Email = "c@cinema.local", FullName = "Cust", Password = "secret123", Role = "customer",
        };
        Assert.Equal(new[] { "Role" }, Fields(vm));
    }

    [Fact] // TC-U12
    public void ChangeRoleViewModel_AcceptsKnownRolesOnly()
    {
        Assert.Empty(Validate(new ChangeRoleViewModel { Role = "admin" }));
        Assert.NotEmpty(Validate(new ChangeRoleViewModel { Role = "root" }));
    }

    [Theory] // TC-U13
    [InlineData("https://cdn.example.com/a.jpg", true)]
    [InlineData("http://localhost:5000/media/a.png", true)]
    [InlineData("/media/abc.webp", true)]
    [InlineData("/media/../appsettings.json", false)]
    [InlineData("/media\\x.png", false)]
    [InlineData("javascript:alert(1)", false)]
    [InlineData("ftp://example.com/a.jpg", false)]
    [InlineData("/etc/passwd", false)]
    public void MediaUrl_AcceptsHttpOrMediaPathOnly(string url, bool ok)
        => Assert.Equal(ok, MediaUrlAttribute.IsMediaUrl(url));

    [Fact] // TC-U14
    public void MediaUrl_EmptyIsAllowed_TooLongIsNot()
    {
        var attr = new MediaUrlAttribute();
        Assert.True(attr.IsValid(null));
        Assert.True(attr.IsValid(""));
        Assert.False(attr.IsValid("https://example.com/" + new string('a', MediaUrlAttribute.MaxLength)));
    }
}
