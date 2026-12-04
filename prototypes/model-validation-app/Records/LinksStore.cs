using EprModelValidation.Data;
using Npgsql;

namespace EprModelValidation.Records;

public sealed record LinkedParticipant(int Urn, string Name, string Outcome, IReadOnlyList<string> Effects,
    string? Status = null, string? TypeName = null, DateOnly? OpenDate = null, DateOnly? CloseDate = null,
    string? OpenReason = null, string? CloseReason = null);

public sealed record LinkedPair(string Kind, int FromUrn, int ToUrn);

/// <summary>
/// A reorganisation, or a succession or provision transfer recorded without one.
/// Kind is "reorganisation", "succession" or "transfer".
/// </summary>
public sealed record LinkedItem(
    string Key, string Kind, string? Pattern, string? Cause, DateOnly? EffectiveDate,
    DateOnly? OrderingDate, string? OrderingDateSource, bool Direct, (int Urn, string Name)? Via,
    IReadOnlyList<LinkedParticipant> Participants, IReadOnlyList<LinkedPair> Pairs, IReadOnlyList<string> Warnings)
{
    public string Title(int focusUrn) => Titles.For(this, focusUrn);
}

public sealed record LinkedAssociation(string Type, DateOnly? DateLinked, IReadOnlyList<(LinkedParticipant Establishment, string Role)> Participants);

public sealed record EstablishmentLinks(bool Available, bool Connected, bool Truncated,
    IReadOnlyList<LinkedItem> Items, IReadOnlyList<LinkedAssociation> Associations)
{
    public static readonly EstablishmentLinks Unavailable = new(false, false, false, [], []);
}

/// <summary>
/// Reads every recorded link between an establishment and others: reorganisations
/// with their participants, effects and pairs; pairs recorded on their own; and
/// associations. Adapted from the timeline prototype's TimelineStore, reading the
/// new model only.
/// </summary>
public static class LinksStore
{
    private const int MaxSteps = 20;
    private const int MaxItems = 300;

    private sealed record Found(char Kind, Guid Id, Guid Matched);
    private sealed record Person(Guid Id, int Urn, string Name);
    private sealed record ReorganisationRow(Guid Id, string Pattern, string? Cause, DateOnly? EffectiveDate);
    private sealed record ParticipantRow(Guid ReorganisationId, Guid ParticipantId, Guid EstablishmentId, int Urn, string Name, string Outcome);
    private sealed record PairRow(Guid Id, Guid? ReorganisationId, DateOnly? EffectiveDate, Person From, Person To);

