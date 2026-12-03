using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Cinema.Api.Migrations
{
    /// <summary>
    /// Database-side column DEFAULTs, identical to the original schema
    /// (created_at/updated_at = NOW(), status/active/counters, ...).
    /// The seed SQL in database/seed and raw SQL batch jobs omit these columns
    /// and rely on the database to fill them. They are kept out of the EF model
    /// on purpose: with HasDefaultValue EF would skip an explicit false/0 on
    /// insert and the database default (e.g. TRUE) would win.
    /// </summary>
    public partial class RestoreColumnDefaults : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("""
                ALTER TABLE users ALTER COLUMN role SET DEFAULT 'customer';
                ALTER TABLE users ALTER COLUMN active SET DEFAULT TRUE;
                ALTER TABLE users ALTER COLUMN accepted_terms_version SET DEFAULT 0;
                ALTER TABLE users ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE users ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE refresh_tokens ALTER COLUMN device_id SET DEFAULT '';
                ALTER TABLE refresh_tokens ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE password_reset_tokens ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE movies ALTER COLUMN age_rating SET DEFAULT 'P';
                ALTER TABLE movies ALTER COLUMN status SET DEFAULT 'draft';
                ALTER TABLE movies ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE movies ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE halls ALTER COLUMN screen_position SET DEFAULT 'front';
                ALTER TABLE halls ALTER COLUMN aisle_after_cols SET DEFAULT '[]';
                ALTER TABLE halls ALTER COLUMN active SET DEFAULT TRUE;
                ALTER TABLE halls ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE halls ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE seats ALTER COLUMN seat_type SET DEFAULT 'standard';
                ALTER TABLE seats ALTER COLUMN is_gap SET DEFAULT FALSE;
                ALTER TABLE seats ALTER COLUMN col_span SET DEFAULT 1;
                ALTER TABLE seats ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE seats ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE showtimes ALTER COLUMN status SET DEFAULT 'open';
                ALTER TABLE showtimes ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE showtimes ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE showtime_seats ALTER COLUMN status SET DEFAULT 'available';
                ALTER TABLE showtime_seats ALTER COLUMN version SET DEFAULT 0;
                ALTER TABLE showtime_seats ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE showtime_seats ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE bookings ALTER COLUMN status SET DEFAULT 'pending';
                ALTER TABLE bookings ALTER COLUMN total_amount SET DEFAULT 0;
                ALTER TABLE bookings ALTER COLUMN discount_amount SET DEFAULT 0;
                ALTER TABLE bookings ALTER COLUMN sold_via SET DEFAULT 'online';
                ALTER TABLE bookings ALTER COLUMN finalize_attempts SET DEFAULT 0;
                ALTER TABLE bookings ALTER COLUMN email_attempts SET DEFAULT 0;
                ALTER TABLE bookings ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE bookings ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE booking_seats ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE tickets ALTER COLUMN status SET DEFAULT 'issued';
                ALTER TABLE tickets ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE tickets ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE payments ALTER COLUMN status SET DEFAULT 'pending';
                ALTER TABLE payments ALTER COLUMN provider_data SET DEFAULT '{}';
                ALTER TABLE payments ALTER COLUMN refund_attempts SET DEFAULT 0;
                ALTER TABLE payments ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE payments ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE audit_logs ALTER COLUMN outcome SET DEFAULT 'success';
                ALTER TABLE audit_logs ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE batch_jobs ALTER COLUMN triggered_by SET DEFAULT 'cron';
                ALTER TABLE batch_jobs ALTER COLUMN status SET DEFAULT 'running';
                ALTER TABLE batch_jobs ALTER COLUMN processed_rows SET DEFAULT 0;
                ALTER TABLE batch_jobs ALTER COLUMN skipped_rows SET DEFAULT 0;
                ALTER TABLE batch_jobs ALTER COLUMN started_at SET DEFAULT NOW();
                ALTER TABLE batch_jobs ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE daily_aggregates ALTER COLUMN total_revenue SET DEFAULT 0;
                ALTER TABLE daily_aggregates ALTER COLUMN tickets_sold SET DEFAULT 0;
                ALTER TABLE daily_aggregates ALTER COLUMN seats_sold SET DEFAULT 0;
                ALTER TABLE daily_aggregates ALTER COLUMN capacity SET DEFAULT 0;
                ALTER TABLE daily_aggregates ALTER COLUMN breakdown SET DEFAULT '{}';
                ALTER TABLE daily_aggregates ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE daily_aggregates ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE concession_items ALTER COLUMN active SET DEFAULT TRUE;
                ALTER TABLE concession_items ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE concession_items ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE combo_orders ALTER COLUMN status SET DEFAULT 'confirmed';
                ALTER TABLE combo_orders ALTER COLUMN total SET DEFAULT 0;
                ALTER TABLE combo_orders ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE combo_orders ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE combo_order_items ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE articles ALTER COLUMN type SET DEFAULT 'news';
                ALTER TABLE articles ALTER COLUMN status SET DEFAULT 'draft';
                ALTER TABLE articles ALTER COLUMN views SET DEFAULT 0;
                ALTER TABLE articles ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE articles ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE notification_preferences ALTER COLUMN booking_reminders SET DEFAULT TRUE;
                ALTER TABLE notification_preferences ALTER COLUMN promo_offers SET DEFAULT TRUE;
                ALTER TABLE notification_preferences ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE notification_preferences ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE campaigns ALTER COLUMN per_user_limit SET DEFAULT 1;
                ALTER TABLE campaigns ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE campaigns ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE discount_codes ALTER COLUMN min_order SET DEFAULT 0;
                ALTER TABLE discount_codes ALTER COLUMN used_count SET DEFAULT 0;
                ALTER TABLE discount_codes ALTER COLUMN active SET DEFAULT TRUE;
                ALTER TABLE discount_codes ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE discount_codes ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE discount_redemptions ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE seat_base_prices ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE pricing_rules ALTER COLUMN priority SET DEFAULT 0;
                ALTER TABLE pricing_rules ALTER COLUMN active SET DEFAULT TRUE;
                ALTER TABLE pricing_rules ALTER COLUMN created_at SET DEFAULT NOW();
                ALTER TABLE pricing_rules ALTER COLUMN updated_at SET DEFAULT NOW();
                ALTER TABLE combo_orders ALTER COLUMN sold_channel SET DEFAULT 'online';
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("""
                ALTER TABLE users ALTER COLUMN role DROP DEFAULT;
                ALTER TABLE users ALTER COLUMN active DROP DEFAULT;
                ALTER TABLE users ALTER COLUMN accepted_terms_version DROP DEFAULT;
                ALTER TABLE users ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE users ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE refresh_tokens ALTER COLUMN device_id DROP DEFAULT;
                ALTER TABLE refresh_tokens ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE password_reset_tokens ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE movies ALTER COLUMN age_rating DROP DEFAULT;
                ALTER TABLE movies ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE movies ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE movies ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE halls ALTER COLUMN screen_position DROP DEFAULT;
                ALTER TABLE halls ALTER COLUMN aisle_after_cols DROP DEFAULT;
                ALTER TABLE halls ALTER COLUMN active DROP DEFAULT;
                ALTER TABLE halls ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE halls ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE seats ALTER COLUMN seat_type DROP DEFAULT;
                ALTER TABLE seats ALTER COLUMN is_gap DROP DEFAULT;
                ALTER TABLE seats ALTER COLUMN col_span DROP DEFAULT;
                ALTER TABLE seats ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE seats ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE showtimes ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE showtimes ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE showtimes ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE showtime_seats ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE showtime_seats ALTER COLUMN version DROP DEFAULT;
                ALTER TABLE showtime_seats ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE showtime_seats ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN total_amount DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN discount_amount DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN sold_via DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN finalize_attempts DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN email_attempts DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE bookings ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE booking_seats ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE tickets ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE tickets ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE tickets ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE payments ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE payments ALTER COLUMN provider_data DROP DEFAULT;
                ALTER TABLE payments ALTER COLUMN refund_attempts DROP DEFAULT;
                ALTER TABLE payments ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE payments ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE audit_logs ALTER COLUMN outcome DROP DEFAULT;
                ALTER TABLE audit_logs ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE batch_jobs ALTER COLUMN triggered_by DROP DEFAULT;
                ALTER TABLE batch_jobs ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE batch_jobs ALTER COLUMN processed_rows DROP DEFAULT;
                ALTER TABLE batch_jobs ALTER COLUMN skipped_rows DROP DEFAULT;
                ALTER TABLE batch_jobs ALTER COLUMN started_at DROP DEFAULT;
                ALTER TABLE batch_jobs ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN total_revenue DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN tickets_sold DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN seats_sold DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN capacity DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN breakdown DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE daily_aggregates ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE concession_items ALTER COLUMN active DROP DEFAULT;
                ALTER TABLE concession_items ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE concession_items ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE combo_orders ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE combo_orders ALTER COLUMN total DROP DEFAULT;
                ALTER TABLE combo_orders ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE combo_orders ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE combo_order_items ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE articles ALTER COLUMN type DROP DEFAULT;
                ALTER TABLE articles ALTER COLUMN status DROP DEFAULT;
                ALTER TABLE articles ALTER COLUMN views DROP DEFAULT;
                ALTER TABLE articles ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE articles ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE notification_preferences ALTER COLUMN booking_reminders DROP DEFAULT;
                ALTER TABLE notification_preferences ALTER COLUMN promo_offers DROP DEFAULT;
                ALTER TABLE notification_preferences ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE notification_preferences ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE campaigns ALTER COLUMN per_user_limit DROP DEFAULT;
                ALTER TABLE campaigns ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE campaigns ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE discount_codes ALTER COLUMN min_order DROP DEFAULT;
                ALTER TABLE discount_codes ALTER COLUMN used_count DROP DEFAULT;
                ALTER TABLE discount_codes ALTER COLUMN active DROP DEFAULT;
                ALTER TABLE discount_codes ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE discount_codes ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE discount_redemptions ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE seat_base_prices ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE pricing_rules ALTER COLUMN priority DROP DEFAULT;
                ALTER TABLE pricing_rules ALTER COLUMN active DROP DEFAULT;
                ALTER TABLE pricing_rules ALTER COLUMN created_at DROP DEFAULT;
                ALTER TABLE pricing_rules ALTER COLUMN updated_at DROP DEFAULT;
                ALTER TABLE combo_orders ALTER COLUMN sold_channel DROP DEFAULT;
                """);
        }
    }
}
