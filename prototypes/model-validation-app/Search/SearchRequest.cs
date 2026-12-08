using System.Globalization;
using Microsoft.AspNetCore.WebUtilities;

namespace EprModelValidation.Search;

public sealed record DateParts(string? Day, string? Month, string? Year)
{
    public bool IsEmpty => string.IsNullOrWhiteSpace(Day) && string.IsNullOrWhiteSpace(Month) && string.IsNullOrWhiteSpace(Year);
}

public sealed record DateRange(string Key, string Label, DateParts From, DateParts To, DateOnly? FromDate, DateOnly? ToDate)
{
    public bool IsActive => FromDate is not null || ToDate is not null;
}

public sealed record ValidationError(string FieldId, string Message);

/// <summary>
/// A search, read from the query string. It uses the prototype's parameter
/// names, so prototype links work here unchanged.
/// </summary>
public sealed class SearchRequest
{
    public const int PageSize = 20;
    public const string AllStatuses = "_all";

    public string What { get; private init; } = "";
    public string Where { get; private init; } = "";
    public bool IncludeClosed { get; private init; }
    public string? Kind { get; private init; }
    public string Sort { get; private init; } = "az";
    public int Page { get; private init; } = 1;
    public bool DownloadCsv { get; private init; }

    /// <summary>Selected values for each facet. Status holds the defaults when none were chosen.</summary>
    public IReadOnlyDictionary<string, IReadOnlyList<string>> Selected { get; private init; } = new Dictionary<string, IReadOnlyList<string>>();
    public bool StatusIsDefault { get; private init; }
    public DateRange OpenRange { get; private init; } = null!;
    public DateRange CloseRange { get; private init; } = null!;
    public string? AgeFrom { get; private init; }
    public string? AgeTo { get; private init; }
    public int? AgeFromValue { get; private init; }
    public int? AgeToValue { get; private init; }
    public IReadOnlyList<ValidationError> Errors { get; private init; } = [];

    private IReadOnlyList<KeyValuePair<string, string>> raw = [];

    public bool HasSearchTerms => What is not "" and not "*" || Where != "";

    public static SearchRequest From(IQueryCollection query)
    {
        var errors = new List<ValidationError>();
        string First(string key) => query.TryGetValue(key, out var v) ? (v.FirstOrDefault() ?? "").Trim() : "";

        var selected = new Dictionary<string, IReadOnlyList<string>>();
        foreach (var facet in Facets.All)
        {
            if (!query.TryGetValue(facet.Key, out var values)) continue;
            var list = values.Where(v => !string.IsNullOrWhiteSpace(v)).Select(v => v!.Trim()).Distinct().ToList();
            if (list.Count > 0) selected[facet.Key] = list;
        }

        var includeClosed = First("include_closed") is "yes" or "true";
        var statusIsDefault = false;
        if (selected.TryGetValue("status", out var statuses) && statuses.Contains(AllStatuses))
        {
            selected.Remove("status");
        }
        else if (!selected.ContainsKey("status") && !includeClosed)
        {
            selected["status"] = Facets.DefaultStatuses;
            statusIsDefault = true;
        }

        var openRange = ReadDateRange(query, "open", "Open date", errors);
        var closeRange = ReadDateRange(query, "close", "Closed date", errors);

        var ageFrom = First("age_from");
        var ageTo = First("age_to");
        var ageFromValue = ReadAge(ageFrom, "age_from", "From age", errors);
        var ageToValue = ReadAge(ageTo, "age_to", "To age", errors);
        if (ageFromValue > ageToValue)
            errors.Add(new ValidationError("age_from", "The from age must be the same as or less than the to age"));

        var kind = First("kind") is "provider" or "group" ? First("kind") : null;
        return new SearchRequest
        {
            What = First("what"),
            Where = First("where"),
            IncludeClosed = includeClosed,
            Kind = kind,
            Sort = First("sort") == "za" ? "za" : "az",
            Page = int.TryParse(First("page"), out var page) && page > 0 ? page : 1,
            DownloadCsv = First("download") == "csv",
            Selected = selected,
            StatusIsDefault = statusIsDefault,
            OpenRange = openRange,
            CloseRange = closeRange,
            AgeFrom = ageFrom,
            AgeTo = ageTo,
            AgeFromValue = ageFromValue,
            AgeToValue = ageToValue,
            Errors = errors,
            raw = query.SelectMany(p => p.Value.Select(v => new KeyValuePair<string, string>(p.Key, v ?? ""))).ToList(),
        };
    }

    public IReadOnlyList<string> SelectedFor(string key) => Selected.TryGetValue(key, out var v) ? v : [];

    public bool IsSelected(string key, string value) => SelectedFor(key).Contains(value);

    // URL building. Each method starts from the parameters actually requested,
    // so default statuses aren't written into links unless the user chose them.

