using Cinema.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Cinema.Api.Data;

// Entity Framework Core database context for Cinema API with Code-First migrations.
public sealed class CinemaDbContext : DbContext
{
    public const string MigrationsHistoryTable = "__EFMigrationsHistory";

    public CinemaDbContext(DbContextOptions<CinemaDbContext> options) : base(options) { }

    public DbSet<User> Users => Set<User>();
    public DbSet<RefreshToken> RefreshTokens => Set<RefreshToken>();
    public DbSet<PasswordResetToken> PasswordResetTokens => Set<PasswordResetToken>();
    public DbSet<Movie> Movies => Set<Movie>();
    public DbSet<Hall> Halls => Set<Hall>();
    public DbSet<Seat> Seats => Set<Seat>();
    public DbSet<Showtime> Showtimes => Set<Showtime>();
    public DbSet<ShowtimeSeat> ShowtimeSeats => Set<ShowtimeSeat>();
    public DbSet<SeatBasePrice> SeatBasePrices => Set<SeatBasePrice>();
    public DbSet<PricingRule> PricingRules => Set<PricingRule>();
    public DbSet<Booking> Bookings => Set<Booking>();
    public DbSet<BookingSeat> BookingSeats => Set<BookingSeat>();
    public DbSet<Ticket> Tickets => Set<Ticket>();
    public DbSet<Payment> Payments => Set<Payment>();
    public DbSet<AuditLog> AuditLogs => Set<AuditLog>();
    public DbSet<BatchJob> BatchJobs => Set<BatchJob>();
    public DbSet<DailyAggregate> DailyAggregates => Set<DailyAggregate>();
    public DbSet<ConcessionItem> ConcessionItems => Set<ConcessionItem>();
    public DbSet<ComboOrder> ComboOrders => Set<ComboOrder>();
    public DbSet<ComboOrderItem> ComboOrderItems => Set<ComboOrderItem>();
    public DbSet<Article> Articles => Set<Article>();
    public DbSet<NotificationPreference> NotificationPreferences => Set<NotificationPreference>();
    public DbSet<Campaign> Campaigns => Set<Campaign>();
    public DbSet<DiscountCode> DiscountCodes => Set<DiscountCode>();
    public DbSet<CampaignCombo> CampaignCombos => Set<CampaignCombo>();
    public DbSet<CampaignArticle> CampaignArticles => Set<CampaignArticle>();
    public DbSet<DiscountRedemption> DiscountRedemptions => Set<DiscountRedemption>();

