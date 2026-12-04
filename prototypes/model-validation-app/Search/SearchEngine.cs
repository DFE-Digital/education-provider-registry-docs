using System.Diagnostics;
using System.Text.RegularExpressions;
using EprModelValidation.Data;
using EprModelValidation.Records;
using Npgsql;

namespace EprModelValidation.Search;

public sealed record FacetOption(string Value, string Label, int Count, bool Selected);

public sealed record FacetView(Facet Facet, IReadOnlyList<FacetOption> Options);

public sealed record TypeGroupView(string Category, IReadOnlyList<FacetOption> Types)
{
    public int SelectedCount => Types.Count(t => t.Selected);
}

/// <summary>One SQL statement the page ran, with how long it took.</summary>
public sealed record QueryTiming(string Label, double Milliseconds, int Rows,
    string? Sql = null, IReadOnlyList<NpgsqlParameter>? Parameters = null);

public sealed class SearchResults
{
    public required SearchRequest Request { get; init; }
    public required int Total { get; init; }
    public required IReadOnlyList<SearchDocument> PageItems { get; init; }
    public required int ProviderCount { get; init; }
    public required int GroupCount { get; init; }
    public required IReadOnlyList<FacetView> Facets { get; init; }
    public required IReadOnlyList<TypeGroupView> TypeGroups { get; init; }
    public required IReadOnlyList<string> AutocompleteLocalAuthorities { get; init; }
    public required IReadOnlyList<string> AutocompleteDioceses { get; init; }
    public required IReadOnlyList<QueryTiming> Timings { get; init; }

    public int TotalPages => Math.Max(1, (int)Math.Ceiling(Total / (double)SearchRequest.PageSize));
    public int Page => Math.Min(Request.Page, TotalPages);
}

/// <summary>Times each statement on a connection.</summary>
public sealed class QueryTimer
{
    private readonly List<QueryTiming> timings = [];
    public IReadOnlyList<QueryTiming> Timings => timings;

    public async Task<List<T>> ReadAsync<T>(NpgsqlConnection connection, string label, string sql,
        IEnumerable<NpgsqlParameter> parameters, Func<NpgsqlDataReader, T> map, CancellationToken ct)
    {
        var kept = parameters.Select(p => p.Clone()).ToList();
        await using var command = new NpgsqlCommand(sql, connection) { CommandTimeout = 300 };
        foreach (var parameter in kept) command.Parameters.Add(parameter.Clone());
        var watch = Stopwatch.StartNew();
        var result = new List<T>();
        await using (var reader = await command.ExecuteReaderAsync(ct))
        {
            while (await reader.ReadAsync(ct)) result.Add(map(reader));
        }
        timings.Add(new QueryTiming(label, watch.Elapsed.TotalMilliseconds, result.Count, sql, kept));
        return result;
    }

    public async Task<T> TimeAsync<T>(string label, Func<Task<T>> work, Func<T, int> rows)
    {
        var watch = Stopwatch.StartNew();
        var result = await work();
        timings.Add(new QueryTiming(label, watch.Elapsed.TotalMilliseconds, rows(result)));
        return result;
    }
}

