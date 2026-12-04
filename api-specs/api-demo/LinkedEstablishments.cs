using System.Globalization;
using System.Text.Json.Nodes;
using Npgsql;
using NpgsqlTypes;

namespace ApiDemo;

/// <summary>
/// Builds linkedEstablishments, as the linked establishments API specification
/// describes, for a set of establishments in one query round.
/// </summary>
internal static class LinkedEstablishments
{
    // Fixed lookup IDs, pinned to their names by check constraints in the schema.
    private const int OutcomeClosed = 1;
    private const int OutcomeOpened = 2;
    private const int SixthFormPartnership = 1;

    // An establishment is published when its status is Open or Closed.
    private const string PublishedSql = """
        published AS (
            SELECT l.establishment_id
            FROM establishment_lifecycle l
            JOIN establishment_status st USING (establishment_status_id)
            WHERE st.code IN (1, 2)
        ),
        -- Reorganisations with a participant that isn't published are left out whole.
        hidden_reorganisation AS (
            SELECT DISTINCT rp.establishment_reorganisation_id
            FROM reorganisation_participant rp
            WHERE NOT EXISTS (SELECT 1 FROM published p WHERE p.establishment_id = rp.establishment_id)
        )
        """;

    private const string PairSql = $"""
        WITH {PublishedSql},
        pairs AS (
            SELECT 'succession' AS kind, s.predecessor_establishment_id AS from_id,
                   s.successor_establishment_id AS to_id, s.establishment_reorganisation_id, s.effective_date
            FROM establishment_succession s
            WHERE s.predecessor_establishment_id = ANY($1) OR s.successor_establishment_id = ANY($1)
            UNION ALL
            SELECT 'transfer', t.origin_establishment_id, t.recipient_establishment_id,
                   t.establishment_reorganisation_id, t.effective_date
            FROM establishment_provision_transfer t
            WHERE t.origin_establishment_id = ANY($1) OR t.recipient_establishment_id = ANY($1)
        )
        SELECT p.kind, p.from_id, p.to_id, fe.urn AS from_urn, te.urn AS to_urn,
               p.effective_date,
               -- The ordering date of a grouped pair is its reorganisation's date.
               coalesce(r.effective_date,
                   (SELECT min(l.open_date) FROM reorganisation_participant rp
                      JOIN establishment_lifecycle l ON l.establishment_id = rp.establishment_id
                     WHERE rp.establishment_reorganisation_id = r.establishment_reorganisation_id
                       AND rp.reorganisation_outcome_id = 2),  -- Opened
                   (SELECT max(l.close_date) FROM reorganisation_participant rp
                      JOIN establishment_lifecycle l ON l.establishment_id = rp.establishment_id
                     WHERE rp.establishment_reorganisation_id = r.establishment_reorganisation_id
                       AND rp.reorganisation_outcome_id = 1)) AS reorganisation_date  -- Closed
        FROM pairs p
        JOIN establishment fe ON fe.establishment_id = p.from_id
        JOIN establishment te ON te.establishment_id = p.to_id
        LEFT JOIN establishment_reorganisation r
               ON r.establishment_reorganisation_id = p.establishment_reorganisation_id
        WHERE EXISTS (SELECT 1 FROM published pb WHERE pb.establishment_id = p.from_id)
          AND EXISTS (SELECT 1 FROM published pb WHERE pb.establishment_id = p.to_id)
          AND (p.establishment_reorganisation_id IS NULL OR p.establishment_reorganisation_id NOT IN
               (SELECT establishment_reorganisation_id FROM hidden_reorganisation))
        """;

    private const string AssociationSql = $"""
        WITH {PublishedSql}
        SELECT a.first_establishment_id, a.second_establishment_id,
               fe.urn AS first_urn, se.urn AS second_urn,
               t.establishment_association_type_id AS type_id, t.name AS type_name, a.link_date
        FROM establishment_association a
        JOIN establishment_association_type t USING (establishment_association_type_id)
        JOIN establishment fe ON fe.establishment_id = a.first_establishment_id
        JOIN establishment se ON se.establishment_id = a.second_establishment_id
        WHERE (a.first_establishment_id = ANY($1) OR a.second_establishment_id = ANY($1))
          AND EXISTS (SELECT 1 FROM published pb WHERE pb.establishment_id = a.first_establishment_id)
          AND EXISTS (SELECT 1 FROM published pb WHERE pb.establishment_id = a.second_establishment_id)
        """;