    protected override void OnModelCreating(ModelBuilder b)
    {
        foreach (var e in b.Model.GetEntityTypes())
        {
            e.SetTableName(Snake(e.GetTableName()!));
            foreach (var p in e.GetProperties()) p.SetColumnName(Snake(p.Name));
        }

        GuidKey<User>(b, "users");
        GuidKey<RefreshToken>(b, "refresh_tokens");
        GuidKey<PasswordResetToken>(b, "password_reset_tokens");
        GuidKey<Movie>(b, "movies");
        GuidKey<Hall>(b, "halls");
        GuidKey<Seat>(b, "seats");
        GuidKey<Showtime>(b, "showtimes");
        GuidKey<ShowtimeSeat>(b, "showtime_seats");
        GuidKey<PricingRule>(b, "pricing_rules");
        GuidKey<Booking>(b, "bookings");
        GuidKey<BookingSeat>(b, "booking_seats");
        GuidKey<Ticket>(b, "tickets");
        GuidKey<Payment>(b, "payments");
        GuidKey<AuditLog>(b, "audit_logs");
        GuidKey<BatchJob>(b, "batch_jobs");
        GuidKey<DailyAggregate>(b, "daily_aggregates");
        GuidKey<ConcessionItem>(b, "concession_items");
        GuidKey<ComboOrder>(b, "combo_orders");
        GuidKey<ComboOrderItem>(b, "combo_order_items");
        GuidKey<Article>(b, "articles");
        GuidKey<NotificationPreference>(b, "notification_preferences");
        GuidKey<Campaign>(b, "campaigns");
        GuidKey<DiscountCode>(b, "discount_codes");
        GuidKey<DiscountRedemption>(b, "discount_redemptions");

        b.Entity<SeatBasePrice>().ToTable("seat_base_prices").HasKey(x => x.SeatType);
        b.Entity<CampaignCombo>().ToTable("campaign_combos").HasKey(x => new { x.CampaignId, x.ComboId });
        b.Entity<CampaignArticle>().ToTable("campaign_articles").HasKey(x => new { x.CampaignId, x.ArticleId });

        // Business unique keys (mirror Go partial unique indexes).
        b.Entity<User>().HasIndex(x => x.Email).IsUnique()
            .HasFilter("deleted_at IS NULL");
        b.Entity<PasswordResetToken>().HasIndex(x => x.TokenHash).IsUnique();
        b.Entity<Movie>().HasIndex(x => new { x.Status });
        b.Entity<Hall>().HasIndex(x => x.Name).IsUnique()
            .HasFilter("deleted_at IS NULL");
        b.Entity<Seat>().HasIndex(x => new { x.HallId, x.RowLabel, x.ColNumber }).IsUnique();
        b.Entity<ShowtimeSeat>().HasIndex(x => new { x.ShowtimeId, x.SeatId }).IsUnique();
        b.Entity<Booking>().HasIndex(x => x.PaymentId).IsUnique()
            .HasFilter("payment_id IS NOT NULL");
        b.Entity<Booking>().HasIndex(x => new { x.UserId, x.ShowtimeId }).IsUnique()
            .HasFilter("status = 'pending'");
        b.Entity<Booking>().HasIndex(x => x.IdempotencyKey).IsUnique()
            .HasFilter("status = 'pending' AND idempotency_key IS NOT NULL");
        b.Entity<BookingSeat>().HasIndex(x => new { x.BookingId, x.ShowtimeSeatId }).IsUnique();
        b.Entity<Ticket>().HasIndex(x => x.ShowtimeSeatId).IsUnique();
        b.Entity<Ticket>().HasIndex(x => x.Code).IsUnique();
        b.Entity<Payment>().HasIndex(x => new { x.Provider, x.TxnRef }).IsUnique();
        b.Entity<Payment>().HasIndex(x => x.BookingId).IsUnique()
            .HasFilter("status = 'paid'");
        b.Entity<DailyAggregate>().HasIndex(x => x.ReportDate).IsUnique();
        b.Entity<Article>().HasIndex(x => x.Slug).IsUnique()
            .HasFilter("deleted_at IS NULL");
        b.Entity<NotificationPreference>().HasIndex(x => x.UserId).IsUnique();
        b.Entity<DiscountCode>().HasIndex(x => x.Code).IsUnique()
            .HasFilter("deleted_at IS NULL");
        b.Entity<DiscountRedemption>().HasIndex(x => new { x.UserId, x.DiscountCodeId }).IsUnique();

        // jsonb columns.
        b.Entity<Hall>().Property(x => x.AisleAfterCols).HasColumnType("jsonb");
        b.Entity<Payment>().Property(x => x.ProviderData).HasColumnType("jsonb");
        b.Entity<AuditLog>().Property(x => x.BeforeJson).HasColumnType("jsonb");
        b.Entity<AuditLog>().Property(x => x.AfterJson).HasColumnType("jsonb");
        b.Entity<DailyAggregate>().Property(x => x.Breakdown).HasColumnType("jsonb");

        ConfigureRelationships(b);
    }

    // Foreign keys + navigation properties. Business rows are soft-deleted
    // (deleted_at), so parents use Restrict: a hard delete of a referenced row is
    // a bug and must fail instead of silently cascading. Pure child/link rows
    // (seats of a hall, items of an order, campaign links) cascade with their parent.
    //
    // booking_seats/tickets -> showtime_seats intentionally has no FK: hall layout
    // edits regenerate showtime_seats while expired orders keep their snapshot
    // (seat type + price), guarded in HallService/ShowService.
    private static void ConfigureRelationships(ModelBuilder b)
    {
        // ---- auth ----
        b.Entity<RefreshToken>().HasOne(x => x.User).WithMany(u => u.RefreshTokens)
            .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<PasswordResetToken>().HasOne(x => x.User).WithMany()
            .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<NotificationPreference>().HasOne(x => x.User).WithMany()
            .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Cascade);

