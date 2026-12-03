using System.ComponentModel.DataAnnotations;

namespace Cinema.Api.Dtos;

public sealed record HoldRequest(Guid ShowId,
    [Required(ErrorMessage = "required"), MinLength(1, ErrorMessage = "required")] List<Guid> SeatIds,
    [StringLength(128, ErrorMessage = "at most 128 chars")] string? IdempotencyKey);
public sealed record InitRequest(Guid ShowId);
public sealed record InitResponse(Guid BookingId, Guid ShowtimeId, DateTime ExpiresAt, long TtlSeconds, bool Reused);
public sealed record RefreshResponse(Guid BookingId, DateTime ExpiresAt);
public sealed record HeldSeat(Guid ShowtimeSeatId, string Label, string RowLabel, int ColNumber, string SeatType, long Price);
public sealed record HoldResponse(Guid BookingId, Guid ShowtimeId, long TotalAmount,
    DateTime ExpiresAt, List<HeldSeat> Seats, Guid? ReplacedBookingId);
public sealed record PayRequest([StringLength(32, ErrorMessage = "at most 32 chars")] string? Provider);
public sealed record PayResponse(Guid PaymentId, string Provider, string TxnRef, string RedirectUrl, DateTime? ExpiresAt);
public sealed record PaymentSummary(Guid Id, string Provider, string TxnRef, string Status, string? StatusReason,
    long Amount, long? PaidAmount, DateTime? PaidAt, DateTime? RefundedAt);
public sealed record OrderShowtime(Guid MovieId, string MovieTitle, string AgeRating, Guid HallId,
    string HallName, DateTime StartAt, DateTime EndAt, bool Started, bool Ended);
public sealed record OrderStatusResponse(Guid Id, Guid ShowtimeId, string Status, string? StatusReason,
    long TotalAmount, long DiscountAmount, long PayableAmount, DateTime CreatedAt,
    DateTime? ExpiresAt, DateTime? PaidAt, DateTime? CollectedAt,
    PaymentSummary? Payment, OrderShowtime? Showtime);
public sealed record TicketResponse(Guid Id, Guid ShowtimeSeatId, string SeatLabel,
    string SeatType, long Price, string Code, string Status);
public sealed record OrderDetailResponse(Guid Id, Guid ShowtimeId, string Status, string? StatusReason,
    long TotalAmount, long DiscountAmount, long PayableAmount, DateTime CreatedAt,
    DateTime? ExpiresAt, DateTime? PaidAt, DateTime? CollectedAt,
    PaymentSummary? Payment, OrderShowtime? Showtime, List<TicketResponse> Tickets);
public sealed record CounterSellRequest(Guid ShowId,
    [Required(ErrorMessage = "required"), MinLength(1, ErrorMessage = "required")] List<Guid> SeatIds,
    [StringLength(255, ErrorMessage = "at most 255 chars")] string? CustomerName,
    [RegularExpression(@"^(\+?[0-9]{8,15})?$", ErrorMessage = "invalid phone format")] string? CustomerPhone);
public sealed record RedeemRequest(Guid ShowtimeId);
public sealed record RedeemResponse(string Status, Guid? TicketId, Guid? ShowtimeId, string? MovieTitle,
    string? AgeRating, string? HallName, string? SeatLabel, DateTime? StartAt,
    DateTime? CheckinOpensAt, DateTime? CheckinClosesAt);
public sealed record TicketQrResponse(Guid TicketId, string Code, string QrBase64);
public sealed record ApplyDiscountRequest([Required(ErrorMessage = "required"), StringLength(64, ErrorMessage = "at most 64 chars")] string Code);
public sealed record AdminOrderItem(Guid Id, Guid ShowtimeId, string Status, string? StatusReason,
    long TotalAmount, long DiscountAmount, long PayableAmount, DateTime CreatedAt,
    DateTime? ExpiresAt, DateTime? PaidAt, DateTime? CollectedAt,
    PaymentSummary? Payment, OrderShowtime? Showtime,
    string SoldVia, int Seats, object? Customer);