    private const string ReorganisationSql = $"""
        WITH {PublishedSql},
        listed AS (
            SELECT DISTINCT rp.establishment_reorganisation_id
            FROM reorganisation_participant rp
            WHERE rp.establishment_id = ANY($1)
              AND rp.establishment_reorganisation_id NOT IN
                  (SELECT establishment_reorganisation_id FROM hidden_reorganisation)
        )
        SELECT r.establishment_reorganisation_id, r.effective_date,
               pat.reorganisation_pattern_id AS pattern_id, pat.name AS pattern_name,
               cause.reorganisation_cause_id AS cause_id, cause.name AS cause_name,
               rp.establishment_id, rp.reorganisation_outcome_id AS outcome_id, oc.name AS outcome_name,
               ARRAY(SELECT ef.reorganisation_effect_type_id
                       FROM reorganisation_effect f
                       JOIN reorganisation_effect_type ef USING (reorganisation_effect_type_id)
                      WHERE f.reorganisation_participant_id = rp.reorganisation_participant_id
                      ORDER BY ef.reorganisation_effect_type_id) AS effect_ids,
               ARRAY(SELECT ef.name
                       FROM reorganisation_effect f
                       JOIN reorganisation_effect_type ef USING (reorganisation_effect_type_id)
                      WHERE f.reorganisation_participant_id = rp.reorganisation_participant_id
                      ORDER BY ef.reorganisation_effect_type_id) AS effect_names,
               e.urn, e.name, st.code::text AS status_code, st.name AS status_name,
               l.open_date, l.close_date,
               reo.code AS opened_code, reo.name AS opened_name,
               rec.code AS closed_code, rec.name AS closed_name
        FROM listed
        JOIN establishment_reorganisation r USING (establishment_reorganisation_id)
        JOIN reorganisation_pattern pat USING (reorganisation_pattern_id)
        LEFT JOIN reorganisation_cause cause USING (reorganisation_cause_id)
        JOIN reorganisation_participant rp ON rp.establishment_reorganisation_id = r.establishment_reorganisation_id
        JOIN reorganisation_outcome oc ON oc.reorganisation_outcome_id = rp.reorganisation_outcome_id
        JOIN establishment e ON e.establishment_id = rp.establishment_id
        JOIN establishment_lifecycle l ON l.establishment_id = e.establishment_id
        JOIN establishment_status st ON st.establishment_status_id = l.establishment_status_id
        LEFT JOIN reason_establishment_opened reo
               ON reo.reason_establishment_opened_id = l.reason_establishment_opened_id
        LEFT JOIN reason_establishment_closed rec
               ON rec.reason_establishment_closed_id = l.reason_establishment_closed_id
        """;

    private const string ReorganisationPairSql = """
        SELECT 'succession' AS kind, s.establishment_reorganisation_id, pe.urn AS from_urn, se.urn AS to_urn
        FROM establishment_succession s
        JOIN establishment pe ON pe.establishment_id = s.predecessor_establishment_id
        JOIN establishment se ON se.establishment_id = s.successor_establishment_id
        WHERE s.establishment_reorganisation_id = ANY($1)
        UNION ALL
        SELECT 'transfer', t.establishment_reorganisation_id, oe.urn, re.urn
        FROM establishment_provision_transfer t
        JOIN establishment oe ON oe.establishment_id = t.origin_establishment_id
        JOIN establishment re ON re.establishment_id = t.recipient_establishment_id
        WHERE t.establishment_reorganisation_id = ANY($1)
        """;

