using Npgsql;

namespace EprModelValidation.Data;

/// <summary>
/// Counts the providers loaded into the education provider table, for the banner.
/// The count is cached for a minute so pages don't pay for it on every request.
/// </summary>
public sealed class LoadedProviders(RegistryDatabase database, ILogger<LoadedProviders> log)
{
    private static readonly TimeSpan CacheFor = TimeSpan.FromMinutes(1);
    private readonly SemaphoreSlim gate = new(1, 1);
    private (long Count, DateTimeOffset ReadAt)? cached;

    /// <returns>The number of rows in education_provider.provider, or null if it can't be read.</returns>
    public async Task<long?> CountAsync(CancellationToken ct)
    {
        if (cached is { } hit && DateTimeOffset.UtcNow - hit.ReadAt < CacheFor) return hit.Count;
        await gate.WaitAsync(ct);
        try
        {
            if (cached is { } again && DateTimeOffset.UtcNow - again.ReadAt < CacheFor) return again.Count;
            var count = await database.ReadAsync(async connection =>
            {
                await using var command = new NpgsqlCommand("SELECT count(*) FROM education_provider.provider", connection);
                return (long)(await command.ExecuteScalarAsync(ct))!;
            }, ct);
            cached = (count, DateTimeOffset.UtcNow);
            return count;
        }
        catch (Exception ex) when (ex is NpgsqlException or InvalidOperationException)
        {
            // The banner must never break a page, including the error page.
            log.LogWarning(ex, "Could not count loaded providers");
            return null;
        }
        finally
        {
            gate.Release();
        }
    }
}
