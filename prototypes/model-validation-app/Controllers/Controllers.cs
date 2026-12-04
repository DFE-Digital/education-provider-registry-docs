using System.IO.Compression;
using EprModelValidation.Data;
using EprModelValidation.Records;
using EprModelValidation.Search;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;
using Npgsql;

namespace EprModelValidation.Controllers;

public sealed class HomeController(RegistryDatabase database) : Controller
{
    [HttpGet("/")]
    [HttpGet("/home")]
    public IActionResult Index() => View();

    [HttpGet("/help")] public IActionResult Help() => View("~/Views/Content/Help.cshtml");
    [HttpGet("/glossary")] public IActionResult Glossary() => View("~/Views/Content/Glossary.cshtml");
    [HttpGet("/faq")] public IActionResult Faq() => View("~/Views/Content/Faq.cshtml");
    [HttpGet("/guidance")] public IActionResult Guidance() => View("~/Views/Content/Guidance.cshtml");

    [HttpGet("/error")]
    public IActionResult Error()
    {
        var error = HttpContext.Features.Get<IExceptionHandlerFeature>()?.Error;
        Response.StatusCode = StatusCodes.Status503ServiceUnavailable;
        return View("~/Views/Shared/Error.cshtml", error?.GetBaseException().Message);
    }

    [HttpGet("/not-found")]
    public IActionResult NotFoundPage() => View("~/Views/Shared/NotFound.cshtml");

    [HttpGet("/health")]
    public async Task<IActionResult> Health(CancellationToken ct)
    {
        var establishments = await database.ReadAsync(async connection =>
        {
            await using var command = new NpgsqlCommand("SELECT count(*) FROM establishment", connection);
            return Convert.ToInt64(await command.ExecuteScalarAsync(ct));
        }, ct);
        return Json(new { establishments });
    }
}

public sealed class ResultsController(RegistryDatabase database, ILogger<ResultsController> log) : Controller
{
    [HttpGet("/results")]
    public async Task<IActionResult> Index(CancellationToken ct)
    {
        var request = SearchRequest.From(Request.Query);
        if (request.DownloadCsv)
        {
            var (establishments, groups) = await SqlSearch.AllMatchesAsync(database, request, ct);
            var rows = establishments.Select(SearchDocument.For).Concat(groups.Select(SearchDocument.For));
            return File(CsvExport.Write(rows), "text/csv", "education-provider-records.csv");
        }

        var results = await SqlSearch.RunAsync(database, request, ct);
        log.LogInformation("Search {Query} ran {Count} queries in {Total:0} ms (slowest {Slowest} {SlowestMs:0} ms).",
            Request.QueryString.Value, results.Timings.Count, results.Timings.Sum(t => t.Milliseconds),
            results.Timings.MaxBy(t => t.Milliseconds)?.Label, results.Timings.Max(t => t.Milliseconds));
        return View(results);
    }
}

public sealed class RecordsController(RecordService records, RegistryDatabase database) : Controller
{
    /// <summary>
    /// The prototype uses one route for providers and groups. A URN wins; a group
    /// UID that isn't also a URN redirects to the group page.
    /// </summary>
    [HttpGet("/establishment/{id:int}")]
    public async Task<IActionResult> Establishment(int id, bool connected, string? from, CancellationToken ct)
    {
        var page = await records.LoadEstablishmentAsync(id, connected, ct);
        if (page is not null)
        {
            ViewData["BackUrl"] = LocalOrNull(from);
            return View(page);
        }
        if (await records.IsGroupUidAsync(id.ToString(), ct)) return RedirectToAction(nameof(Group), new { uid = id.ToString(), from });
        return NotFound();
    }

    [HttpGet("/group/{uid}")]
    public async Task<IActionResult> Group(string uid, string? from, CancellationToken ct)
    {
        if (uid.Length > 20 || !uid.All(char.IsDigit)) return NotFound();
        var page = await records.LoadGroupAsync(uid, ct);
        if (page is null) return NotFound();
        ViewData["BackUrl"] = LocalOrNull(from);
        return View(page);
    }

    [HttpGet("/download/record/{id}")]
    public async Task<IActionResult> DownloadRecord(string id, CancellationToken ct)
    {
        if (id.Length > 20 || !id.All(char.IsDigit)) return NotFound();
        var document = await database.ReadAsync(async connection =>
        {
            if (int.TryParse(id, out var urn) && (await RecordQueries.ReadEstablishmentsAsync(connection, urn, ct)).FirstOrDefault() is { } e)
                return SearchDocument.For(e);
            if (!await RegistryDatabase.HasRelationsAsync(connection, ct, "establishment.group_identifier", "establishment.organisation_group"))
                return null;
            return (await RecordQueries.ReadGroupsAsync(connection, id, ct)).Select(SearchDocument.For).FirstOrDefault();
        }, ct);
        return document is null ? NotFound() : File(CsvExport.Write([document]), "text/csv", $"record-{id}.csv");
    }

    private string? LocalOrNull(string? from) => from is not null && Url.IsLocalUrl(from) ? from : null;
}

public sealed record DownloadForm(string? Scope, IReadOnlyList<string> Datasets, string? Format, string? Version,
    string? UpdatesDay, string? UpdatesMonth, string? UpdatesYear, IReadOnlyList<(string Field, string Message)> Errors);

public sealed record Dataset(string Key, string Section, string Label, string? ProviderWhere, string? GroupWhere);

