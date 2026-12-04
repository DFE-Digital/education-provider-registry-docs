using System.Globalization;
using EprModelValidation.Data;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.WebUtilities;
using Npgsql;

namespace EprModelValidation.Search;

/// <summary>
/// Runs representative searches through the same SQL the pages use and prints
/// timings: the baseline for deciding on indexes or a query model.
/// Usage: dotnet run -- --benchmark [--runs 5] [--out results.csv] [--explain plans-folder] [--explain-over 50]
/// </summary>
public static class Benchmark
{
    /// <summary>Searches modelled on the prototype's journeys and the web repo's filters.</summary>
    public static readonly IReadOnlyList<(string Name, string Query)> Scenarios =
    [
        ("Browse all records (default open statuses)", "what=*"),
        ("Browse all, page 500", "what=*&page=500"),
        ("Browse all, include closed", "what=*&include_closed=yes"),
        ("Browse education providers", "what=*&kind=provider"),
        ("Browse groups", "what=*&kind=group"),
        ("Name search: one word", "what=academy"),
        ("Name search: two words", "what=sleaford+high"),
        ("URN search", "what=137667"),
        ("DfE number search", "what=925/4005"),
        ("Group ID search", "what=TR01904"),
        ("Postcode outward code", "what=&where=NG34"),
        ("Full postcode", "what=&where=NG34+7RS"),
        ("Town search", "what=&where=Sleaford"),
        ("Local authority filter", "what=*&local_authority=Lincolnshire"),
        ("Region and phase", "what=*&region=East+Midlands&phase=Secondary"),
        ("Provider types: all academies", "what=*&type=Academy+converter&type=Academy+sponsor+led&type=Academy+special+converter"),
        ("SEN type filter", "what=*&sen_type=ASD+-+Autistic+Spectrum+Disorder"),
        ("Not recorded religious character", "what=*&religious_character=Not+recorded"),
        ("Open date range", "what=*&open_from_day=1&open_from_month=1&open_from_year=2015&open_to_day=31&open_to_month=12&open_to_year=2020"),
        ("Age range", "what=*&age_from=11&age_to=18"),
        ("Many filters together", "what=*&region=London&phase=Primary&gender=Mixed&religious_character=Church+of+England&sort=za"),
        ("Group type filter", "what=*&kind=group&group_type=Multi-academy+trust"),
    ];

    public static async Task<int> RunAsync(RegistryDatabase database, string[] args)
    {
        var runs = ReadOption(args, "--runs") is { } r && int.TryParse(r, out var n) && n > 0 ? n : 5;
        var output = ReadOption(args, "--out");
        var explainFolder = ReadOption(args, "--explain");
        var explainOver = ReadOption(args, "--explain-over") is { } o && double.TryParse(o, CultureInfo.InvariantCulture, out var ms) ? ms : 50;
        if (explainFolder is not null) Directory.CreateDirectory(explainFolder);
        var rows = new List<string> { "scenario,query,label,median_ms,min_ms,max_ms,rows" };
        Console.WriteLine($"Running {Scenarios.Count} scenarios, {runs} runs each, after one warm-up run.\n");

        foreach (var (name, query) in Scenarios)
        {
            var request = SearchRequest.From(new QueryCollection(QueryHelpers.ParseQuery(query)));
            await SqlSearch.RunAsync(database, request, CancellationToken.None); // warm-up
            var samples = new List<SearchResults>();
            for (var i = 0; i < runs; i++) samples.Add(await SqlSearch.RunAsync(database, request, CancellationToken.None));

            var totals = samples.Select(s => s.Timings.Sum(t => t.Milliseconds)).Order().ToList();
            Console.WriteLine($"{name}  ({query})");
            Console.WriteLine($"  {samples[0].Total:N0} results; whole page median {Median(totals):0.0} ms over {samples[0].Timings.Count} statements");
            foreach (var label in samples[0].Timings.Select(t => t.Label).Distinct())
            {
                var times = samples.Select(s => s.Timings.Where(t => t.Label == label).Sum(t => t.Milliseconds)).Order().ToList();
                var count = samples[0].Timings.First(t => t.Label == label).Rows;
                if (Median(times) >= 20) Console.WriteLine($"    {Median(times),8:0.0} ms  {label}");
                rows.Add(string.Join(',', Csv(name), Csv(query), Csv(label), F(Median(times)), F(times[0]), F(times[^1]), count));
                var statement = samples[0].Timings.First(t => t.Label == label);
                if (explainFolder is not null && statement.Sql is not null && Median(times) >= explainOver)
                {
                    var file = Path.Combine(explainFolder, Slug(name) + "--" + Slug(label) + ".txt");
                    await File.WriteAllTextAsync(file, await ExplainAsync(database, statement));
                    Console.WriteLine($"              plan saved to {file}");
                }
            }
            rows.Add(string.Join(',', Csv(name), Csv(query), "Whole page", F(Median(totals)), F(totals[0]), F(totals[^1]), samples[0].Total));
            Console.WriteLine();
        }

        if (output is not null)
        {
            await File.WriteAllLinesAsync(output, rows);
            Console.WriteLine($"Timings written to {Path.GetFullPath(output)}");
        }
        Console.WriteLine("Statements under 20 ms are left out of the console summary but included in the CSV.");
        return 0;
    }

    // EXPLAIN ANALYZE runs the statement; every statement here is a read-only SELECT.
    private static Task<string> ExplainAsync(RegistryDatabase database, QueryTiming statement) =>
        database.ReadAsync(async connection =>
        {
            await using var command = new NpgsqlCommand("EXPLAIN (ANALYZE, BUFFERS, SETTINGS) " + statement.Sql, connection) { CommandTimeout = 600 };
            foreach (var parameter in statement.Parameters ?? []) command.Parameters.Add(parameter.Clone());
            var lines = new List<string> { "-- " + statement.Label, "-- Parameters: " + string.Join(", ",
                (statement.Parameters ?? []).Select(p => $"{p.ParameterName}={(p.Value is Array a ? string.Join("|", a.Cast<object>()) : p.Value)}")), "" };
            await using var reader = await command.ExecuteReaderAsync();
            while (await reader.ReadAsync()) lines.Add(reader.GetString(0));
            lines.Add("");
            lines.Add(statement.Sql!);
            return string.Join(Environment.NewLine, lines);
        }, CancellationToken.None);

    private static string Slug(string value) =>
        new string(value.ToLowerInvariant().Select(c => char.IsLetterOrDigit(c) ? c : '-').ToArray()).Trim('-').Replace("--", "-");

    private static double Median(IReadOnlyList<double> sorted) =>
        sorted.Count % 2 == 1 ? sorted[sorted.Count / 2] : (sorted[sorted.Count / 2 - 1] + sorted[sorted.Count / 2]) / 2;

    private static string? ReadOption(string[] args, string name) =>
        Array.IndexOf(args, name) is var i && i >= 0 && i + 1 < args.Length ? args[i + 1] : null;

    private static string F(double value) => value.ToString("0.0", CultureInfo.InvariantCulture);
    private static string Csv(string value) => "\"" + value.Replace("\"", "\"\"") + "\"";
}
