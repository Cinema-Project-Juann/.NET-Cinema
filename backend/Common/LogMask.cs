namespace Cinema.Api.Common;

// Keep personal data out of plain-text logs: "nguyen.van.a@gmail.com" -> "n***@gmail.com".
public static class LogMask
{
    public static string Email(string? email)
    {
        if (string.IsNullOrWhiteSpace(email)) return "(empty)";
        var at = email.IndexOf('@');
        return at <= 0 ? "***" : email[0] + "***" + email[at..];
    }
}
