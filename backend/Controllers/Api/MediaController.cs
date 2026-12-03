using Cinema.Api.Common;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Cinema.Api.Controllers.Api;

[Authorize(Roles = "admin,staff")]
public sealed class MediaController : ApiController
{
    private readonly MediaStorage _media;
    public MediaController(MediaStorage media) => _media = media;

    /// <summary>Upload a poster/backdrop image (jpg/png/webp, max 5 MB).</summary>
    /// <remarks>Returns an absolute URL so both the React site and the MVC console can display it.</remarks>
    [HttpPost("/api/v1/admin/uploads/poster")]
    [RequestSizeLimit(MediaStorage.MaxBytes)]
    public async Task<IActionResult> UploadPoster(IFormFile file)
    {
        var path = await _media.SaveImageAsync(file, User.FindFirst("uid")?.Value);
        return CreatedData(new { url = $"{Request.Scheme}://{Request.Host}{path}" });
    }
}
