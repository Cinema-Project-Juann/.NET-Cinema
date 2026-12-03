using System.ComponentModel.DataAnnotations;
using Cinema.Api.Common;

namespace Cinema.Api.Dtos;

// Mirrors Go internal/dto movie/showtime/hall/pricing shapes (snake_case via JSON policy).
public sealed record MovieRequest(
    [Required(ErrorMessage = "required"), StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string Title,
    [Required(ErrorMessage = "required"), StringLength(100, MinimumLength = 1, ErrorMessage = "must be 1..100 chars")] string Genre,
    [Range(1, 600, ErrorMessage = "must be 1..600 minutes")] int Duration,
    [Required(ErrorMessage = "required"), StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string Director,
    [StringLength(5000, ErrorMessage = "at most 5000 chars")] string? Description,
    [MediaUrl] string? PosterUrl,
    [MediaUrl] string? BackdropUrl,
    [MediaUrl] string? TrailerUrl,
    [StringLength(2000, ErrorMessage = "at most 2000 chars")] string? Cast,
    [RegularExpression("^(P|K|T13|T16|T18)$", ErrorMessage = "must be one of P K T13 T16 T18")] string? AgeRating,
    [Required(ErrorMessage = "required"), RegularExpression(@"^\d{4}-\d{2}-\d{2}$", ErrorMessage = "must match format yyyy-MM-dd")] string ReleaseDate,
    [Required(ErrorMessage = "required"), RegularExpression("^(draft|coming_soon|showing|ended)$", ErrorMessage = "unknown status")] string Status);

public sealed record MovieResponse(Guid Id, string Title, string Genre, int Duration, string Director,
    string? Description, string? PosterUrl, string? BackdropUrl, string? TrailerUrl,
    string? Cast, string AgeRating, string ReleaseDate, string Status,
    DateTime CreatedAt, DateTime UpdatedAt);

public sealed record ShowtimeRequest(Guid MovieId, Guid HallId, DateTime StartAt,
    [RegularExpression("^(open|closed)$", ErrorMessage = "must be open or closed")] string? Status);

public sealed record ShowtimeResponse(Guid Id, Guid MovieId, string MovieTitle, string AgeRating,
    Guid HallId, string HallName, DateTime StartAt, DateTime EndAt, string Status,
    DateTime CreatedAt, DateTime UpdatedAt);

public sealed record ShowtimeListItem(Guid Id, Guid MovieId, string MovieTitle, string AgeRating,
    Guid HallId, string HallName, DateTime StartAt, DateTime EndAt, string Status, long? FromPrice);

public sealed record SeatMapSeat(Guid Id, Guid? ShowtimeSeatId, string Label, string RowLabel,
    int ColNumber, string SeatType, bool IsGap, int ColSpan, string Status, long Price);

public sealed record SeatMapResponse(Guid ShowtimeId, Guid MovieId, string MovieTitle, string AgeRating,
    Guid HallId, string HallName, DateTime StartAt, DateTime EndAt, string Status,
    string ScreenPosition, List<int> AisleAfterCols, Dictionary<string, long> Prices,
    List<SeatMapSeat> Seats);

public sealed record HallResponse(Guid Id, string Name, int Rows, int SeatsPerRow,
    string ScreenPosition, List<int> AisleAfterCols, bool Active);

public sealed record HallRequest(
    [Required(ErrorMessage = "required"), StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string Name, string? Template, int Rows, int SeatsPerRow,
    Dictionary<string, List<string>>? SeatTypes, List<string>? Gaps, List<string>? Spans,
    [RegularExpression("^(front|back)$", ErrorMessage = "must be front or back")] string? ScreenPosition,
    List<int>? AisleAfterCols, bool? Active);

public sealed record UpdateHallRequest(
    [StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string? Name,
    [RegularExpression("^(front|back)$", ErrorMessage = "must be front or back")] string? ScreenPosition,
    List<int>? AisleAfterCols, bool? Active);

public sealed record CloneHallRequest([Required(ErrorMessage = "required"), StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string Name);
public sealed record SeatSelector(List<string>? Labels, List<string>? Rows, List<int>? Cols, string? Range);
public sealed record SeatChange(SeatSelector Selector, string? SeatType, bool? IsGap);
public sealed record BulkSeatUpdateRequest(
    [Required(ErrorMessage = "required"), MinLength(1, ErrorMessage = "must have 1..50 changes"), MaxLength(50, ErrorMessage = "must have 1..50 changes")] List<SeatChange> Changes);
public sealed record SeatUpdateRequest(string? SeatType, bool? IsGap);
public sealed record MergeSeatsRequest([Required(ErrorMessage = "required")] string LeftLabel, [Required(ErrorMessage = "required")] string RightLabel);
public sealed record SplitSeatRequest([Required(ErrorMessage = "required")] string Label);
public sealed record AddSeatRequest([Required(ErrorMessage = "required")] string RowLabel, string? SeatType);
public sealed record HallTemplateResponse(string Name, int Rows, int SeatsPerRow,
    int SeatCount, Dictionary<string, int> SeatCountByType);

public sealed record SeatResponse(Guid Id, Guid HallId, string Label, string RowLabel,
    int ColNumber, string SeatType, bool IsGap, int ColSpan);

public sealed record BasePriceResponse(string SeatType, long Price);
public sealed record BasePriceRequest([Required(ErrorMessage = "required")] Dictionary<string, long> Prices);
public sealed record AppliedRuleResponse(Guid RuleId, string Name, string AdjustKind, int AdjustValue);
public sealed record PricingQuoteResponse(long Base, List<AppliedRuleResponse> Applied, long Final);

public static class SeatLabels
{
    public static string Label(string row, int col) => row + col;
    public static string RowLabel(int n)
    {
        var s = "";
        while (n > 0) { n--; s = (char)('A' + n % 26) + s; n /= 26; }
        return s;
    }
}
