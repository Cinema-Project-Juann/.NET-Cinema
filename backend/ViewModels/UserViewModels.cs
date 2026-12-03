using System.ComponentModel.DataAnnotations;
using Cinema.Api.Dtos;

namespace Cinema.Api.ViewModels;

public sealed class UserListViewModel
{
    public IReadOnlyList<UserResponse> Items { get; init; } = [];
    public PagerModel Pager { get; init; } = new();
    public string? Search { get; init; }
    public string? Role { get; init; }
    public string Status { get; init; } = "all"; // all | active | locked
    public Guid CurrentUserId { get; init; }
}

// Admin creates operator accounts (customers self-register on the React site).
public sealed class CreateUserViewModel
{
    [Required(ErrorMessage = "v.emailRequired")]
    [EmailAddress(ErrorMessage = "v.email")]
    [StringLength(255, ErrorMessage = "v.max255")]
    public string Email { get; set; } = "";

    [Required(ErrorMessage = "v.required")]
    [StringLength(255, MinimumLength = 2, ErrorMessage = "v.fullName")]
    public string FullName { get; set; } = "";

    [Required(ErrorMessage = "v.passwordRequired")]
    [StringLength(72, MinimumLength = 6, ErrorMessage = "v.password")]
    [DataType(DataType.Password)]
    public string Password { get; set; } = "";


    [Required(ErrorMessage = "v.required")]
    [RegularExpression("^(staff|admin)$", ErrorMessage = "v.invalidOption")]
    public string Role { get; set; } = "staff";
}

public sealed class ChangeRoleViewModel
{
    [Required(ErrorMessage = "v.required")]
    [RegularExpression("^(customer|staff|admin)$", ErrorMessage = "v.invalidOption")]
    public string Role { get; set; } = "";
}
