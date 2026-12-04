using System.Text;
using EprModelValidation.Records;

namespace EprModelValidation.Search;

/// <summary>One searchable record: an education provider or a provider group.</summary>
public sealed class SearchDocument
{
    private SearchDocument(RecordKind kind, string id, string name, EstablishmentRecord? establishment, GroupRecord? group)
    {
        Kind = kind;
        Id = id;
        Name = name;
        Establishment = establishment;
        Group = group;
        NameText = Text.Normalise(name);
    }

    public RecordKind Kind { get; }
    public string Id { get; }
    public string Name { get; }
    public EstablishmentRecord? Establishment { get; }
    public GroupRecord? Group { get; }
    public string NameText { get; }
    public string PlaceText { get; private init; } = "";
    public string? PostcodeKey { get; private init; }

    public string? Status => Establishment?.Status ?? Group?.Status;
    public DateOnly? OpenDate => Establishment?.OpenDate ?? Group?.OpenDate;
    public DateOnly? CloseDate => Establishment?.CloseDate ?? Group?.CloseDate;
    public string? LocalAuthority => Establishment?.LocalAuthority ?? Group?.LocalAuthority;
    public string? Region => Establishment?.Region ?? Group?.Region;
    public Address Address => Establishment?.Address ?? Group!.Address;
    public string Url => Kind == RecordKind.Provider ? $"/establishment/{Id}" : $"/group/{Id}";

    public static SearchDocument For(EstablishmentRecord record) => new(RecordKind.Provider, record.Urn.ToString(), record.Name, record, null)
    {
        PlaceText = Text.Normalise(string.Join(' ', record.Address.Line1, record.Address.Line2, record.Address.Line3,
            record.Address.Town, record.Address.County, record.LocalAuthority, record.District)),
        PostcodeKey = Text.PostcodeKey(record.Address.Postcode),
    };

    public static SearchDocument For(GroupRecord group) => new(RecordKind.Group, group.Uid, group.Name, null, group)
    {
        PlaceText = Text.Normalise(string.Join(' ', group.Address.Line1, group.Address.Line2, group.Address.Line3,
            group.Address.Town, group.Address.County, group.LocalAuthority)),
        PostcodeKey = Text.PostcodeKey(group.Address.Postcode),
    };
}

public static class Text
{
    /// <summary>Lower case, "&amp;" as "and", apostrophes dropped, other punctuation as spaces.</summary>
    public static string Normalise(string? value)
    {
        if (string.IsNullOrWhiteSpace(value)) return "";
        var builder = new StringBuilder(value.Length);
        foreach (var c in value.ToLowerInvariant().Replace("&", " and "))
        {
            if (char.IsLetterOrDigit(c)) builder.Append(c);
            else if (c is '\'' or '’') continue;
            else builder.Append(' ');
        }
        return string.Join(' ', builder.ToString().Split(' ', StringSplitOptions.RemoveEmptyEntries));
    }

    public static string? PostcodeKey(string? postcode)
    {
        if (string.IsNullOrWhiteSpace(postcode)) return null;
        return new string(postcode.Where(char.IsLetterOrDigit).ToArray()).ToUpperInvariant();
    }
}
