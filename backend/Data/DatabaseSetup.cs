using Microsoft.EntityFrameworkCore;

namespace Cinema.Api.Data;

// Reproducible database setup: EF Core migrations create/upgrade the schema,
// then database/seed/*.sql loads demo data into an empty database.
public static class DatabaseSetup
{
    public static void MigrateAndSeed(CinemaDbContext db, string contentRoot, ILogger logger)
    {
        RenameLegacyHistoryTable(db, logger);

        var pending = db.Database.GetPendingMigrations().ToList();
        if (pending.Count > 0)
        {
            logger.LogInformation("Applying {Count} EF Core migration(s): {Migrations}",
                pending.Count, string.Join(", ", pending));
            db.Database.Migrate();
            logger.LogInformation("EF Core migrations applied");
        }

        if (db.Users.Any()) return;
        var seedDir = Path.Combine(contentRoot, "database", "seed");
        if (!Directory.Exists(seedDir))
        {
            logger.LogWarning("Database is empty and no seed folder was found at {Path}", seedDir);
            return;
        }
        logger.LogInformation("Seeding demo data from {Path}", seedDir);
        // One transaction: a failing seed file leaves the database empty, not half-seeded.
        using var tx = db.Database.BeginTransaction();
        foreach (var file in Directory.GetFiles(seedDir, "*.sql").OrderBy(f => f, StringComparer.Ordinal))
        {
            db.Database.ExecuteSqlRaw(EscapeFormat(File.ReadAllText(file)));
            logger.LogInformation("Seed applied: {File}", Path.GetFileName(file));
        }
        tx.Commit();
    }

    // ExecuteSqlRaw treats {0}-style braces as parameter placeholders; seed files
    // contain JSON literals such as '{}' and '[1,2]', so double every brace.
    private static string EscapeFormat(string sql) => sql.Replace("{", "{{").Replace("}", "}}");

    // Databases created by earlier builds kept EF's history in "__ef_not_used".
    // Rename it once so EF sees the migrations that were already applied.
    private static void RenameLegacyHistoryTable(CinemaDbContext db, ILogger logger)
    {
        if (!db.Database.CanConnect()) return; // Migrate() will create the database.
        var sql = $"""
            DO $$
            BEGIN
              IF to_regclass('public."__ef_not_used"') IS NOT NULL
                 AND to_regclass('public."{CinemaDbContext.MigrationsHistoryTable}"') IS NULL THEN
                ALTER TABLE public."__ef_not_used" RENAME TO "{CinemaDbContext.MigrationsHistoryTable}";
              END IF;
            END $$;
            """;
        var renamed = db.Database.ExecuteSqlRaw(sql); // constant identifiers only, no user input
        logger.LogDebug("Legacy migration history check done ({Result})", renamed);
    }
}
