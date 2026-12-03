using System.ComponentModel.DataAnnotations;
using Cinema.Api.Common;
using Cinema.Api.Dtos;

namespace Cinema.Api.ViewModels;

// Create/Edit movie form (Areas/Admin/Views/MovieManagement/Form.cshtml).
// Annotations validate on the server (ModelState); the same business rules are
// enforced again in CatalogService so the JSON API and the MVC form agree.
public sealed class MovieFormViewModel
{
    public Guid? Id { get; set; }

    [Required(ErrorMessage = "v.required")]
    [StringLength(255, ErrorMessage = "v.max255")]
    public string Title { get; set; } = "";

    [Required(ErrorMessage = "v.required")]
    [StringLength(100, ErrorMessage = "v.max100")]
    public string Genre { get; set; } = "";

    [Required(ErrorMessage = "v.required")]
    [Range(1, 600, ErrorMessage = "v.duration")]
    public int? Duration { get; set; }

    [Required(ErrorMessage = "v.required")]
    [StringLength(255, ErrorMessage = "v.max255")]
    public string Director { get; set; } = "";

    [Required(ErrorMessage = "v.required")]
    [RegularExpression("^(P|K|T13|T16|T18)$", ErrorMessage = "v.invalidOption")]
    public string AgeRating { get; set; } = "P";

    [Required(ErrorMessage = "v.required")]
    [RegularExpression("^(draft|coming_soon|showing|ended)$", ErrorMessage = "v.invalidOption")]
    public string Status { get; set; } = "draft";

    [Required(ErrorMessage = "v.required")]
    [DataType(DataType.Date)]
    public DateOnly? ReleaseDate { get; set; }

    [StringLength(2000, ErrorMessage = "v.max2000")]
    public string? Cast { get; set; }

    [StringLength(5000, ErrorMessage = "v.max5000")]
    public string? Description { get; set; }

    [MediaUrl(ErrorMessage = "v.mediaUrl")]
    public string? PosterUrl { get; set; }

    [MediaUrl(ErrorMessage = "v.mediaUrl")]
    public string? BackdropUrl { get; set; }

    [MediaUrl(ErrorMessage = "v.mediaUrl")]
    public string? TrailerUrl { get; set; }

    // Optional file uploads; when present they replace the URL fields.
    public IFormFile? PosterFile { get; set; }
    public IFormFile? BackdropFile { get; set; }

    public static readonly string[] AgeRatings = ["P", "K", "T13", "T16", "T18"];
    public static readonly string[] Statuses = ["draft", "coming_soon", "showing", "ended"];

    public static MovieFormViewModel From(MovieResponse m) => new()
    {
        Id = m.Id,
        Title = m.Title,
        Genre = m.Genre,
        Duration = m.Duration,
        Director = m.Director,
        AgeRating = m.AgeRating,
        Status = m.Status,
        ReleaseDate = DateOnly.TryParse(m.ReleaseDate, out var d) ? d : null,
        Cast = m.Cast,
        Description = m.Description,
        PosterUrl = m.PosterUrl,
        BackdropUrl = m.BackdropUrl,
        TrailerUrl = m.TrailerUrl,
    };

    public MovieRequest ToRequest() => new(
        Title.Trim(), Genre.Trim(), Duration ?? 0, Director.Trim(),
        Blank(Description), Blank(PosterUrl), Blank(BackdropUrl), Blank(TrailerUrl),
        Blank(Cast), AgeRating, ReleaseDate?.ToString("yyyy-MM-dd") ?? "", Status);

    private static string? Blank(string? s) => string.IsNullOrWhiteSpace(s) ? null : s.Trim();
}

// List page state (search + status filter + paging), bound from the query string.
public sealed class MovieListViewModel
{
    public IReadOnlyList<MovieResponse> Items { get; init; } = [];
    public PagerModel Pager { get; init; } = new();
    public string? Search { get; init; }
    public string? Status { get; init; }
}