    public string Url(Action<List<KeyValuePair<string, string>>>? change = null, bool keepPage = false)
    {
        var parameters = raw.Where(p => p.Key is not ("download" or "page") || (keepPage && p.Key == "page")).ToList();
        change?.Invoke(parameters);
        var query = parameters.Where(p => p.Value != "" || p.Key == "what")
            .Aggregate("", (current, p) => QueryHelpers.AddQueryString(current == "" ? "/results" : current, p.Key, p.Value));
        return query == "" ? "/results" : query;
    }

    /// <summary>Switch record type, dropping filters that type doesn't show, so none applies unseen.</summary>
    public string WithKind(string? kind) => Url(p =>
    {
        p.RemoveAll(x => x.Key == "kind"
            || (Facets.ByKey.TryGetValue(x.Key, out var facet) && !Facets.ShownFor(facet, kind))
            || (kind == "group" && (x.Key.StartsWith("open_", StringComparison.Ordinal)
                || x.Key.StartsWith("close_", StringComparison.Ordinal) || x.Key.StartsWith("age_", StringComparison.Ordinal))));
        if (kind is not null) p.Add(new("kind", kind));
    });

    public string WithPage(int page) => Url(p => p.Add(new("page", page.ToString(CultureInfo.InvariantCulture))));

    public string CsvUrl => Url(p => p.Add(new("download", "csv")));

    /// <summary>Remove one selected value. Removing the last status shows every status.</summary>
    public string WithoutValue(string key, string value) => Url(p =>
    {
        if (key == "status" && StatusIsDefault)
        {
            foreach (var status in Facets.DefaultStatuses.Where(s => s != value)) p.Add(new("status", status));
        }
        p.RemoveAll(x => x.Key == key && x.Value == value);
        if (key == "status" && !p.Any(x => x.Key == "status")) p.Add(new("status", AllStatuses));
    });

    public string WithoutRange(string prefix) => Url(p => p.RemoveAll(x => x.Key.StartsWith(prefix + "_", StringComparison.Ordinal)));

    /// <summary>Clear every filter but keep the search terms and record type.</summary>
    public string ClearFiltersUrl => Url(p => p.RemoveAll(x => x.Key is not ("what" or "where" or "kind" or "sort" or "include_closed")));

    /// <summary>Hidden fields that carry the search terms through the filter and sort forms.</summary>
    public IEnumerable<KeyValuePair<string, string>> CarriedFields(params string[] keys) =>
        keys.Select(k => new KeyValuePair<string, string>(k, k switch
        {
            "what" => What,
            "where" => Where,
            "kind" => Kind ?? "",
            "sort" => Sort,
            "include_closed" => IncludeClosed ? "yes" : "",
            _ => "",
        })).Where(p => p.Value != "" || p.Key == "what");

    /// <summary>Every parameter except those named, for forms that resubmit the whole search.</summary>
    public IEnumerable<KeyValuePair<string, string>> AllFieldsExcept(params string[] keys) =>
        raw.Where(p => !keys.Contains(p.Key) && p.Key is not ("page" or "download"));

    private static DateRange ReadDateRange(IQueryCollection query, string prefix, string label, List<ValidationError> errors)
    {
        DateParts Parts(string side) => new(Value($"{prefix}_{side}_day"), Value($"{prefix}_{side}_month"), Value($"{prefix}_{side}_year"));
        string? Value(string key) => query.TryGetValue(key, out var v) ? v.FirstOrDefault()?.Trim() : null;

        var from = Parts("from");
        var to = Parts("to");
        var fromDate = ReadDate(from, $"{prefix}_from_day", $"{label} from", errors);
        var toDate = ReadDate(to, $"{prefix}_to_day", $"{label} to", errors);
        if (fromDate > toDate)
            errors.Add(new ValidationError($"{prefix}_from_day", $"{label} from must be the same as or before {label.ToLowerInvariant()} to"));
        return new DateRange(prefix, label, from, to, fromDate, toDate);
    }

    private static DateOnly? ReadDate(DateParts parts, string fieldId, string label, List<ValidationError> errors)
    {
        if (parts.IsEmpty) return null;
        if (int.TryParse(parts.Day, out var d) && int.TryParse(parts.Month, out var m) && int.TryParse(parts.Year, out var y)
            && y is >= 1800 and <= 2100 && m is >= 1 and <= 12 && d >= 1 && d <= DateTime.DaysInMonth(y, m))
        {
            return new DateOnly(y, m, d);
        }
        errors.Add(new ValidationError(fieldId, $"{label} must be a real date"));
        return null;
    }

    private static int? ReadAge(string value, string fieldId, string label, List<ValidationError> errors)
    {
        if (value == "") return null;
        if (int.TryParse(value, out var age) && age is >= 0 and <= 99) return age;
        errors.Add(new ValidationError(fieldId, $"{label} must be a whole number between 0 and 99"));
        return null;
    }
}