/// <summary>
/// Search and filtering as native SQL over the normalised model, with no query
/// model in between. Each page runs: counts by record type, one page of
/// results, one count query per facet, the page's records and the code lists.
/// Every statement is timed, so we can see what the model costs before we add
/// indexes or a dedicated query model.
/// </summary>
public static partial class SqlSearch
{
    // Aliases used by the facet expressions in Facets.cs.
    public const string ProviderFrom = """
        FROM establishment e
        JOIN establishment_type t ON t.establishment_type_id = e.establishment_type_id
        JOIN establishment_type_category category ON category.establishment_type_category_id = t.establishment_type_category_id
        LEFT JOIN education_phase phase ON phase.education_phase_id = e.education_phase_id
        LEFT JOIN further_education_type fe ON fe.further_education_type_id = e.further_education_type_id
        LEFT JOIN section_41_approval_status s41 ON s41.section_41_approval_status_id = e.section_41_approval_status_id
        LEFT JOIN religious_character rc ON rc.religious_character_id = e.religious_character_id
        LEFT JOIN religious_ethos ethos ON ethos.religious_ethos_id = e.religious_ethos_id
        LEFT JOIN diocese ON diocese.diocese_id = e.diocese_id
        LEFT JOIN establishment_lifecycle lifecycle ON lifecycle.establishment_id = e.establishment_id
        LEFT JOIN establishment_status status ON status.establishment_status_id = lifecycle.establishment_status_id
        LEFT JOIN establishment_geography geo ON geo.establishment_id = e.establishment_id
        LEFT JOIN local_authority_area la ON la.local_authority_area_id = geo.local_authority_area_id
        LEFT JOIN government_office_region region ON region.government_office_region_id = geo.government_office_region_id
        LEFT JOIN local_authority_area_government_office_region la_region_link ON la_region_link.local_authority_area_id = la.local_authority_area_id
        LEFT JOIN government_office_region la_region ON la_region.government_office_region_id = la_region_link.government_office_region_id
        LEFT JOIN establishment_to_site main_site ON main_site.establishment_id = e.establishment_id AND main_site.is_main_site
        LEFT JOIN site ON site.site_id = main_site.site_id
        LEFT JOIN address ON address.address_id = site.address_id
        LEFT JOIN education_admissions_and_provision provision ON provision.establishment_id = e.establishment_id
        LEFT JOIN gender_of_entry_type gender ON gender.gender_of_entry_type_id = provision.gender_of_entry_type_id
        LEFT JOIN admissions_policy admissions ON admissions.admissions_policy_id = provision.admissions_policy_id
        LEFT JOIN boarding_provision boarding ON boarding.boarding_provision_id = provision.boarding_provision_id
        LEFT JOIN nursery_provision nursery ON nursery.nursery_provision_id = provision.nursery_provision_id
        LEFT JOIN sixth_form_provision sixth ON sixth.sixth_form_provision_id = provision.sixth_form_provision_id
        LEFT JOIN statutory_age_range age ON age.education_admissions_and_provision_id = provision.education_admissions_and_provision_id
        LEFT JOIN specialist_provision specialist ON specialist.establishment_id = e.establishment_id
        LEFT JOIN specialist_provision_type specialist_type ON specialist_type.specialist_provision_type_id = specialist.specialist_provision_type_id
        """;