public sealed class DownloadController(RegistryDatabase database) : Controller
{
    private const string ProviderOpen = "status.name LIKE 'Open%'";
    private const string GroupOpen = """
        coalesce(CASE WHEN organisation_group.organisation_group_id IS NOT NULL THEN organisation_group.close_date
                      ELSE coalesce(role.end_date, entity.dissolution_date) END, 'infinity'::date) > CURRENT_DATE
        """;

    /// <summary>The prototype's datasets, as SQL over the record queries' aliases.</summary>
    public static readonly IReadOnlyList<Dataset> Datasets =
    [
        new("all-provider", "Education providers", "All education provider data", "true", null),
        new("open-provider", "Education providers", "Open education provider data", ProviderOpen, null),
        new("closed-provider", "Education providers", "Closed education provider data", $"NOT coalesce({ProviderOpen}, false)", null),
        new("open-academies-free", "Education providers", "Open academies and free schools data",
            $"{ProviderOpen} AND category.name IN ('Academies', 'Free Schools')", null),
        new("open-state-funded", "Education providers", "Open state-funded schools data",
            $"{ProviderOpen} AND (category.name IN ('Academies', 'Free Schools', 'Local authority maintained schools') OR t.name IN ('Community special school', 'Foundation special school'))", null),
        new("open-childrens-centres", "Education providers", "Open children's centres data", $"{ProviderOpen} AND category.name = 'Children''s Centres'", null),
        new("all-provider-group", "Education provider groups", "All education provider group data", null, "true"),
        new("open-provider-group", "Education provider groups", "Open education provider group data", null, GroupOpen),
        new("closed-provider-group", "Education provider groups", "Closed education provider group data", null, $"NOT ({GroupOpen})"),
        new("open-trusts", "Education provider groups", "All open single and multi-academy trusts data", null,
            $"{GroupOpen} AND trust_type.name IS NOT NULL"),
    ];

    [HttpGet("/download")]
    public IActionResult Index() => View(new DownloadForm("all", [], "csv", "latest", null, null, null, []));

    [HttpPost("/download/start")]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Start([FromForm(Name = "download-scope")] string? scope,
        [FromForm(Name = "datasets")] string[]? datasets, [FromForm(Name = "download-format")] string? format,
        [FromForm(Name = "download-version")] string? version,
        [FromForm(Name = "updates-date-day")] string? day, [FromForm(Name = "updates-date-month")] string? month,
        [FromForm(Name = "updates-date-year")] string? year, CancellationToken ct)
    {
        var errors = new List<(string, string)>();
        var chosen = (datasets ?? []).Where(k => Datasets.Any(d => d.Key == k)).ToList();
        DateOnly? since = null;
        if (scope is null) errors.Add(("download-scope", "Select which records you want to download"));
        if (scope == "specific" && chosen.Count == 0) errors.Add(("datasets", "Select at least one dataset"));
        if (scope == "updates")
        {
            if (int.TryParse(day, out var d) && int.TryParse(month, out var m) && int.TryParse(year, out var y)
                && m is >= 1 and <= 12 && y is >= 1900 and <= 2100 && d >= 1 && d <= DateTime.DaysInMonth(y, m))
                since = new DateOnly(y, m, d);
            else errors.Add(("updates-date-day", "Enter a real date for updates since"));
        }
        if (scope != "updates" && version == "earlier")
            errors.Add(("download-version", "Earlier versions of the register aren't available in this app. The new model holds current records and their dated history, not snapshots."));
        if (format == "xlsx")
            errors.Add(("download-format", "XLSX isn't available in this app. Select CSV."));
        if (errors.Count > 0)
            return View("Index", new DownloadForm(scope, chosen, format, version, day, month, year, errors));

        var selected = scope == "specific" ? Datasets.Where(d => chosen.Contains(d.Key)).ToList()
            : [new Dataset("all-records", "All", "All records", "true", "true")];
        using var zip = new MemoryStream();
        using (var archive = new ZipArchive(zip, ZipArchiveMode.Create, leaveOpen: true))
        {
            foreach (var dataset in selected)
            {
                var rows = await database.ReadAsync(async connection =>
                {
                    var documents = new List<SearchDocument>();
                    NpgsqlParameter[] parameters = since is DateOnly s ? [new NpgsqlParameter("since", s)] : [];
                    if (dataset.ProviderWhere is not null)
                    {
                        var where = dataset.ProviderWhere + (since is null ? "" : " AND lifecycle.last_changed_date >= @since");
                        documents.AddRange((await RecordQueries.ReadEstablishmentsAsync(connection, where, parameters, ct)).Select(SearchDocument.For));
                    }
                    if (dataset.GroupWhere is not null
                        && await RegistryDatabase.HasRelationsAsync(connection, ct, "establishment.group_identifier", "establishment.organisation_group"))
                    {
                        var where = dataset.GroupWhere + (since is null ? "" : " AND coalesce(organisation_group.open_date, entity.incorporation_date) >= @since");
                        documents.AddRange((await RecordQueries.ReadGroupsAsync(connection, where, parameters, ct)).Select(SearchDocument.For));
                    }
                    return documents.OrderBy(d => d.Kind).ThenBy(d => d.Name, StringComparer.OrdinalIgnoreCase).ToList();
                }, ct);
                var entry = archive.CreateEntry(dataset.Key + ".csv", CompressionLevel.Optimal);
                await using var stream = entry.Open();
                await stream.WriteAsync(CsvExport.Write(rows), ct);
            }
        }
        return File(zip.ToArray(), "application/zip", $"education-provider-records-{DateTime.UtcNow:yyyyMMdd}.zip");
    }
}
