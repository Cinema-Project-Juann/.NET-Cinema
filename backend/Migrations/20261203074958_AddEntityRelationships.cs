using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Cinema.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddEntityRelationships : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "IX_tickets_booking_id",
                table: "tickets",
                column: "booking_id");

            migrationBuilder.CreateIndex(
                name: "IX_showtimes_hall_id",
                table: "showtimes",
                column: "hall_id");

            migrationBuilder.CreateIndex(
                name: "IX_showtimes_movie_id",
                table: "showtimes",
                column: "movie_id");

            migrationBuilder.CreateIndex(
                name: "IX_showtime_seats_seat_id",
                table: "showtime_seats",
                column: "seat_id");

            migrationBuilder.CreateIndex(
                name: "IX_refresh_tokens_user_id",
                table: "refresh_tokens",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_password_reset_tokens_user_id",
                table: "password_reset_tokens",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_discount_redemptions_discount_code_id",
                table: "discount_redemptions",
                column: "discount_code_id");

            migrationBuilder.CreateIndex(
                name: "IX_discount_codes_campaign_id",
                table: "discount_codes",
                column: "campaign_id");

            migrationBuilder.CreateIndex(
                name: "IX_combo_orders_booking_id",
                table: "combo_orders",
                column: "booking_id");

            migrationBuilder.CreateIndex(
                name: "IX_combo_orders_user_id",
                table: "combo_orders",
                column: "user_id");

            migrationBuilder.CreateIndex(
                name: "IX_combo_order_items_combo_id",
                table: "combo_order_items",
                column: "combo_id");

            migrationBuilder.CreateIndex(
                name: "IX_combo_order_items_combo_order_id",
                table: "combo_order_items",
                column: "combo_order_id");

            migrationBuilder.CreateIndex(
                name: "IX_campaign_combos_combo_id",
                table: "campaign_combos",
                column: "combo_id");

            migrationBuilder.CreateIndex(
                name: "IX_campaign_articles_article_id",
                table: "campaign_articles",
                column: "article_id");

            migrationBuilder.CreateIndex(
                name: "IX_bookings_discount_code_id",
                table: "bookings",
                column: "discount_code_id");

            migrationBuilder.CreateIndex(
                name: "IX_bookings_showtime_id",
                table: "bookings",
                column: "showtime_id");

            migrationBuilder.CreateIndex(
                name: "IX_articles_author_id",
                table: "articles",
                column: "author_id");

            migrationBuilder.AddForeignKey(
                name: "FK_articles_users_author_id",
                table: "articles",
                column: "author_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_booking_seats_bookings_booking_id",
                table: "booking_seats",
                column: "booking_id",
                principalTable: "bookings",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_bookings_discount_codes_discount_code_id",
                table: "bookings",
                column: "discount_code_id",
                principalTable: "discount_codes",
                principalColumn: "id",
                onDelete: ReferentialAction.SetNull);

            migrationBuilder.AddForeignKey(
                name: "FK_bookings_showtimes_showtime_id",
                table: "bookings",
                column: "showtime_id",
                principalTable: "showtimes",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_bookings_users_user_id",
                table: "bookings",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_campaign_articles_articles_article_id",
                table: "campaign_articles",
                column: "article_id",
                principalTable: "articles",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_campaign_articles_campaigns_campaign_id",
                table: "campaign_articles",
                column: "campaign_id",
                principalTable: "campaigns",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_campaign_combos_campaigns_campaign_id",
                table: "campaign_combos",
                column: "campaign_id",
                principalTable: "campaigns",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_campaign_combos_concession_items_combo_id",
                table: "campaign_combos",
                column: "combo_id",
                principalTable: "concession_items",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_combo_order_items_combo_orders_combo_order_id",
                table: "combo_order_items",
                column: "combo_order_id",
                principalTable: "combo_orders",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_combo_order_items_concession_items_combo_id",
                table: "combo_order_items",
                column: "combo_id",
                principalTable: "concession_items",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_combo_orders_bookings_booking_id",
                table: "combo_orders",
                column: "booking_id",
                principalTable: "bookings",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_combo_orders_users_user_id",
                table: "combo_orders",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_discount_codes_campaigns_campaign_id",
                table: "discount_codes",
                column: "campaign_id",
                principalTable: "campaigns",
                principalColumn: "id",
                onDelete: ReferentialAction.SetNull);

            migrationBuilder.AddForeignKey(
                name: "FK_discount_redemptions_discount_codes_discount_code_id",
                table: "discount_redemptions",
                column: "discount_code_id",
                principalTable: "discount_codes",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_discount_redemptions_users_user_id",
                table: "discount_redemptions",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_notification_preferences_users_user_id",
                table: "notification_preferences",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_password_reset_tokens_users_user_id",
                table: "password_reset_tokens",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_payments_bookings_booking_id",
                table: "payments",
                column: "booking_id",
                principalTable: "bookings",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_refresh_tokens_users_user_id",
                table: "refresh_tokens",
                column: "user_id",
                principalTable: "users",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_seats_halls_hall_id",
                table: "seats",
                column: "hall_id",
                principalTable: "halls",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_showtime_seats_seats_seat_id",
                table: "showtime_seats",
                column: "seat_id",
                principalTable: "seats",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_showtime_seats_showtimes_showtime_id",
                table: "showtime_seats",
                column: "showtime_id",
                principalTable: "showtimes",
                principalColumn: "id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_showtimes_halls_hall_id",
                table: "showtimes",
                column: "hall_id",
                principalTable: "halls",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_showtimes_movies_movie_id",
                table: "showtimes",
                column: "movie_id",
                principalTable: "movies",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.AddForeignKey(
                name: "FK_tickets_bookings_booking_id",
                table: "tickets",
                column: "booking_id",
                principalTable: "bookings",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_articles_users_author_id",
                table: "articles");

            migrationBuilder.DropForeignKey(
                name: "FK_booking_seats_bookings_booking_id",
                table: "booking_seats");

            migrationBuilder.DropForeignKey(
                name: "FK_bookings_discount_codes_discount_code_id",
                table: "bookings");

            migrationBuilder.DropForeignKey(
                name: "FK_bookings_showtimes_showtime_id",
                table: "bookings");

            migrationBuilder.DropForeignKey(
                name: "FK_bookings_users_user_id",
                table: "bookings");

            migrationBuilder.DropForeignKey(
                name: "FK_campaign_articles_articles_article_id",
                table: "campaign_articles");

            migrationBuilder.DropForeignKey(
                name: "FK_campaign_articles_campaigns_campaign_id",
                table: "campaign_articles");

            migrationBuilder.DropForeignKey(
                name: "FK_campaign_combos_campaigns_campaign_id",
                table: "campaign_combos");

            migrationBuilder.DropForeignKey(
                name: "FK_campaign_combos_concession_items_combo_id",
                table: "campaign_combos");

            migrationBuilder.DropForeignKey(
                name: "FK_combo_order_items_combo_orders_combo_order_id",
                table: "combo_order_items");

            migrationBuilder.DropForeignKey(
                name: "FK_combo_order_items_concession_items_combo_id",
                table: "combo_order_items");

            migrationBuilder.DropForeignKey(
                name: "FK_combo_orders_bookings_booking_id",
                table: "combo_orders");

            migrationBuilder.DropForeignKey(
                name: "FK_combo_orders_users_user_id",
                table: "combo_orders");

            migrationBuilder.DropForeignKey(
                name: "FK_discount_codes_campaigns_campaign_id",
                table: "discount_codes");

            migrationBuilder.DropForeignKey(
                name: "FK_discount_redemptions_discount_codes_discount_code_id",
                table: "discount_redemptions");

            migrationBuilder.DropForeignKey(
                name: "FK_discount_redemptions_users_user_id",
                table: "discount_redemptions");

            migrationBuilder.DropForeignKey(
                name: "FK_notification_preferences_users_user_id",
                table: "notification_preferences");

            migrationBuilder.DropForeignKey(
                name: "FK_password_reset_tokens_users_user_id",
                table: "password_reset_tokens");

            migrationBuilder.DropForeignKey(
                name: "FK_payments_bookings_booking_id",
                table: "payments");

            migrationBuilder.DropForeignKey(
                name: "FK_refresh_tokens_users_user_id",
                table: "refresh_tokens");

            migrationBuilder.DropForeignKey(
                name: "FK_seats_halls_hall_id",
                table: "seats");

            migrationBuilder.DropForeignKey(
                name: "FK_showtime_seats_seats_seat_id",
                table: "showtime_seats");

            migrationBuilder.DropForeignKey(
                name: "FK_showtime_seats_showtimes_showtime_id",
                table: "showtime_seats");

            migrationBuilder.DropForeignKey(
                name: "FK_showtimes_halls_hall_id",
                table: "showtimes");

            migrationBuilder.DropForeignKey(
                name: "FK_showtimes_movies_movie_id",
                table: "showtimes");

            migrationBuilder.DropForeignKey(
                name: "FK_tickets_bookings_booking_id",
                table: "tickets");

            migrationBuilder.DropIndex(
                name: "IX_tickets_booking_id",
                table: "tickets");

            migrationBuilder.DropIndex(
                name: "IX_showtimes_hall_id",
                table: "showtimes");

            migrationBuilder.DropIndex(
                name: "IX_showtimes_movie_id",
                table: "showtimes");

            migrationBuilder.DropIndex(
                name: "IX_showtime_seats_seat_id",
                table: "showtime_seats");

            migrationBuilder.DropIndex(
                name: "IX_refresh_tokens_user_id",
                table: "refresh_tokens");

            migrationBuilder.DropIndex(
                name: "IX_password_reset_tokens_user_id",
                table: "password_reset_tokens");

            migrationBuilder.DropIndex(
                name: "IX_discount_redemptions_discount_code_id",
                table: "discount_redemptions");

            migrationBuilder.DropIndex(
                name: "IX_discount_codes_campaign_id",
                table: "discount_codes");

            migrationBuilder.DropIndex(
                name: "IX_combo_orders_booking_id",
                table: "combo_orders");

            migrationBuilder.DropIndex(
                name: "IX_combo_orders_user_id",
                table: "combo_orders");

            migrationBuilder.DropIndex(
                name: "IX_combo_order_items_combo_id",
                table: "combo_order_items");

            migrationBuilder.DropIndex(
                name: "IX_combo_order_items_combo_order_id",
                table: "combo_order_items");

            migrationBuilder.DropIndex(
                name: "IX_campaign_combos_combo_id",
                table: "campaign_combos");

            migrationBuilder.DropIndex(
                name: "IX_campaign_articles_article_id",
                table: "campaign_articles");

            migrationBuilder.DropIndex(
                name: "IX_bookings_discount_code_id",
                table: "bookings");

            migrationBuilder.DropIndex(
                name: "IX_bookings_showtime_id",
                table: "bookings");

            migrationBuilder.DropIndex(
                name: "IX_articles_author_id",
                table: "articles");
        }
    }
}
