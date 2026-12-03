using System.ComponentModel.DataAnnotations;

namespace Cinema.Api.ViewModels;

// Error messages are i18n keys (Views/Lang.cs, "v.*"), rendered by Html.FieldError.
public sealed class LoginViewModel
{
    [Required(ErrorMessage = "v.emailRequired")]
    [EmailAddress(ErrorMessage = "v.email")]
    [StringLength(255, ErrorMessage = "v.max255")]
    public string Email { get; set; } = "";

    [Required(ErrorMessage = "v.passwordRequired")]
    [StringLength(72, MinimumLength = 6, ErrorMessage = "v.password")]
    [DataType(DataType.Password)]
    public string Password { get; set; } = "";

    [StringLength(128)]
    public string? DeviceId { get; set; }

    public string? ReturnUrl { get; set; }
}
