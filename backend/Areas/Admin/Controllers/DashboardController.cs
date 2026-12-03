using Cinema.Api.Controllers.Web;
using Cinema.Api.Data;
using Cinema.Api.Middleware;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Cinema.Api.Areas.Admin.Controllers;

[Area("Admin")]
[Route("admin")]
[Authorize(AuthenticationSchemes = WebAuth.Scheme, Roles = "admin,staff")]
public sealed class DashboardController : WebController
{
    private readonly CinemaDbContext _db;
    public DashboardController(CinemaDbContext db) => _db = db;

    public sealed record UpcomingShowtime(Guid Id, DateTime StartAt, string MovieTitle, string AgeRating,
        string HallName, string Status, int SeatsSold, int SeatsTotal);

    [HttpGet("")]
    public async Task<IActionResult> Index()
    {
        var now = DateTime.UtcNow;
        // LINQ over navigation properties: Showtime -> Movie / Hall become JOINs and the
        // Showtime -> ShowtimeSeats collection is aggregated inside the same SQL query.
        ViewData["Upcoming"] = await _db.Showtimes.AsNoTracking()
            .Where(s => s.DeletedAt == null && s.Status == "open" && s.StartAt > now)
            .OrderBy(s => s.StartAt)
            .Take(5)
            .Select(s => new UpcomingShowtime(s.Id, s.StartAt, s.Movie!.Title, s.Movie.AgeRating,
                s.Hall!.Name, s.Status,
                s.ShowtimeSeats.Count(x => x.Status == "sold"),
                s.ShowtimeSeats.Count()))
            .ToListAsync();
        return View();
    }
}
