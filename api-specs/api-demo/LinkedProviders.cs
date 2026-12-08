using System.Globalization;
using System.Text.Json.Nodes;
using Npgsql;
using NpgsqlTypes;

namespace ApiDemo;

/// <summary>
/// Builds linkedProviders, as the linked education providers API specification
/// describes, for a set of education providers in one query round.
/// </summary>
internal static class LinkedProviders
{
    // Fixed lookup IDs, pinned to their names by check constraints in the schema.
    private const int OutcomeClosed = 1;
    private const int OutcomeOpened = 2;
    private const int SixthFormPartnership = 1;

    // An education provider is published when its status is Open or Closed.
    private const string PublishedSql = """
        published AS (
            SELECT l.provider_id
            FROM provider_lifecycle l
            JOIN provider_status st USING (provider_status_id)
            WHERE st.code IN (1, 2)
        ),
        -- Reorganisations with a participant that isn't published are left out whole.
        hidden_reorganisation AS (
            SELECT DISTINCT rp.provider_reorganisation_id
            FROM reorganisation_participant rp
            WHERE NOT EXISTS (SELECT 1 FROM published p WHERE p.provider_id = rp.provider_id)
        )
        """;

    private const string PairSql = $"""
        WITH {PublishedSql},
        pairs AS (
            SELECT 'succession' AS kind, s.predecessor_provider_id AS from_id,
                   s.successor_provider_id AS to_id, s.provider_reorganisation_id, s.effective_date
            FROM provider_succession s
            WHERE s.predecessor_provider_id = ANY($1) OR s.successor_provider_id = ANY($1)
            UNION ALL
            SELECT 'transfer', t.origin_provider_id, t.recipient_provider_id,
                   t.provider_reorganisation_id, t.effective_date
            FROM provider_provision_transfer t
            WHERE t.origin_provider_id = ANY($1) OR t.recipient_provider_id = ANY($1)
        )
        SELECT p.kind, p.from_id, p.to_id, fe.urn AS from_urn, te.urn AS to_urn,
               p.effective_date,
               -- The ordering date of a grouped pair is its reorganisation's date.
               coalesce(r.effective_date,
                   (SELECT min(l.open_date) FROM reorganisation_participant rp
                      JOIN provider_lifecycle l ON l.provider_id = rp.provider_id
                     WHERE rp.provider_reorganisation_id = r.provider_reorganisation_id
                       AND rp.reorganisation_outcome_id = 2),  -- Opened
                   (SELECT max(l.close_date) FROM reorganisation_participant rp
                      JOIN provider_lifecycle l ON l.provider_id = rp.provider_id
                     WHERE rp.provider_reorganisation_id = r.provider_reorganisation_id
                       AND rp.reorganisation_outcome_id = 1)) AS reorganisation_date  -- Closed
        FROM pairs p
        JOIN provider fe ON fe.provider_id = p.from_id
        JOIN provider te ON te.provider_id = p.to_id
        LEFT JOIN provider_reorganisation r
               ON r.provider_reorganisation_id = p.provider_reorganisation_id
        WHERE EXISTS (SELECT 1 FROM published pb WHERE pb.provider_id = p.from_id)
          AND EXISTS (SELECT 1 FROM published pb WHERE pb.provider_id = p.to_id)
          AND (p.provider_reorganisation_id IS NULL OR p.provider_reorganisation_id NOT IN
               (SELECT provider_reorganisation_id FROM hidden_reorganisation))
        """;

    private const string AssociationSql = $"""
        WITH {PublishedSql}
        SELECT a.first_provider_id, a.second_provider_id,
               fe.urn AS first_urn, se.urn AS second_urn,
               t.provider_association_type_id AS type_id, t.name AS type_name, a.link_date
        FROM provider_association a
        JOIN provider_association_type t USING (provider_association_type_id)
        JOIN provider fe ON fe.provider_id = a.first_provider_id
        JOIN provider se ON se.provider_id = a.second_provider_id
        WHERE (a.first_provider_id = ANY($1) OR a.second_provider_id = ANY($1))
          AND EXISTS (SELECT 1 FROM published pb WHERE pb.provider_id = a.first_provider_id)
          AND EXISTS (SELECT 1 FROM published pb WHERE pb.provider_id = a.second_provider_id)
        """;

