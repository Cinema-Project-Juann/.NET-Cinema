using System.Text.Json.Serialization;

namespace Cinema.Api.Models;

// Auth entities: users, refresh tokens (rotating families), password reset tokens.
// Schema is created and versioned by the EF Core migrations in /Migrations.
public sealed class User
{
    public Guid Id { get; set; }
    public string Email { get; set; } = "";
    public string Password { get; set; } = "";
    public string FullName { get; set; } = "";
    public string? Phone { get; set; }
    public string Role { get; set; } = "customer";
    public bool Active { get; set; } = true;
    public int AcceptedTermsVersion { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime UpdatedAt { get; set; }
    public DateTime? DeletedAt { get; set; }

    // Navigation properties (relationships configured in CinemaDbContext).
    [JsonIgnore] public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
    [JsonIgnore] public ICollection<RefreshToken> RefreshTokens { get; set; } = new List<RefreshToken>();
}

public sealed class RefreshToken
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public Guid FamilyId { get; set; }
    public DateTime ExpiresAt { get; set; }
    public DateTime? UsedAt { get; set; }
    public DateTime? RevokedAt { get; set; }
    public string DeviceId { get; set; } = "";
    public string? UserAgent { get; set; }
    public DateTime? LastUsedAt { get; set; }
    public DateTime CreatedAt { get; set; }

    // Navigation properties (relationships configured in CinemaDbContext).
    [JsonIgnore] public User? User { get; set; }
}

public sealed class PasswordResetToken
{
    public Guid Id { get; set; }
    public Guid UserId { get; set; }
    public string TokenHash { get; set; } = "";
    public DateTime ExpiresAt { get; set; }
    public DateTime? UsedAt { get; set; }
    public DateTime CreatedAt { get; set; }

    // Navigation properties (relationships configured in CinemaDbContext).
    [JsonIgnore] public User? User { get; set; }
}