    /// <returns>linkedEstablishments for each establishment that has any links.</returns>
    public static async Task<Dictionary<Guid, JsonObject>> ReadAsync(
        NpgsqlConnection connection, Guid[] ids, bool includeReorganisations, CancellationToken ct)
    {
        var lists = ids.ToDictionary(id => id, _ => new Lists());
        if (ids.Length == 0 || !await HasLinkTablesAsync(connection, ct))
        {
            return [];
        }

        await ReadPairsAsync(connection, ids, lists, ct);
        await ReadAssociationsAsync(connection, ids, lists, ct);
        if (includeReorganisations)
        {
            await ReadReorganisationsAsync(connection, ids, lists, ct);
        }

        var result = new Dictionary<Guid, JsonObject>();
        foreach (var (id, l) in lists)
        {
            var payload = new Obj()
                .Add("reorganisations", Ordered(l.Reorganisations
                    .OrderBy(r => r.Date is null)
                    .ThenBy(r => r.Date, StringComparer.Ordinal)
                    .ThenBy(r => r.Id, StringComparer.Ordinal)
                    .Select(r => r.Json.DeepClone())))
                .Add("precededBy", Links(l.PrecededBy))
                .Add("succeededBy", Links(l.SucceededBy))
                .Add("receivedProvisionFrom", Links(l.ReceivedProvisionFrom))
                .Add("gaveProvisionTo", Links(l.GaveProvisionTo))
                .Add("associations", Ordered(l.Associations
                    .OrderBy(a => a.DateLinked is null)
                    .ThenBy(a => a.DateLinked, StringComparer.Ordinal)
                    .ThenBy(a => a.OtherUrn)
                    .Select(a => a.Json)))
                .Build();
            if (payload is not null)
            {
                result[id] = payload;
            }
        }
        return result;
    }

    private static async Task ReadPairsAsync(
        NpgsqlConnection connection, Guid[] ids, Dictionary<Guid, Lists> lists, CancellationToken ct)
    {
        await using var command = Command(connection, PairSql, ids);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var row = new Row(reader);
        while (await reader.ReadAsync(ct))
        {
            var succession = row.S("kind") == "succession";
            var fromId = row.G("from_id");
            var toId = row.G("to_id");
            var effectiveDate = row.D("effective_date");
            var orderingDate = effectiveDate ?? row.D("reorganisation_date");
            if (lists.TryGetValue(fromId, out var from))
            {
                (succession ? from.SucceededBy : from.GaveProvisionTo)
                    .Add(new Link(row.I("to_urn")!.Value, effectiveDate, orderingDate));
            }
            if (lists.TryGetValue(toId, out var to))
            {
                (succession ? to.PrecededBy : to.ReceivedProvisionFrom)
                    .Add(new Link(row.I("from_urn")!.Value, effectiveDate, orderingDate));
            }
        }
    }

    private static async Task ReadAssociationsAsync(
        NpgsqlConnection connection, Guid[] ids, Dictionary<Guid, Lists> lists, CancellationToken ct)
    {
        await using var command = Command(connection, AssociationSql, ids);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var row = new Row(reader);
        while (await reader.ReadAsync(ct))
        {
            var typeId = row.I("type_id")!.Value;
            var type = new JsonObject
            {
                ["code"] = typeId.ToString(CultureInfo.InvariantCulture),
                ["name"] = row.S("type_name"),
            };
            var dateLinked = row.D("link_date");
            var firstUrn = row.I("first_urn")!.Value;
            var secondUrn = row.I("second_urn")!.Value;
            // In a sixth-form partnership the first establishment is the centre.
            // A children's centre association has no direction, so no role.
            var sixthForm = typeId == SixthFormPartnership;
            if (lists.TryGetValue(row.G("first_establishment_id"), out var first))
            {
                first.Associations.Add(Association(type, secondUrn, sixthForm ? "Participating school" : null, dateLinked));
            }
            if (lists.TryGetValue(row.G("second_establishment_id"), out var second))
            {
                second.Associations.Add(Association(type, firstUrn, sixthForm ? "Sixth-form centre" : null, dateLinked));
            }
        }
    }