    // Groups are trusts and foundation trusts (party roles held by legal
    // entities) and federations and children's centre groups (organisation
    // groups), all identified by a GIAS group UID.
    public const string GroupFrom = """
        FROM (
            SELECT uid.value AS uid, group_id.value AS group_id,
                   coalesce(entity.name, og.name) AS name,
                   coalesce(group_type.name, trust_type.name, role_type.name) AS group_type,
                   dates.open_date, dates.close_date,
                   CASE WHEN dates.close_date <= CURRENT_DATE THEN 'Closed' ELSE 'Open' END AS status,
                   identifiers.companies_house_number, identifiers.ukprn,
                   la.name AS la_name, region.name AS region,
                   address.postcode,
                   concat_ws(' ', address.address_line_1, address.address_line_2, address.address_line_3, address.town, address.county, la.name) AS place
            FROM group_identifier uid
            JOIN group_identifier_type uid_type ON uid_type.group_identifier_type_id = uid.group_identifier_type_id AND uid_type.name = 'Group UID'
            JOIN group_identifier_issuer issuer ON issuer.group_identifier_issuer_id = uid.group_identifier_issuer_id AND issuer.name = 'GIAS'
            LEFT JOIN establishment_party_role role ON role.establishment_party_role_id = uid.establishment_party_role_id
            LEFT JOIN establishment_party_role_type role_type ON role_type.establishment_party_role_type_id = role.establishment_party_role_type_id
            LEFT JOIN legal_entity entity ON entity.legal_entity_id = role.legal_entity_id
            LEFT JOIN LATERAL (
                SELECT trust.name FROM academy_trust_classification classification
                JOIN academy_trust_type trust ON trust.academy_trust_type_id = classification.academy_trust_type_id
                WHERE classification.legal_entity_id = entity.legal_entity_id AND classification.is_current
            ) trust_type ON true
            LEFT JOIN organisation_group og ON og.organisation_group_id = uid.organisation_group_id
            LEFT JOIN organisation_group_type group_type ON group_type.organisation_group_type_id = og.organisation_group_type_id
            CROSS JOIN LATERAL (
                SELECT CASE WHEN og.organisation_group_id IS NOT NULL THEN og.open_date ELSE coalesce(entity.incorporation_date, role.start_date) END AS open_date,
                       CASE WHEN og.organisation_group_id IS NOT NULL THEN og.close_date ELSE coalesce(role.end_date, entity.dissolution_date) END AS close_date
            ) dates
            LEFT JOIN LATERAL (
                SELECT candidate.value FROM group_identifier candidate
                JOIN group_identifier_type candidate_type ON candidate_type.group_identifier_type_id = candidate.group_identifier_type_id
                WHERE candidate_type.name = 'Group ID' AND candidate.is_current
                  AND ((uid.establishment_party_role_id IS NOT NULL AND candidate.establishment_party_role_id = uid.establishment_party_role_id)
                    OR (uid.organisation_group_id IS NOT NULL AND candidate.organisation_group_id = uid.organisation_group_id))
                ORDER BY candidate.value LIMIT 1
            ) group_id ON true
            LEFT JOIN LATERAL (
                SELECT max(identifier.value) FILTER (WHERE identifier_type.name = 'Companies House number') AS companies_house_number,
                       max(identifier.value) FILTER (WHERE identifier_type.name = 'UKPRN') AS ukprn
                FROM organisation_identifier identifier
                JOIN organisation_identifier_type identifier_type ON identifier_type.organisation_identifier_type_id = identifier.organisation_identifier_type_id
                WHERE identifier.legal_entity_id = entity.legal_entity_id AND identifier.is_current
            ) identifiers ON true
            LEFT JOIN LATERAL (
                SELECT a.* FROM (
                    SELECT link.address_id, CASE purpose.code WHEN 'administrative' THEN 1 WHEN 'contact' THEN 2 ELSE 3 END AS rank
                    FROM legal_entity_address link JOIN address_purpose purpose ON purpose.address_purpose_id = link.address_purpose_id
                    WHERE link.legal_entity_id = entity.legal_entity_id AND link.is_current
                    UNION ALL
                    SELECT link.address_id, CASE purpose.code WHEN 'administrative' THEN 1 ELSE 2 END
                    FROM organisation_group_address link JOIN address_purpose purpose ON purpose.address_purpose_id = link.address_purpose_id
                    WHERE link.organisation_group_id = og.organisation_group_id AND link.is_current
                ) chosen JOIN address a ON a.address_id = chosen.address_id
                ORDER BY chosen.rank LIMIT 1
            ) address ON true
            LEFT JOIN local_authority_area la ON la.local_authority_area_id = og.local_authority_area_id
            LEFT JOIN local_authority_area_government_office_region region_link ON region_link.local_authority_area_id = la.local_authority_area_id
            LEFT JOIN government_office_region region ON region.government_office_region_id = region_link.government_office_region_id
            WHERE role_type.name IN ('Academy trust', 'Foundation trust') OR og.organisation_group_id IS NOT NULL
        ) g
        """;

    private sealed class Parameters
    {
        public List<NpgsqlParameter> List { get; } = [];
        public string Add(object value)
        {
            var name = "p" + List.Count;
            List.Add(new NpgsqlParameter(name, value));
            return "@" + name;
        }
    }