    public static async Task<EstablishmentLinks> LoadAsync(NpgsqlConnection connection, Guid rootId, int urn, bool connected, CancellationToken ct)
    {
        if (!await RegistryDatabase.HasRelationsAsync(connection, ct,
                "establishment.establishment_reorganisation", "establishment.reorganisation_participant",
                "establishment.establishment_succession", "establishment.establishment_provision_transfer",
                "establishment.establishment_association"))
        {
            return EstablishmentLinks.Unavailable;
        }

        // Breadth-first search over shared reorganisations and standalone pairs.
        var via = new Dictionary<(char Kind, Guid Id), Guid?>();
        var reached = new HashSet<Guid> { rootId };
        var frontier = new List<Guid> { rootId };
        var truncated = false;
        for (var step = 0; frontier.Count > 0; step++)
        {
            var added = new List<Found>();
            foreach (var item in await FindItemsAsync(connection, frontier.ToArray(), ct))
            {
                if (via.TryAdd((item.Kind, item.Id), item.Matched == rootId ? null : item.Matched)) added.Add(item);
            }
            if (!connected || added.Count == 0) break;
            var endpoints = await FindEndpointsAsync(connection,
                added.Where(a => a.Kind == 'r').Select(a => a.Id).ToArray(),
                added.Where(a => a.Kind == 's').Select(a => a.Id).ToArray(),
                added.Where(a => a.Kind == 't').Select(a => a.Id).ToArray(), ct);
            frontier = endpoints.Where(reached.Add).ToList();
            if (frontier.Count > 0 && (step + 1 >= MaxSteps || via.Count >= MaxItems))
            {
                truncated = true;
                break;
            }
        }

        var reorgIds = via.Keys.Where(k => k.Kind == 'r').Select(k => k.Id).ToArray();
        var reorganisations = await ReadReorganisationsAsync(connection, reorgIds, ct);
        var participants = await ReadParticipantsAsync(connection, reorgIds, ct);
        var effects = await ReadEffectsAsync(connection, participants.Select(p => p.ParticipantId).ToArray(), ct);
        var successions = await ReadPairsAsync(connection, SuccessionSql, reorgIds, via.Keys.Where(k => k.Kind == 's').Select(k => k.Id).ToArray(), ct);
        var transfers = await ReadPairsAsync(connection, TransferSql, reorgIds, via.Keys.Where(k => k.Kind == 't').Select(k => k.Id).ToArray(), ct);
        var associations = await ReadAssociationsAsync(connection, rootId, ct);

        var people = new Dictionary<Guid, Person>();
        foreach (var p in participants) people[p.EstablishmentId] = new Person(p.EstablishmentId, p.Urn, p.Name);
        foreach (var p in successions.Concat(transfers)) { people[p.From.Id] = p.From; people[p.To.Id] = p.To; }
        (int, string)? ViaRef(Guid? id) => id is Guid g && people.TryGetValue(g, out var person) ? (person.Urn, person.Name) : null;

        var items = new List<LinkedItem>();
        foreach (var r in reorganisations)
        {
            var pairs = successions.Where(s => s.ReorganisationId == r.Id).Select(s => new LinkedPair("succession", s.From.Urn, s.To.Urn))
                .Concat(transfers.Where(t => t.ReorganisationId == r.Id).Select(t => new LinkedPair("transfer", t.From.Urn, t.To.Urn)))
                .OrderBy(p => p.FromUrn).ThenBy(p => p.ToUrn).ToList();
            var members = participants.Where(p => p.ReorganisationId == r.Id)
                .Select(m => new LinkedParticipant(m.Urn, m.Name, m.Outcome, effects.GetValueOrDefault(m.ParticipantId) ?? []))
                .OrderBy(m => m.Urn).ToList();
            items.Add(new LinkedItem("r:" + r.Id, "reorganisation", r.Pattern, r.Cause, r.EffectiveDate, null, null,
                via[('r', r.Id)] is null, ViaRef(via[('r', r.Id)]), members, pairs, []));
        }
        foreach (var (kind, letter, rows) in new[] { ("succession", 's', successions), ("transfer", 't', transfers) })
        {
            foreach (var p in rows.Where(p => p.ReorganisationId is null && via.ContainsKey((letter, p.Id))))
            {
                var fromRole = kind == "succession" ? "Predecessor" : "Origin";
                var toRole = kind == "succession" ? "Successor" : "Recipient";
                items.Add(new LinkedItem(letter + ":" + p.Id, kind, null, null, p.EffectiveDate, null, null,
                    via[(letter, p.Id)] is null, ViaRef(via[(letter, p.Id)]),
                    [new(p.From.Urn, p.From.Name, fromRole, []), new(p.To.Urn, p.To.Name, toRole, [])],
                    [new LinkedPair(kind, p.From.Urn, p.To.Urn)], []));
            }
        }

        // Lifecycle facts for every establishment shown, read once.
        var shownUrns = items.SelectMany(i => i.Participants).Concat(associations.SelectMany(a => a.Participants.Select(p => p.Establishment)))
            .Select(p => p.Urn).Append(urn).Distinct().ToArray();
        var lifecycle = await ReadLifecycleAsync(connection, shownUrns, ct);
        LinkedParticipant Enrich(LinkedParticipant p) => lifecycle.TryGetValue(p.Urn, out var l)
            ? p with { Status = l.Status, TypeName = l.TypeName, OpenDate = l.OpenDate, CloseDate = l.CloseDate, OpenReason = l.OpenReason, CloseReason = l.CloseReason }
            : p;

        items = items.Select(i =>
        {
            var list = i.Participants.Select(Enrich).ToList();
            var (date, source) = i.EffectiveDate is DateOnly d ? (d, "Effective date")
                : i.Kind == "reorganisation"
                    ? DeriveDate(list.Where(p => p.Outcome == "Opened").Select(p => p.OpenDate), list.Where(p => p.Outcome == "Closed").Select(p => p.CloseDate))
                    : DeriveDate([list[1].OpenDate], [list[0].CloseDate]);
            return i with { Participants = list, OrderingDate = date, OrderingDateSource = source, Warnings = LifecycleWarnings(list, i.Pairs) };
        })
        .OrderBy(i => i.OrderingDate is null).ThenByDescending(i => i.OrderingDate).ThenBy(i => i.Key, StringComparer.Ordinal)
        .ToList();

        var enrichedAssociations = associations
            .Select(a => a with { Participants = a.Participants.Select(p => (Enrich(p.Establishment), p.Role)).ToList() })
            .ToList();
        return new EstablishmentLinks(true, connected, truncated, items, enrichedAssociations);
    }