        // ---- catalog ----
        b.Entity<Seat>().HasOne(x => x.Hall).WithMany(h => h.Seats)
            .HasForeignKey(x => x.HallId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<Showtime>().HasOne(x => x.Movie).WithMany(m => m.Showtimes)
            .HasForeignKey(x => x.MovieId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<Showtime>().HasOne(x => x.Hall).WithMany(h => h.Showtimes)
            .HasForeignKey(x => x.HallId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<ShowtimeSeat>().HasOne(x => x.Showtime).WithMany(s => s.ShowtimeSeats)
            .HasForeignKey(x => x.ShowtimeId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<ShowtimeSeat>().HasOne(x => x.Seat).WithMany()
            .HasForeignKey(x => x.SeatId).OnDelete(DeleteBehavior.Restrict);

        // ---- booking & payment ----
        b.Entity<Booking>().HasOne(x => x.User).WithMany(u => u.Bookings)
            .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<Booking>().HasOne(x => x.Showtime).WithMany(s => s.Bookings)
            .HasForeignKey(x => x.ShowtimeId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<Booking>().HasOne(x => x.DiscountCode).WithMany()
            .HasForeignKey(x => x.DiscountCodeId).OnDelete(DeleteBehavior.SetNull);
        b.Entity<BookingSeat>().HasOne(x => x.Booking).WithMany(o => o.BookingSeats)
            .HasForeignKey(x => x.BookingId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<Ticket>().HasOne(x => x.Booking).WithMany(o => o.Tickets)
            .HasForeignKey(x => x.BookingId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<Payment>().HasOne(x => x.Booking).WithMany(o => o.Payments)
            .HasForeignKey(x => x.BookingId).OnDelete(DeleteBehavior.Restrict);

        // ---- concessions ----
        b.Entity<ComboOrder>().HasOne(x => x.User).WithMany()
            .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<ComboOrder>().HasOne(x => x.Booking).WithMany()
            .HasForeignKey(x => x.BookingId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<ComboOrderItem>().HasOne(x => x.ComboOrder).WithMany(o => o.Items)
            .HasForeignKey(x => x.ComboOrderId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<ComboOrderItem>().HasOne(x => x.Combo).WithMany()
            .HasForeignKey(x => x.ComboId).OnDelete(DeleteBehavior.Restrict);

        // ---- content & promotions ----
        b.Entity<Article>().HasOne(x => x.Author).WithMany()
            .HasForeignKey(x => x.AuthorId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<DiscountCode>().HasOne(x => x.Campaign).WithMany(c => c.DiscountCodes)
            .HasForeignKey(x => x.CampaignId).OnDelete(DeleteBehavior.SetNull);
        b.Entity<CampaignCombo>().HasOne(x => x.Campaign).WithMany(c => c.CampaignCombos)
            .HasForeignKey(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<CampaignCombo>().HasOne(x => x.Combo).WithMany()
            .HasForeignKey(x => x.ComboId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<CampaignArticle>().HasOne(x => x.Campaign).WithMany(c => c.CampaignArticles)
            .HasForeignKey(x => x.CampaignId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<CampaignArticle>().HasOne(x => x.Article).WithMany()
            .HasForeignKey(x => x.ArticleId).OnDelete(DeleteBehavior.Cascade);
        b.Entity<DiscountRedemption>().HasOne(x => x.User).WithMany()
            .HasForeignKey(x => x.UserId).OnDelete(DeleteBehavior.Restrict);
        b.Entity<DiscountRedemption>().HasOne(x => x.DiscountCode).WithMany()
            .HasForeignKey(x => x.DiscountCodeId).OnDelete(DeleteBehavior.Restrict);
    }

    private static void GuidKey<T>(ModelBuilder b, string table) where T : class
    {
        var e = b.Entity<T>();
        e.ToTable(table);
        e.Property<Guid>("Id").ValueGeneratedNever();
    }

    private static string Snake(string name)
    {
        var sb = new System.Text.StringBuilder();
        for (var i = 0; i < name.Length; i++)
        {
            var c = name[i];
            if (char.IsUpper(c)) { if (i > 0) sb.Append('_'); sb.Append(char.ToLowerInvariant(c)); }
            else sb.Append(c);
        }
        return sb.ToString();
    }
}