    public static async Task<SearchResults> RunAsync(RegistryDatabase database, SearchRequest request, CancellationToken ct) =>
        await database.ReadAsync(async connection =>
        {
            var timer = new QueryTimer();
            var groupsAvailable = await RegistryDatabase.HasRelationsAsync(connection, ct,
                "establishment.group_identifier", "establishment.organisation_group", "establishment.establishment_party_role");
            var parameters = new Parameters();
            var providerWhere = Where(request, "provider", parameters, except: null);
            var groupWhere = groupsAvailable ? Where(request, "group", parameters, except: null) : "false";
            bool KindAllows(string kind) => request.Kind is null || request.Kind == kind;

            // 1. Counts by record type, ignoring the record-type tab.
            var counts = await timer.ReadAsync(connection, "Count by record type", $"""
                SELECT (SELECT count(*) {ProviderFrom} WHERE {providerWhere})::int,
                       {(groupsAvailable ? $"(SELECT count(*) {GroupFrom} WHERE {groupWhere})::int" : "0")}
                """, parameters.List, r => (r.GetInt32(0), r.GetInt32(1)), ct);
            var (providers, groups) = counts[0];
            var total = (KindAllows("provider") ? providers : 0) + (KindAllows("group") ? groups : 0);

            // 2. One page of results, sorted by name.
            var pages = Math.Max(1, (int)Math.Ceiling(total / (double)SearchRequest.PageSize));
            var offset = (Math.Min(request.Page, pages) - 1) * SearchRequest.PageSize;
            var parts = new List<string>();
            if (KindAllows("provider")) parts.Add($"SELECT 'P' AS kind, e.urn::text AS id, e.name {ProviderFrom} WHERE {providerWhere}");
            if (KindAllows("group") && groupsAvailable) parts.Add($"SELECT 'G' AS kind, g.uid AS id, g.name {GroupFrom} WHERE {groupWhere}");
            var direction = request.Sort == "za" ? "DESC" : "ASC";
            var page = parts.Count == 0 ? [] : await timer.ReadAsync(connection, "Page of results", $"""
                SELECT kind, id, name FROM ({string.Join(" UNION ALL ", parts)}) results
                ORDER BY lower(name) {direction}, kind {direction}, id {direction}
                LIMIT {SearchRequest.PageSize} OFFSET {offset}
                """, parameters.List, r => (Kind: r.GetString(0), Id: r.GetString(1)), ct);

            // 3. Facet counts. Each facet counts records matching every other filter.
            var facetCounts = new Dictionary<string, Dictionary<string, int>>();
            foreach (var facet in Facets.All)
            {
                var facetParameters = new Parameters();
                var statements = new List<string>();
                if (facet.ProviderSql is not null && KindAllows("provider"))
                {
                    var where = Where(request, "provider", facetParameters, except: facet.Key);
                    statements.Add(facet.MultiValued
                        ? $"""
                          SELECT {facet.ProviderSql} AS value, count(DISTINCT e.establishment_id) AS n {ProviderFrom}
                          LEFT JOIN establishment_sen sen_link ON sen_link.establishment_id = e.establishment_id
                          LEFT JOIN sen ON sen.sen_id = sen_link.sen_id
                          WHERE {where} GROUP BY 1
                          """
                        : $"SELECT {facet.ProviderSql} AS value, count(*) AS n {ProviderFrom} WHERE {where} GROUP BY 1");
                }
                if (facet.GroupSql is not null && KindAllows("group") && groupsAvailable)
                {
                    var where = Where(request, "group", facetParameters, except: facet.Key);
                    statements.Add($"SELECT {facet.GroupSql} AS value, count(*) AS n {GroupFrom} WHERE {where} GROUP BY 1");
                }
                var rows = statements.Count == 0 ? [] : await timer.ReadAsync(connection, $"Facet: {facet.Label}",
                    $"SELECT coalesce(value, '{Facet.NotRecorded}'), sum(n)::int FROM ({string.Join(" UNION ALL ", statements)}) f GROUP BY 1",
                    facetParameters.List, r => (Value: r.GetString(0), Count: r.GetInt32(1)), ct);
                facetCounts[facet.Key] = rows.ToDictionary(r => r.Value, r => r.Count);
            }

            // 4. The records on this page, read through the shared record queries.
            var urns = page.Where(p => p.Kind == "P").Select(p => int.Parse(p.Id)).ToArray();
            var uids = page.Where(p => p.Kind == "G").Select(p => p.Id).ToArray();
            var establishments = urns.Length == 0 ? [] : await timer.TimeAsync("Records on this page: providers",
                () => RecordQueries.ReadEstablishmentsAsync(connection, "e.urn = ANY(@urns)", [new NpgsqlParameter("urns", urns)], ct), r => r.Count);
            var groupRecords = uids.Length == 0 ? [] : await timer.TimeAsync("Records on this page: groups",
                () => RecordQueries.ReadGroupsAsync(connection, "uid.value = ANY(@uids)", [new NpgsqlParameter("uids", uids)], ct), r => r.Count);
            var documents = page.Select(p => p.Kind == "P"
                    ? establishments.Where(e => e.Urn.ToString() == p.Id).Select(SearchDocument.For).FirstOrDefault()
                    : groupRecords.Where(g => g.Uid == p.Id).Select(SearchDocument.For).FirstOrDefault())
                .Where(d => d is not null).Select(d => d!).ToList();

            // 5. Code lists for the filter options.
            var lookups = await ReadLookupsAsync(connection, timer, ct);

            var facetViews = Facets.All.Select(f => new FacetView(f, Options(f, lookups, facetCounts[f.Key], request))).ToList();
            var typeCounts = facetCounts["type"];
            var typeGroups = lookups.TypeGroups
                .Select(g => new TypeGroupView(g.Category, g.Types
                    .Select(t => new FacetOption(t, t, typeCounts.GetValueOrDefault(t), request.IsSelected("type", t))).ToList()))
                .ToList();

            return new SearchResults
            {
                Request = request,
                Total = total,
                PageItems = documents,
                ProviderCount = providers,
                GroupCount = groups,
                Facets = facetViews,
                TypeGroups = typeGroups,
                AutocompleteLocalAuthorities = lookups.Options("local_authority"),
                AutocompleteDioceses = lookups.Options("diocese"),
                Timings = timer.Timings,
            };
        }, ct);