    // The earliest opening of an establishment that opened, else the latest
    // closure of one that closed. Used for ordering and display only.
    private static (DateOnly?, string?) DeriveDate(IEnumerable<DateOnly?> openings, IEnumerable<DateOnly?> closures)
    {
        var opened = openings.Where(d => d is not null).Min();
        if (opened is not null) return (opened, "Opening date of the new provider");
        var closed = closures.Where(d => d is not null).Max();
        return closed is not null ? (closed, "Closing date") : (null, null);
    }

    // An origin with a Closed outcome that is currently recorded as open needs
    // review. A Continued origin can legitimately stay open.
    private static IReadOnlyList<string> LifecycleWarnings(IReadOnlyList<LinkedParticipant> participants, IReadOnlyList<LinkedPair> pairs) =>
        participants.Where(p => p.Outcome == "Closed"
                && p.Status?.StartsWith("Open", StringComparison.OrdinalIgnoreCase) == true
                && pairs.Any(pair => pair.FromUrn == p.Urn))
            .Select(p => $"{p.Name} ({p.Urn}) closed in this reorganisation but is recorded as {p.Status}.")
            .ToList();

    private static async Task<List<Found>> FindItemsAsync(NpgsqlConnection connection, Guid[] ids, CancellationToken ct)
    {
        const string sql = """
            SELECT 'r', establishment_reorganisation_id, establishment_id FROM reorganisation_participant WHERE establishment_id = ANY(@ids)
            UNION ALL
            SELECT 's', establishment_succession_id,
                   CASE WHEN predecessor_establishment_id = ANY(@ids) THEN predecessor_establishment_id ELSE successor_establishment_id END
            FROM establishment_succession
            WHERE establishment_reorganisation_id IS NULL AND (predecessor_establishment_id = ANY(@ids) OR successor_establishment_id = ANY(@ids))
            UNION ALL
            SELECT 't', establishment_provision_transfer_id,
                   CASE WHEN origin_establishment_id = ANY(@ids) THEN origin_establishment_id ELSE recipient_establishment_id END
            FROM establishment_provision_transfer
            WHERE establishment_reorganisation_id IS NULL AND (origin_establishment_id = ANY(@ids) OR recipient_establishment_id = ANY(@ids))
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("ids", ids);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<Found>();
        while (await reader.ReadAsync(ct)) result.Add(new Found(reader.GetString(0)[0], reader.GetGuid(1), reader.GetGuid(2)));
        return result;
    }

    private static async Task<List<Guid>> FindEndpointsAsync(NpgsqlConnection connection, Guid[] r, Guid[] s, Guid[] t, CancellationToken ct)
    {
        const string sql = """
            SELECT establishment_id FROM reorganisation_participant WHERE establishment_reorganisation_id = ANY(@r)
            UNION SELECT predecessor_establishment_id FROM establishment_succession WHERE establishment_succession_id = ANY(@s)
            UNION SELECT successor_establishment_id FROM establishment_succession WHERE establishment_succession_id = ANY(@s)
            UNION SELECT origin_establishment_id FROM establishment_provision_transfer WHERE establishment_provision_transfer_id = ANY(@t)
            UNION SELECT recipient_establishment_id FROM establishment_provision_transfer WHERE establishment_provision_transfer_id = ANY(@t)
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("r", r);
        command.Parameters.AddWithValue("s", s);
        command.Parameters.AddWithValue("t", t);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<Guid>();
        while (await reader.ReadAsync(ct)) result.Add(reader.GetGuid(0));
        return result;
    }

