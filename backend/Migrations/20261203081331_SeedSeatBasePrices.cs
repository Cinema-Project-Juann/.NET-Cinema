using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Cinema.Api.Migrations
{
    /// <summary>
    /// Reference data the booking flow cannot run without: one global base price
    /// per seat type (a seat type with no price is refused with 409 on hold).
    /// Same rows as the original schema; ON CONFLICT keeps prices an admin changed.
    /// </summary>
    public partial class SeedSeatBasePrices : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("""
                INSERT INTO seat_base_prices (seat_type, price) VALUES
                    ('standard', 70000),
                    ('vip',      100000),
                    ('couple',   160000),
                    ('recliner', 130000)
                ON CONFLICT (seat_type) DO NOTHING;
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql("DELETE FROM seat_base_prices WHERE seat_type IN ('standard','vip','couple','recliner');");
        }
    }
}