    /// <summary>Every establishment URN and group UID that matches, for the CSV download.</summary>
    public static Task<(List<EstablishmentRecord> Establishments, List<GroupRecord> Groups)> AllMatchesAsync(
        RegistryDatabase database, SearchRequest request, CancellationToken ct) =>
        database.ReadAsync(async connection =>
        {
            var parameters = new Parameters();
            var establishments = new List<EstablishmentRecord>();
            var groups = new List<GroupRecord>();
            if (request.Kind is null or "provider")
            {
                var where = Where(request, "provider", parameters, except: null);
                establishments = await RecordQueries.ReadEstablishmentsAsync(connection,
                    $"e.establishment_id IN (SELECT e.establishment_id {ProviderFrom} WHERE {where})", parameters.List, ct);
            }
            if (request.Kind is null or "group"
                && await RegistryDatabase.HasRelationsAsync(connection, ct, "establishment.group_identifier", "establishment.organisation_group"))
            {
                var where = Where(request, "group", parameters, except: null);
                groups = await RecordQueries.ReadGroupsAsync(connection,
                    $"uid.value IN (SELECT g.uid {GroupFrom} WHERE {where})", parameters.List, ct);
            }
            return (establishments.OrderBy(e => e.Name, StringComparer.OrdinalIgnoreCase).ToList(),
                    groups.OrderBy(g => g.Name, StringComparer.OrdinalIgnoreCase).ToList());
        }, ct);

    private static string Where(SearchRequest request, string kind, Parameters parameters, string? except)
    {
        var provider = kind == "provider";
        var conditions = new List<string> { provider ? ProviderTerms(request, parameters) : GroupTerms(request, parameters) };

        foreach (var facet in Facets.All)
        {
            if (facet.Key == except) continue;
            var selected = request.SelectedFor(facet.Key);
            if (selected.Count == 0) continue;
            var expression = provider ? facet.ProviderSql : facet.GroupSql;
            if (expression is null)
            {
                conditions.Add("false");
                continue;
            }
            var values = selected.Where(v => v != Facet.NotRecorded).ToArray();
            var notRecorded = selected.Contains(Facet.NotRecorded);
            var options = new List<string>();
            if (facet.MultiValued)
            {
                if (values.Length > 0)
                    options.Add($"EXISTS (SELECT 1 FROM establishment_sen x JOIN sen y ON y.sen_id = x.sen_id WHERE x.establishment_id = e.establishment_id AND y.name = ANY({parameters.Add(values)}))");
                if (notRecorded)
                    options.Add("NOT EXISTS (SELECT 1 FROM establishment_sen x WHERE x.establishment_id = e.establishment_id)");
            }
            else
            {
                if (values.Length > 0) options.Add($"{expression} = ANY({parameters.Add(values)})");
                if (notRecorded) options.Add($"{expression} IS NULL");
            }
            conditions.Add("(" + string.Join(" OR ", options) + ")");
        }

        foreach (var (range, column) in new[] { (request.OpenRange, provider ? "lifecycle.open_date" : "g.open_date"), (request.CloseRange, provider ? "lifecycle.close_date" : "g.close_date") })
        {
            if (except == range.Key) continue;
            if (range.FromDate is DateOnly from) conditions.Add($"{column} >= {parameters.Add(from)}");
            if (range.ToDate is DateOnly to) conditions.Add($"{column} <= {parameters.Add(to)}");
        }
        if (request.AgeFromValue is not null || request.AgeToValue is not null)
        {
            if (!provider) conditions.Add("false");
            else
            {
                if (request.AgeFromValue is int from) conditions.Add($"age.lower_statutory_age >= {parameters.Add(from)}");
                if (request.AgeToValue is int to) conditions.Add($"age.upper_statutory_age <= {parameters.Add(to)}");
            }
        }
        return string.Join("\n  AND ", conditions);
    }