    private static async Task ReadReorganisationsAsync(
        NpgsqlConnection connection, Guid[] ids, Dictionary<Guid, Lists> lists, CancellationToken ct)
    {
        var reorganisations = new Dictionary<Guid, Reorganisation>();
        await using (var command = Command(connection, ReorganisationSql, ids))
        await using (var reader = await command.ExecuteReaderAsync(ct))
        {
            var row = new Row(reader);
            while (await reader.ReadAsync(ct))
            {
                var id = row.G("establishment_reorganisation_id");
                if (!reorganisations.TryGetValue(id, out var r))
                {
                    r = new Reorganisation(id,
                        Coded(row.I("pattern_id"), row.S("pattern_name"))!,
                        Coded(row.I("cause_id"), row.S("cause_name")),
                        row.D("effective_date"));
                    reorganisations[id] = r;
                }
                var effectIds = reader.GetFieldValue<int[]>(reader.GetOrdinal("effect_ids"));
                var effectNames = reader.GetFieldValue<string[]>(reader.GetOrdinal("effect_names"));
                r.Participants.Add(new Participant(
                    row.G("establishment_id"),
                    row.I("urn")!.Value,
                    row.I("outcome_id")!.Value,
                    new Obj()
                        .Add("establishment", new Obj()
                            .Add("urn", row.I("urn")!.Value.ToString(CultureInfo.InvariantCulture))
                            .Add("establishmentName", row.S("name"))
                            .Add("url", Url(row.I("urn")!.Value))
                            .Add("establishmentStatus", Coded(row.S("status_code"), row.S("status_name")))
                            .Add("openDate", row.D("open_date"))
                            .Add("closedDate", row.D("close_date"))
                            .Add("reasonProviderOpened", Coded(row.S("opened_code"), row.S("opened_name")))
                            .Add("reasonProviderClosed", Coded(row.S("closed_code"), row.S("closed_name")))
                            .Build())
                        .Add("outcome", Coded(row.I("outcome_id"), row.S("outcome_name")))
                        .Add("effects", Ordered(effectIds.Zip(effectNames, (code, name) => Coded(code, name))))
                        .Build()!,
                    row.D("open_date"),
                    row.D("close_date")));
            }
        }

        if (reorganisations.Count == 0)
        {
            return;
        }

        await using (var command = new NpgsqlCommand(ReorganisationPairSql, connection))
        {
            command.Parameters.Add(new NpgsqlParameter
            {
                NpgsqlDbType = NpgsqlDbType.Array | NpgsqlDbType.Uuid,
                Value = reorganisations.Keys.ToArray(),
            });
            await using var reader = await command.ExecuteReaderAsync(ct);
            var row = new Row(reader);
            while (await reader.ReadAsync(ct))
            {
                var r = reorganisations[row.G("establishment_reorganisation_id")];
                (row.S("kind") == "succession" ? r.Successions : r.Transfers)
                    .Add((row.I("from_urn")!.Value, row.I("to_urn")!.Value));
            }
        }

        foreach (var r in reorganisations.Values)
        {
            var listed = new Listed(r.Id.ToString(), r.OrderingDate(), r.ToJson());
            foreach (var participant in r.Participants)
            {
                if (lists.TryGetValue(participant.EstablishmentId, out var l))
                {
                    l.Reorganisations.Add(listed);
                }
            }
        }
    }

    // ---------------------------------------------------------------- helpers

    // Databases built before the reorganisation and association tables existed
    // still serve every other field; they just have no linkedEstablishments.
    private static async Task<bool> HasLinkTablesAsync(NpgsqlConnection connection, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand("""
            SELECT to_regclass('establishment.reorganisation_participant') IS NOT NULL
               AND to_regclass('establishment.establishment_succession') IS NOT NULL
               AND to_regclass('establishment.establishment_provision_transfer') IS NOT NULL
               AND to_regclass('establishment.establishment_association') IS NOT NULL
            """, connection);
        return await command.ExecuteScalarAsync(ct) is true;
    }

