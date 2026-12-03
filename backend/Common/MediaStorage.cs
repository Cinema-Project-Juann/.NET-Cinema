namespace Cinema.Api.Common;

// Secure image upload shared by the JSON API and the MVC movie form:
// whitelist extension, size limit, magic-byte check (the real file type, not
// the client-supplied name/Content-Type) and a server-generated file name.
public sealed class MediaStorage
{
    public const long MaxBytes = 5 * 1024 * 1024;
    public static readonly IReadOnlySet<string> AllowedExtensions =
        new HashSet<string> { ".jpg", ".jpeg", ".png", ".webp" };

    private readonly IWebHostEnvironment _env;
    private readonly ILogger<MediaStorage> _log;
    public MediaStorage(IWebHostEnvironment env, ILogger<MediaStorage> log) { _env = env; _log = log; }

    /// <returns>Site-relative path, e.g. /media/3f2c....jpg</returns>
    public async Task<string> SaveImageAsync(IFormFile? file, string? uploadedBy)
    {
        if (file is null || file.Length == 0)
            throw ApiException.Validation(new() { ["file"] = "required" });
        if (file.Length > MaxBytes)
            throw ApiException.Validation(new() { ["file"] = "max 5 MB" });
        var ext = Path.GetExtension(file.FileName).ToLowerInvariant();
        if (!AllowedExtensions.Contains(ext))
        {
            _log.LogWarning("Upload rejected (extension {Ext}) by {User}", ext, uploadedBy);
            throw ApiException.BadRequest("only jpg/png/webp images", "bad_image");
        }
        using var ms = new MemoryStream();
        await file.CopyToAsync(ms);
        var bytes = ms.ToArray();
        if (!LooksLikeImage(ext, bytes))
        {
            _log.LogWarning("Upload rejected (content is not a {Ext} image) by {User}", ext, uploadedBy);
            throw ApiException.BadRequest("not a real image", "bad_image");
        }

        var dir = Path.Combine(_env.WebRootPath ?? Path.Combine(_env.ContentRootPath, "wwwroot"), "media");
        Directory.CreateDirectory(dir);
        var name = Guid.NewGuid().ToString("N") + ext;
        await File.WriteAllBytesAsync(Path.Combine(dir, name), bytes);
        _log.LogInformation("Image uploaded {File} ({Bytes} bytes) by {User}", name, bytes.Length, uploadedBy);
        return "/media/" + name;
    }

    public static bool LooksLikeImage(string ext, byte[] b) => ext switch
    {
        ".jpg" or ".jpeg" => b.Length > 3 && b[0] == 0xFF && b[1] == 0xD8 && b[2] == 0xFF,
        ".png" => b.Length > 8 && b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47,
        ".webp" => b.Length > 12 && b[0] == 'R' && b[1] == 'I' && b[2] == 'F' && b[3] == 'F'
                   && b[8] == 'W' && b[9] == 'E' && b[10] == 'B' && b[11] == 'P',
        _ => false,
    };
}