    // "What" matches a name, or an identifier: URN, UKPRN or DfE number.
    // "Where" matches a postcode, or words in the address or local authority name.
    private static string ProviderTerms(SearchRequest request, Parameters parameters)
    {
        var conditions = new List<string>();
        if (request.What is not ("" or "*"))
        {
            var options = new List<string>();
            var names = NameTokens(request.What).Select(t => $"e.name ILIKE {parameters.Add(Like(t))}").ToList();
            if (names.Count > 0) options.Add("(" + string.Join(" AND ", names) + ")");
            var digits = request.What.Replace(" ", "").Replace("/", "");
            if (digits.Length is > 0 and <= 9 && digits.All(char.IsDigit))
            {
                var number = int.Parse(digits);
                options.Add($"e.urn = {parameters.Add(number)}");
                options.Add($"e.ukprn = {parameters.Add((decimal)number)}");
                if (digits.Length == 7) options.Add($"(la.code * 10000 + e.establishment_number) = {parameters.Add(number)}");
            }
            conditions.Add(options.Count == 0 ? "false" : "(" + string.Join(" OR ", options) + ")");
        }
        if (request.Where != "")
        {
            conditions.Add(PlaceCondition(request.Where, "address.postcode",
                "concat_ws(' ', address.address_line_1, address.address_line_2, address.address_line_3, address.town, address.county, la.name)", parameters));
        }
        return conditions.Count == 0 ? "true" : string.Join(" AND ", conditions);
    }

    // "What" matches a name, group UID, group ID, UKPRN or Companies House number.
    private static string GroupTerms(SearchRequest request, Parameters parameters)
    {
        var conditions = new List<string>();
        if (request.What is not ("" or "*"))
        {
            var options = new List<string>();
            var names = NameTokens(request.What).Select(t => $"g.name ILIKE {parameters.Add(Like(t))}").ToList();
            if (names.Count > 0) options.Add("(" + string.Join(" AND ", names) + ")");
            var compact = request.What.Replace(" ", "");
            options.Add($"g.uid = {parameters.Add(compact)}");
            options.Add($"g.ukprn = {parameters.Add(compact)}");
            options.Add($"upper(g.group_id) = upper({parameters.Add(compact)})");
            options.Add($"ltrim(g.companies_house_number, '0') = ltrim({parameters.Add(compact)}, '0')");
            conditions.Add("(" + string.Join(" OR ", options) + ")");
        }
        if (request.Where != "") conditions.Add(PlaceCondition(request.Where, "g.postcode", "g.place", parameters));
        return conditions.Count == 0 ? "true" : string.Join(" AND ", conditions);
    }

    private static string PlaceCondition(string where, string postcodeColumn, string placeExpression, Parameters parameters)
    {
        var trimmed = where.Trim();
        var compact = trimmed.Replace(" ", "").ToUpperInvariant();
        if (FullPostcode().IsMatch(trimmed))
            return $"upper(replace({postcodeColumn}, ' ', '')) = {parameters.Add(compact)}";
        if (OutwardCode().IsMatch(trimmed))
            return $"upper(replace({postcodeColumn}, ' ', '')) ~ {parameters.Add("^" + compact + "[0-9][A-Z]{2}$")}";
        var tokens = NameTokens(trimmed).Select(t => $"{placeExpression} ILIKE {parameters.Add(Like(t))}").ToList();
        return tokens.Count == 0 ? "true" : "(" + string.Join(" AND ", tokens) + ")";
    }

    private static IEnumerable<string> NameTokens(string value) =>
        value.Split([' ', ',', '-'], StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries).Where(t => t != "*");

    private static string Like(string token) =>
        "%" + token.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_") + "%";

    [GeneratedRegex(@"^[A-Za-z]{1,2}\d[A-Za-z\d]?\s*\d[A-Za-z]{2}$")]
    private static partial Regex FullPostcode();

    [GeneratedRegex(@"^[A-Za-z]{1,2}\d[A-Za-z\d]?$")]
    private static partial Regex OutwardCode();

