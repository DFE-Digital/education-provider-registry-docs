using System.Globalization;
using EprModelValidation.Records;

namespace EprModelValidation.Controllers;

/// <summary>Display formatting shared by the views.</summary>
public static class Format
{

    public static string? Date(DateOnly? date) => date?.ToString("d MMM yyyy", CultureInfo.InvariantCulture);

    public static string Number(int value) => value.ToString("N0", CultureInfo.InvariantCulture);

    /// <summary>GOV.UK tag colour for a status or reorganisation outcome.</summary>
    public static string TagClass(string? value) => value switch
    {
        "Open" or "Continued" => "govuk-tag--green",
        "Opened" => "govuk-tag--blue",
        "Closed" => "govuk-tag--grey",
        "Proposed to open" => "govuk-tag--light-blue",
        "Open, but proposed to close" => "govuk-tag--yellow",
        _ => "govuk-tag--grey",
    };

    /// <summary>The prototype's "Academy (Academy converter)" style.</summary>
    public static string ProviderType(EstablishmentRecord record) => $"{Singular(record.TypeCategory)} ({record.TypeName})";

    public static string ProviderType(string? category, string typeName) =>
        category is null ? typeName : $"{Singular(category)} ({typeName})";

    public static string Singular(string category) => category switch
    {
        "Academies" => "Academy",
        "Local authority maintained schools" => "Maintained school",
        "Free Schools" => "Free school",
        "Independent schools" => "Independent school",
        "Special schools" => "Special school",
        "Colleges" => "College",
        "Universities" => "University",
        "Welsh schools" => "Welsh school",
        "Other types" => "Other",
        "Children's Centres" => "Children's centre",
        _ => category,
    };

    public static string? Website(string? url) =>
        string.IsNullOrWhiteSpace(url) ? null : url.StartsWith("http", StringComparison.OrdinalIgnoreCase) ? url : "http://" + url;

    public static string WebsiteLabel(string url) =>
        url.Replace("https://", "").Replace("http://", "").TrimEnd('/');

    public static string Percent(int part, int whole) =>
        whole == 0 ? "" : $" ({(part * 100.0 / whole).ToString("0.00", CultureInfo.InvariantCulture)}%)";
}
