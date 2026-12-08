using System.Globalization;
using Microsoft.VisualBasic.FileIO;

namespace ReorganisationTimeline;

public sealed record SourceLink(int FromUrn, int ToUrn, string ToName, string Label, DateOnly? LinkDate);

/// <summary>Public extract observations, kept separate from inferred event pairs.</summary>
public sealed class SourceLinks
{
    private readonly ILookup<int, SourceLink> byOrigin;

    public SourceLinks(TextReader reader)
    {
        using var csv = new TextFieldParser(reader);
        csv.SetDelimiters(",");
        var header = csv.ReadFields();
        if (header is null || !header.SequenceEqual(new[] { "URN", "LinkURN", "LinkName", "LinkType", "LinkEstablishedDate" }))
            throw new InvalidDataException("Unexpected establishment links CSV columns.");
        var rows = new List<SourceLink>();
        while (!csv.EndOfData)
        {
            var fields = csv.ReadFields()!;
            rows.Add(new SourceLink(int.Parse(fields[0], CultureInfo.InvariantCulture),
                int.Parse(fields[1], CultureInfo.InvariantCulture), fields[2], fields[3],
                string.IsNullOrWhiteSpace(fields[4]) ? null
                    : DateOnly.ParseExact(fields[4], "dd-MM-yyyy", CultureInfo.InvariantCulture)));
        }
        byOrigin = rows.ToLookup(r => r.FromUrn);
    }

    // Show the selected education provider's outgoing observations, as the live Links tab does.
    // For a connected event without that education provider, show observations among its members.
    public IReadOnlyList<SourceLink> ForParticipants(IReadOnlyList<ItemParticipant> participants, int enteredUrn)
    {
        var members = participants.Select(p => p.Urn).ToHashSet();
        IEnumerable<int> origins = members.Contains(enteredUrn) ? new[] { enteredUrn } : members;
        return origins.SelectMany(urn => byOrigin[urn]).Where(r => members.Contains(r.ToUrn))
            .OrderBy(r => r.FromUrn).ThenBy(r => r.ToUrn).ToList();
    }
}