    private static IReadOnlyList<FacetOption> Options(Facet facet, Lookups lookups, Dictionary<string, int> counts, SearchRequest request)
    {
        var values = (facet.LookupKey is null ? [] : lookups.Options(facet.LookupKey)).ToList();
        foreach (var value in counts.Keys.Where(v => v != Facet.NotRecorded).OrderBy(v => v, StringComparer.OrdinalIgnoreCase))
            if (!values.Contains(value)) values.Add(value);
        foreach (var value in request.SelectedFor(facet.Key))
            if (!values.Contains(value) && value != Facet.NotRecorded) values.Add(value);
        if (facet.NotRecordedLabel is not null) values.Add(Facet.NotRecorded);
        return values.Select(v => new FacetOption(v, facet.LabelFor(v), counts.GetValueOrDefault(v), request.IsSelected(facet.Key, v))).ToList();
    }

    public sealed record TypeGroup(string Category, IReadOnlyList<string> Types);

    public sealed class Lookups(Dictionary<string, List<string>> options, List<TypeGroup> typeGroups)
    {
        public IReadOnlyList<TypeGroup> TypeGroups { get; } = typeGroups;
        public IReadOnlyList<string> Options(string key) => options.TryGetValue(key, out var list) ? list : [];
    }

    // The filter options are the model's code lists, read in one round trip.
    private static async Task<Lookups> ReadLookupsAsync(NpgsqlConnection connection, QueryTimer timer, CancellationToken ct)
    {
        const string sql = """
            SELECT 'status', name, code::text FROM establishment_status
            UNION ALL SELECT 'region', name, code FROM government_office_region
            UNION ALL SELECT DISTINCT 'local_authority', name, name FROM local_authority_area
            UNION ALL SELECT 'phase', name, lpad(code::text, 4, '0') FROM education_phase
            UNION ALL SELECT 'fe_type', name, name FROM further_education_type
            UNION ALL SELECT 'section_41', name, code FROM section_41_approval_status
            UNION ALL SELECT 'sen_type', name, name FROM sen
            UNION ALL SELECT 'resourced_provision', name, lpad(code::text, 4, '0') FROM specialist_provision_type
            UNION ALL SELECT 'gender', name, lpad(code::text, 4, '0') FROM gender_of_entry_type
            UNION ALL SELECT 'admissions_policy', name, lpad(code::text, 4, '0') FROM admissions_policy
            UNION ALL SELECT 'boarding', name, lpad(code::text, 4, '0') FROM boarding_provision
            UNION ALL SELECT 'nursery_provision', name, lpad(code::text, 4, '0') FROM nursery_provision
            UNION ALL SELECT 'sixth_form', name, lpad(code::text, 4, '0') FROM sixth_form_provision
            UNION ALL SELECT 'religious_character', name, name FROM religious_character
            UNION ALL SELECT 'religious_ethos', name, name FROM religious_ethos
            UNION ALL SELECT 'diocese', name, name FROM diocese
            UNION ALL SELECT 'group_type', name, '1' || name FROM academy_trust_type
            UNION ALL SELECT 'group_type', 'Foundation trust', '2'
            UNION ALL SELECT 'group_type', name, '3' || name FROM organisation_group_type
            UNION ALL SELECT 'type:' || category.name, t.name, t.name
                FROM establishment_type t JOIN establishment_type_category category
                  ON category.establishment_type_category_id = t.establishment_type_category_id
            ORDER BY 1, 3
            """;
        var rows = await timer.ReadAsync(connection, "Filter code lists", sql, [], r => (Key: r.GetString(0), Name: r.GetString(1)), ct);
        var options = rows.Where(r => !r.Key.StartsWith("type:")).GroupBy(r => r.Key)
            .ToDictionary(g => g.Key, g => g.Select(r => r.Name).Distinct().ToList());
        options["special_classes"] = ["Has special classes", "No special classes"];
        var typeGroups = rows.Where(r => r.Key.StartsWith("type:")).GroupBy(r => r.Key[5..])
            .OrderBy(g => Facets.CategoryOrder.ToList().IndexOf(g.Key) is var i && i < 0 ? int.MaxValue : i).ThenBy(g => g.Key)
            .Select(g => new TypeGroup(g.Key, g.Select(r => r.Name).ToList()))
            .ToList();
        return new Lookups(options, typeGroups);
    }
}
