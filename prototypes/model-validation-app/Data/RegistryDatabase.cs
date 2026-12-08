using System.Data;
using Npgsql;

namespace EprModelValidation.Data;

/// <summary>Raised when the configured database is missing tables a page needs.</summary>
public sealed class MissingSchemaException(string message) : Exception(message);

/// <summary>
/// Read-only access to the Read Projection. Every unit of work runs in one
/// read-only, repeatable-read transaction, as the timeline prototype does.
/// </summary>
public sealed class RegistryDatabase(NpgsqlDataSource dataSource)
{
    public async Task<T> ReadAsync<T>(Func<NpgsqlConnection, Task<T>> work, CancellationToken ct)
    {
        await using var connection = await dataSource.OpenConnectionAsync(ct);
        await using var transaction = await connection.BeginTransactionAsync(IsolationLevel.RepeatableRead, ct);
        await using (var setup = new NpgsqlCommand("SET TRANSACTION READ ONLY; SET LOCAL search_path = education_provider, public;", connection))
        {
            await setup.ExecuteNonQueryAsync(ct);
        }
        var result = await work(connection);
        await transaction.CommitAsync(ct);
        return result;
    }

    /// <summary>True when every named relation exists, for example <c>education_provider.provider_reorganisation</c>.</summary>
    public static async Task<bool> HasRelationsAsync(NpgsqlConnection connection, CancellationToken ct, params string[] relations)
    {
        await using var command = new NpgsqlCommand(
            "SELECT bool_and(to_regclass(name) IS NOT NULL) FROM unnest(@names) AS name", connection);
        command.Parameters.AddWithValue("names", relations);
        return await command.ExecuteScalarAsync(ct) is true;
    }
}

/// <summary>Small helpers that keep the query code readable.</summary>
public static class ReaderExtensions
{
    public static string? Text(this NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : Convert.ToString(reader.GetValue(ordinal), System.Globalization.CultureInfo.InvariantCulture);

    public static string? Text(this NpgsqlDataReader reader, string name) => reader.Text(reader.GetOrdinal(name));

    public static int? Int(this NpgsqlDataReader reader, string name)
    {
        var ordinal = reader.GetOrdinal(name);
        return reader.IsDBNull(ordinal) ? null : Convert.ToInt32(reader.GetValue(ordinal), System.Globalization.CultureInfo.InvariantCulture);
    }

    public static bool? Bool(this NpgsqlDataReader reader, string name)
    {
        var ordinal = reader.GetOrdinal(name);
        return reader.IsDBNull(ordinal) ? null : reader.GetBoolean(ordinal);
    }

    public static DateOnly? Date(this NpgsqlDataReader reader, string name)
    {
        var ordinal = reader.GetOrdinal(name);
        return reader.IsDBNull(ordinal) ? null : reader.GetFieldValue<DateOnly>(ordinal);
    }

    public static DateOnly? Date(this NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : reader.GetFieldValue<DateOnly>(ordinal);

    public static string[] TextArray(this NpgsqlDataReader reader, string name)
    {
        var ordinal = reader.GetOrdinal(name);
        return reader.IsDBNull(ordinal) ? [] : reader.GetFieldValue<string[]>(ordinal);
    }
}