    private const string ReorganisationSql = $"""
        WITH {PublishedSql},
        listed AS (
            SELECT DISTINCT rp.provider_reorganisation_id
            FROM reorganisation_participant rp
            WHERE rp.provider_id = ANY($1)
              AND rp.provider_reorganisation_id NOT IN
                  (SELECT provider_reorganisation_id FROM hidden_reorganisation)
        )
        SELECT r.provider_reorganisation_id, r.effective_date,
               pat.reorganisation_pattern_id AS pattern_id, pat.name AS pattern_name,
               cause.reorganisation_cause_id AS cause_id, cause.name AS cause_name,
               rp.provider_id, rp.reorganisation_outcome_id AS outcome_id, oc.name AS outcome_name,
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
        JOIN provider_reorganisation r USING (provider_reorganisation_id)
        JOIN reorganisation_pattern pat USING (reorganisation_pattern_id)
        LEFT JOIN reorganisation_cause cause USING (reorganisation_cause_id)
        JOIN reorganisation_participant rp ON rp.provider_reorganisation_id = r.provider_reorganisation_id
        JOIN reorganisation_outcome oc ON oc.reorganisation_outcome_id = rp.reorganisation_outcome_id
        JOIN provider e ON e.provider_id = rp.provider_id
        JOIN provider_lifecycle l ON l.provider_id = e.provider_id
        JOIN provider_status st ON st.provider_status_id = l.provider_status_id
        LEFT JOIN reason_provider_opened reo
               ON reo.reason_provider_opened_id = l.reason_provider_opened_id
        LEFT JOIN reason_provider_closed rec
               ON rec.reason_provider_closed_id = l.reason_provider_closed_id
        """;

    private const string ReorganisationPairSql = """
        SELECT 'succession' AS kind, s.provider_reorganisation_id, pe.urn AS from_urn, se.urn AS to_urn
        FROM provider_succession s
        JOIN provider pe ON pe.provider_id = s.predecessor_provider_id
        JOIN provider se ON se.provider_id = s.successor_provider_id
        WHERE s.provider_reorganisation_id = ANY($1)
        UNION ALL
        SELECT 'transfer', t.provider_reorganisation_id, oe.urn, re.urn
        FROM provider_provision_transfer t
        JOIN provider oe ON oe.provider_id = t.origin_provider_id
        JOIN provider re ON re.provider_id = t.recipient_provider_id
        WHERE t.provider_reorganisation_id = ANY($1)
        """;

    /// <returns>linkedProviders for each education provider that has any links.</returns>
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
            // In a sixth-form partnership the first education provider is the centre.
            // A children's centre association has no direction, so no role.
            var sixthForm = typeId == SixthFormPartnership;
            if (lists.TryGetValue(row.G("first_provider_id"), out var first))
            {
                first.Associations.Add(Association(type, secondUrn, sixthForm ? "Participating school" : null, dateLinked));
            }
            if (lists.TryGetValue(row.G("second_provider_id"), out var second))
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
                var id = row.G("provider_reorganisation_id");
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
                    row.G("provider_id"),
                    row.I("urn")!.Value,
                    row.I("outcome_id")!.Value,
                    new Obj()
                        .Add("educationProvider", new Obj()
                            .Add("urn", row.I("urn")!.Value.ToString(CultureInfo.InvariantCulture))
                            .Add("educationProviderName", row.S("name"))
                            .Add("url", Url(row.I("urn")!.Value))
                            .Add("educationProviderStatus", Coded(row.S("status_code"), row.S("status_name")))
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
                var r = reorganisations[row.G("provider_reorganisation_id")];
                (row.S("kind") == "succession" ? r.Successions : r.Transfers)
                    .Add((row.I("from_urn")!.Value, row.I("to_urn")!.Value));
            }
        }

        foreach (var r in reorganisations.Values)
        {
            var listed = new Listed(r.Id.ToString(), r.OrderingDate(), r.ToJson());
            foreach (var participant in r.Participants)
            {
                if (lists.TryGetValue(participant.ProviderId, out var l))
                {
                    l.Reorganisations.Add(listed);
                }
            }
        }
    }

    // ---------------------------------------------------------------- helpers

    // Databases built before the reorganisation and association tables existed
    // still serve every other field; they just have no linkedProviders.
    private static async Task<bool> HasLinkTablesAsync(NpgsqlConnection connection, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand("""
            SELECT to_regclass('education_provider.reorganisation_participant') IS NOT NULL
               AND to_regclass('education_provider.provider_succession') IS NOT NULL
               AND to_regclass('education_provider.provider_provision_transfer') IS NOT NULL
               AND to_regclass('education_provider.provider_association') IS NOT NULL
            """, connection);
        return await command.ExecuteScalarAsync(ct) is true;
    }

    private static NpgsqlCommand Command(NpgsqlConnection connection, string sql, Guid[] ids)
    {
        var command = new NpgsqlCommand(sql, connection);
        command.Parameters.Add(new NpgsqlParameter { NpgsqlDbType = NpgsqlDbType.Array | NpgsqlDbType.Uuid, Value = ids });
        return command;
    }

    private static string Url(int urn) => $"/v1/education-providers/{urn.ToString(CultureInfo.InvariantCulture)}";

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
        Guid ProviderId, int Urn, int OutcomeId, JsonObject Json, string? OpenDate, string? CloseDate);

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
