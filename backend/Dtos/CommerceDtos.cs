using System.ComponentModel.DataAnnotations;

namespace Cinema.Api.Dtos;

public sealed record ComboResponse(Guid Id, string Name, string? Description, long Price,
    string? ImageUrl, bool Active, DateTime CreatedAt, DateTime UpdatedAt);
public sealed record ComboRequest(
    [Required(ErrorMessage = "required"), StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string Name,
    [StringLength(2000, ErrorMessage = "max 2000 chars")] string? Description,
    [Range(0, long.MaxValue, ErrorMessage = "must be >= 0")] long Price,
    [StringLength(1024, ErrorMessage = "max 1024 chars")] string? ImageUrl, bool? Active);
public sealed record ComboOrderItemRequest(Guid ComboId,
    [Range(1, 100, ErrorMessage = "must be 1..100")] int Quantity);
public sealed record ComboOrderRequest(Guid? BookingId,
    [Required(ErrorMessage = "required"), MinLength(1, ErrorMessage = "required")] List<ComboOrderItemRequest> Items);
public sealed record ComboOrderItemResponse(Guid ComboId, string ComboName, int Quantity, long UnitPrice);
public sealed record ComboOrderResponse(Guid Id, Guid? BookingId, string Status, long Total, string SoldChannel,
    List<ComboOrderItemResponse> Items, DateTime CreatedAt);
public sealed record CounterComboRequest(
    [Required(ErrorMessage = "required"), MinLength(1, ErrorMessage = "required")] List<ComboOrderItemRequest> Items,
    [RegularExpression("^(cash|pos)$", ErrorMessage = "must be cash or pos")] string? PayMethod,
    [StringLength(255, ErrorMessage = "at most 255 chars")] string? CustomerName);

public sealed record ArticleResponse(Guid Id, string Title, string Slug, string? Summary,
    string? ThumbnailUrl, string Content, string Type, string Status, long Views,
    DateTime CreatedAt, DateTime UpdatedAt);
public sealed record ArticleRequest(
    [StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string? Title,
    [StringLength(500, ErrorMessage = "max 500 chars")] string? Summary,
    [StringLength(1024, ErrorMessage = "max 1024 chars")] string? ThumbnailUrl,
    string? Content,
    [RegularExpression("^(news|promotion)$", ErrorMessage = "must be news or promotion")] string? Type,
    [RegularExpression("^(draft|published|hidden)$", ErrorMessage = "unknown status")] string? Status);

public sealed record PricingRuleResponse(Guid Id, string Name, short? DayOfWeek, string? StartTime,
    string? EndTime, string? SpecificDate, string AdjustKind, int AdjustValue,
    int Priority, bool Active);
public sealed record PricingRuleRequest(
    [StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string? Name,
    [Range(0, 6, ErrorMessage = "must be 0..6")] short? DayOfWeek,
    string? StartTime, string? EndTime,
    [RegularExpression(@"^\d{4}-\d{2}-\d{2}$", ErrorMessage = "must match yyyy-MM-dd")] string? SpecificDate,
    [RegularExpression("^(percent|fixed)$", ErrorMessage = "must be percent or fixed")] string? AdjustKind,
    long? AdjustValue,
    [Range(0, int.MaxValue, ErrorMessage = "must be >= 0")] int? Priority, bool? Active);

public sealed record DiscountResponse(Guid Id, string Code, string? Description, string Kind, long Value,
    long? MaxDiscount, long MinOrder, DateTime? StartsAt, DateTime? EndsAt, int? MaxUses,
    int UsedCount, bool Active, Guid? CampaignId);
public sealed record DiscountRequest(
    [StringLength(64, ErrorMessage = "at most 64 chars")] string? Code,
    [StringLength(2000, ErrorMessage = "max 2000 chars")] string? Description,
    string? Kind,
    [Range(1, long.MaxValue, ErrorMessage = "must be >= 1")] long? Value,
    long? MaxDiscount,
    [Range(0, long.MaxValue, ErrorMessage = "must be >= 0")] long? MinOrder,
    DateTime? StartsAt, DateTime? EndsAt,
    [Range(1, int.MaxValue, ErrorMessage = "must be > 0")] int? MaxUses, bool? Active);

public sealed record CampaignResponse(Guid Id, string Name, string? Description, DateTime StartsAt,
    DateTime EndsAt, bool Active, int PerUserLimit, DateTime CreatedAt, DateTime UpdatedAt);
public sealed record CampaignRequest(
    [StringLength(255, MinimumLength = 1, ErrorMessage = "must be 1..255 chars")] string? Name,
    [StringLength(2000, ErrorMessage = "max 2000 chars")] string? Description,
    DateTime? StartsAt, DateTime? EndsAt, bool? Active,
    [Range(1, int.MaxValue, ErrorMessage = "must be >= 1")] int? PerUserLimit);
