using System.ComponentModel.DataAnnotations;

namespace Cinema.Api.Dtos;

public sealed record RegisterRequest(
    [Required(ErrorMessage = "required"), EmailAddress(ErrorMessage = "must be a valid email address"), StringLength(255, ErrorMessage = "at most 255 chars")] string Email,
    [Required(ErrorMessage = "required"), StringLength(72, MinimumLength = 6, ErrorMessage = "must be 6..72 chars")] string Password,
    [Required(ErrorMessage = "required"), StringLength(255, MinimumLength = 2, ErrorMessage = "must be 2..255 chars")] string FullName);
public sealed record LoginRequest(
    [Required(ErrorMessage = "required"), StringLength(255, ErrorMessage = "at most 255 chars")] string Email,
    [Required(ErrorMessage = "required"), StringLength(72, ErrorMessage = "at most 72 chars")] string Password,
    [StringLength(128, ErrorMessage = "at most 128 chars")] string? DeviceId);
public sealed record RefreshRequest([Required(ErrorMessage = "required")] string RefreshToken);
public sealed record LogoutRequest([Required(ErrorMessage = "required")] string RefreshToken);
public sealed record ForgotPasswordRequest([Required(ErrorMessage = "required"), EmailAddress(ErrorMessage = "must be a valid email address")] string Email);
public sealed record ResetPasswordRequest(
    [Required(ErrorMessage = "required")] string Token,
    [Required(ErrorMessage = "required"), StringLength(72, MinimumLength = 6, ErrorMessage = "must be 6..72 chars")] string NewPassword);
public sealed record ChangePasswordRequest(
    [Required(ErrorMessage = "required")] string CurrentPassword,
    [Required(ErrorMessage = "required"), StringLength(72, MinimumLength = 6, ErrorMessage = "must be 6..72 chars")] string NewPassword);
public sealed record UpdateMeRequest(
    [StringLength(255, MinimumLength = 2, ErrorMessage = "must be 2..255 chars")] string? FullName,
    [RegularExpression(@"^(\+?[0-9]{8,15})?$", ErrorMessage = "invalid phone format")] string? Phone);
public sealed record DeleteMeRequest([Required(ErrorMessage = "required")] string Password);

public sealed record TokenResponse(string AccessToken, string RefreshToken, string TokenType, long ExpiresIn);
public sealed record UserResponse(Guid Id, string Email, string FullName, string? Phone,
    string Role, bool Active, DateTime CreatedAt, DateTime UpdatedAt);
public sealed record LoginResponse(string AccessToken, string RefreshToken, string TokenType,
    long ExpiresIn, UserResponse User);
public sealed record SessionResponse(Guid Id, string? UserAgent, DateTime? LastUsedAt,
    DateTime CreatedAt, bool IsCurrent);
public sealed record NotificationPrefsResponse(bool BookingReminders, bool PromoOffers);
public sealed record UpdatePrefsRequest(bool? BookingReminders, bool? PromoOffers);