    private static async Task<List<ReorganisationRow>> ReadReorganisationsAsync(NpgsqlConnection connection, Guid[] ids, CancellationToken ct)
    {
        const string sql = """
            SELECT r.establishment_reorganisation_id, p.name, c.name, r.effective_date
            FROM establishment_reorganisation r
            JOIN reorganisation_pattern p ON p.reorganisation_pattern_id = r.reorganisation_pattern_id
            LEFT JOIN reorganisation_cause c ON c.reorganisation_cause_id = r.reorganisation_cause_id
            WHERE r.establishment_reorganisation_id = ANY(@ids)
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("ids", ids);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<ReorganisationRow>();
        while (await reader.ReadAsync(ct))
            result.Add(new ReorganisationRow(reader.GetGuid(0), reader.GetString(1), reader.Text(2), reader.Date(3)));
        return result;
    }

    private static async Task<List<ParticipantRow>> ReadParticipantsAsync(NpgsqlConnection connection, Guid[] ids, CancellationToken ct)
    {
        const string sql = """
            SELECT rp.establishment_reorganisation_id, rp.reorganisation_participant_id, e.establishment_id, e.urn, e.name, o.name
            FROM reorganisation_participant rp
            JOIN establishment e ON e.establishment_id = rp.establishment_id
            JOIN reorganisation_outcome o ON o.reorganisation_outcome_id = rp.reorganisation_outcome_id
            WHERE rp.establishment_reorganisation_id = ANY(@ids)
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("ids", ids);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<ParticipantRow>();
        while (await reader.ReadAsync(ct))
            result.Add(new ParticipantRow(reader.GetGuid(0), reader.GetGuid(1), reader.GetGuid(2), reader.GetInt32(3), reader.GetString(4), reader.GetString(5)));
        return result;
    }

    private static async Task<Dictionary<Guid, List<string>>> ReadEffectsAsync(NpgsqlConnection connection, Guid[] ids, CancellationToken ct)
    {
        const string sql = """
            SELECT x.reorganisation_participant_id, t.name
            FROM reorganisation_effect x
            JOIN reorganisation_effect_type t ON t.reorganisation_effect_type_id = x.reorganisation_effect_type_id
            WHERE x.reorganisation_participant_id = ANY(@ids)
            ORDER BY t.name
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("ids", ids);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new Dictionary<Guid, List<string>>();
        while (await reader.ReadAsync(ct))
        {
            var id = reader.GetGuid(0);
            if (!result.TryGetValue(id, out var list)) result[id] = list = [];
            list.Add(reader.GetString(1));
        }
        return result;
    }

    private const string SuccessionSql = """
        SELECT s.establishment_succession_id, s.establishment_reorganisation_id, s.effective_date,
               a.establishment_id, a.urn, a.name, b.establishment_id, b.urn, b.name
        FROM establishment_succession s
        JOIN establishment a ON a.establishment_id = s.predecessor_establishment_id
        JOIN establishment b ON b.establishment_id = s.successor_establishment_id
        WHERE s.establishment_reorganisation_id = ANY(@r) OR s.establishment_succession_id = ANY(@p)
        """;

    private const string TransferSql = """
        SELECT t.establishment_provision_transfer_id, t.establishment_reorganisation_id, t.effective_date,
               a.establishment_id, a.urn, a.name, b.establishment_id, b.urn, b.name
        FROM establishment_provision_transfer t
        JOIN establishment a ON a.establishment_id = t.origin_establishment_id
        JOIN establishment b ON b.establishment_id = t.recipient_establishment_id
        WHERE t.establishment_reorganisation_id = ANY(@r) OR t.establishment_provision_transfer_id = ANY(@p)
        """;

    private static async Task<List<PairRow>> ReadPairsAsync(NpgsqlConnection connection, string sql, Guid[] reorgIds, Guid[] pairIds, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("r", reorgIds);
        command.Parameters.AddWithValue("p", pairIds);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<PairRow>();
        while (await reader.ReadAsync(ct))
        {
            result.Add(new PairRow(reader.GetGuid(0), reader.IsDBNull(1) ? null : reader.GetGuid(1), reader.Date(2),
                new Person(reader.GetGuid(3), reader.GetInt32(4), reader.GetString(5)),
                new Person(reader.GetGuid(6), reader.GetInt32(7), reader.GetString(8))));
        }
        return result;
    }

    // Sixth-form partnerships have a centre and a participating school.
    // Children's centre associations have no direction.
    private static async Task<List<LinkedAssociation>> ReadAssociationsAsync(NpgsqlConnection connection, Guid rootId, CancellationToken ct)
    {
        const string sql = """
            SELECT t.name, a.link_date, a.establishment_association_type_id, first_e.urn, first_e.name, second_e.urn, second_e.name
            FROM establishment_association a
            JOIN establishment_association_type t ON t.establishment_association_type_id = a.establishment_association_type_id
            JOIN establishment first_e ON first_e.establishment_id = a.first_establishment_id
            JOIN establishment second_e ON second_e.establishment_id = a.second_establishment_id
            WHERE a.first_establishment_id = @root OR a.second_establishment_id = @root
            ORDER BY a.link_date DESC NULLS LAST, first_e.urn, second_e.urn
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("root", rootId);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<LinkedAssociation>();
        while (await reader.ReadAsync(ct))
        {
            var sixthForm = reader.GetInt32(2) == 1;
            result.Add(new LinkedAssociation(reader.GetString(0), reader.Date(1),
            [
                (new LinkedParticipant(reader.GetInt32(3), reader.GetString(4), "", []), sixthForm ? "Sixth-form centre" : "Associated establishment"),
                (new LinkedParticipant(reader.GetInt32(5), reader.GetString(6), "", []), sixthForm ? "Participating school" : "Associated establishment"),
            ]));
        }
        return result;
    }