    private static NpgsqlCommand Command(NpgsqlConnection connection, string sql, Guid[] ids)
    {
        var command = new NpgsqlCommand(sql, connection);
        command.Parameters.Add(new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Array | NpgsqlDbType.Uuid, Value = ids });
        return command;
    }

    private static string Url(int urn) => $"/v1/establishments/{urn.ToString(CultureInfo.InvariantCulture)}";

    private static AssociationItem Association(JsonObject type, int otherUrn, string? role, string? dateLinked) =>
        new(otherUrn, dateLinked, new Obj()
            .Add("associationType", type.DeepClone())
            .Add("url", Url(otherUrn))
            .Add("role", role)
            .Add("dateLinked", dateLinked)
            .Build()!);

    private static JsonArray? Links(List<Link> links) => Ordered(links
        .OrderBy(link => link.OrderingDate is null)
        .ThenBy(link => link.OrderingDate, StringComparer.Ordinal)
        .ThenBy(link => link.Urn)
        .Select(link => new Obj()
            .Add("url", Url(link.Urn))
            .Add("effectiveDate", link.EffectiveDate)
            .Build()));

    private static JsonArray? Ordered(IEnumerable<JsonNode?> items)
    {
        var array = new JsonArray();
        foreach (var item in items)
        {
            if (item is not null) array.Add(item);
        }
        return array.Count > 0 ? array : null;
    }

    private static JsonObject? Coded(int? code, string? name) =>
        code is null ? null : Coded(code.Value.ToString(CultureInfo.InvariantCulture), name);

    private static JsonObject? Coded(string? code, string? name) =>
        string.IsNullOrWhiteSpace(code) || string.IsNullOrWhiteSpace(name)
            ? null
            : new JsonObject { ["code"] = code, ["name"] = name };

    // ---------------------------------------------------------------- shapes

    private sealed class Lists
    {
        public List<Listed> Reorganisations { get; } = [];
        public List<Link> PrecededBy { get; } = [];
        public List<Link> SucceededBy { get; } = [];
        public List<Link> ReceivedProvisionFrom { get; } = [];
        public List<Link> GaveProvisionTo { get; } = [];
        public List<AssociationItem> Associations { get; } = [];
    }

    private sealed record Link(int Urn, string? EffectiveDate, string? OrderingDate);

    private sealed record Listed(string Id, string? Date, JsonObject Json);

    private sealed record AssociationItem(int OtherUrn, string? DateLinked, JsonObject Json);

    private sealed record Participant(
        Guid EstablishmentId, int Urn, int OutcomeId, JsonObject Json, string? OpenDate, string? CloseDate);

    private sealed class Reorganisation(Guid id, JsonObject pattern, JsonObject? cause, string? effectiveDate)
    {
        public Guid Id { get; } = id;
        public List<Participant> Participants { get; } = [];
        public List<(int From, int To)> Successions { get; } = [];
        public List<(int From, int To)> Transfers { get; } = [];

        // Effective date; else the earliest opening of an Opened participant;
        // else the latest closing of a Closed participant.
        public string? OrderingDate() =>
            effectiveDate
            ?? Participants.Where(p => p.OutcomeId == OutcomeOpened && p.OpenDate is not null)
                .Select(p => p.OpenDate).Min(StringComparer.Ordinal)
            ?? Participants.Where(p => p.OutcomeId == OutcomeClosed && p.CloseDate is not null)
                .Select(p => p.CloseDate).Max(StringComparer.Ordinal);

        public JsonObject ToJson() => new Obj()
            .Add("reorganisationId", Id.ToString())
            .Add("pattern", pattern)
            .Add("cause", cause)
            .Add("effectiveDate", effectiveDate)
            .Add("participants", Ordered(Participants.OrderBy(p => p.Urn).Select(p => p.Json)))
            .Add("successionPairs", Ordered(Successions.OrderBy(p => p.From).ThenBy(p => p.To)
                .Select(p => (JsonNode)new JsonObject
                {
                    ["predecessorUrn"] = p.From.ToString(CultureInfo.InvariantCulture),
                    ["successorUrn"] = p.To.ToString(CultureInfo.InvariantCulture),
                })))
            .Add("transferPairs", Ordered(Transfers.OrderBy(p => p.From).ThenBy(p => p.To)
                .Select(p => (JsonNode)new JsonObject
                {
                    ["originUrn"] = p.From.ToString(CultureInfo.InvariantCulture),
                    ["recipientUrn"] = p.To.ToString(CultureInfo.InvariantCulture),
                })))
            .Build()!;
    }
}
