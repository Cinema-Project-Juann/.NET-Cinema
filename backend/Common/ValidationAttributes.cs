using System.ComponentModel.DataAnnotations;

namespace Cinema.Api.Common;

// Image/trailer links: an absolute http(s) URL, or a file uploaded to this
// server (/media/<name>, as returned by POST /api/v1/admin/uploads/poster).
[AttributeUsage(AttributeTargets.Property | AttributeTargets.Parameter | AttributeTargets.Field)]
public sealed class MediaUrlAttribute : ValidationAttribute
{
    public const int MaxLength = 512;

    public MediaUrlAttribute() : base("must be an http(s) URL or an uploaded /media/ path") { }

    public override bool IsValid(object? value) => value is not string s || s.Length == 0 || IsMediaUrl(s);

    public static bool IsMediaUrl(string s)
    {
        if (s.Length > MaxLength) return false;
        if (s.StartsWith("/media/", StringComparison.Ordinal))
            return !s.Contains("..", StringComparison.Ordinal) && !s.Contains('\\');
        return Uri.TryCreate(s, UriKind.Absolute, out var u)
            && (u.Scheme == Uri.UriSchemeHttp || u.Scheme == Uri.UriSchemeHttps);
    }
}