    private static async Task<Dictionary<int, LinkedParticipant>> ReadLifecycleAsync(NpgsqlConnection connection, int[] urns, CancellationToken ct)
    {
        const string sql = """
            SELECT e.urn, l.open_date, l.close_date, opened.name, closed.name, status.name, t.name
            FROM establishment e
            JOIN establishment_type t ON t.establishment_type_id = e.establishment_type_id
            LEFT JOIN establishment_lifecycle l ON l.establishment_id = e.establishment_id
            LEFT JOIN reason_establishment_opened opened ON opened.reason_establishment_opened_id = l.reason_establishment_opened_id
            LEFT JOIN reason_establishment_closed closed ON closed.reason_establishment_closed_id = l.reason_establishment_closed_id
            LEFT JOIN establishment_status status ON status.establishment_status_id = l.establishment_status_id
            WHERE e.urn = ANY(@urns)
            """;
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("urns", urns);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new Dictionary<int, LinkedParticipant>();
        while (await reader.ReadAsync(ct))
        {
            result[reader.GetInt32(0)] = new LinkedParticipant(reader.GetInt32(0), "", "", [], reader.Text(5), reader.Text(6),
                reader.Date(1), reader.Date(2), reader.Text(3), reader.Text(4));
        }
        return result;
    }
}

/// <summary>Plain-English titles, because the model stores no title. Same wording rules as the prototype.</summary>
public static class Titles
{
    public static string For(LinkedItem item, int focusUrn)
    {
        if (item.Kind != "reorganisation")
        {
            var from = item.Participants[0];
            var to = item.Participants[1];
            return item.Kind == "succession"
                ? from.Urn == focusUrn ? $"Succeeded by {to.Name}" : to.Urn == focusUrn ? $"Succeeded {from.Name}" : $"{to.Name} succeeded {from.Name}"
                : $"Provision transferred from {from.Name} to {to.Name}";
        }

        var people = item.Participants;
        string Names(string outcome) => Join(people.Where(p => p.Outcome == outcome).Select(p => p.Name).ToList());
        var closed = Names("Closed");
        var opened = Names("Opened");
        var continued = Names("Continued");
        if (item.Pattern == "Succession")
        {
            var focus = people.FirstOrDefault(p => p.Urn == focusUrn);
            if (focus?.Outcome == "Closed" && opened != "") return $"Succeeded by {opened}";
            if (focus?.Outcome == "Opened" && closed != "") return $"Succeeded {closed}";
            return opened != "" && closed != "" ? $"{opened} succeeded {closed}" : "Succession";
        }
        return item.Pattern switch
        {
            "Merge" when closed != "" && continued != "" => $"{closed} merged into {continued}",
            "Merge" => "Provision merged into continuing establishments",
            "Amalgamation" when opened != "" => $"{opened} formed by amalgamation",
            "Amalgamation" when continued != "" => $"{closed} amalgamated into {continued}",
            "Split" when closed != "" => $"{closed} split",
            "Split" when continued != "" && opened != "" => $"{opened} split from {continued}",
            "Spin-out" when opened != "" => $"{opened} spun out",
            "Transfer between continuing establishments" => "Provision transferred between establishments",
            _ when closed != "" => $"{closed} reorganised",
            _ => "Establishments reorganised",
        };
    }

    private static string Join(IReadOnlyList<string> names) => names.Count switch
    {
        0 => "",
        1 => names[0],
        2 => $"{names[0]} and {names[1]}",
        _ => string.Join(", ", names.Take(names.Count - 1)) + " and " + names[^1],
    };
}
