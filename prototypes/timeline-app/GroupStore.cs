using System.Data;
using Npgsql;

namespace ReorganisationTimeline;

public sealed record GroupProfile(
    string Uid,
    string Name,
    string? GroupId,
    string GroupType,
    string? Address,
    string? CompaniesHouseNumber,
    string? Ukprn,
    DateOnly? OpenDate);

public sealed record GroupEstablishment(
    int Urn,
    string Name,
    string? Address,
    string? PhaseAndType,
    string? Ukprn,
    string? Laestab,
    string? Status,
    string? LocalAuthority,
    DateOnly? JoinedDate);

public sealed record GroupLookupResponse(
    bool Found,
    GroupProfile? Group,
    IReadOnlyList<GroupEstablishment> Establishments);

public sealed class GroupStore(NpgsqlDataSource dataSource)
{
    private sealed record GroupOwner(
        GroupProfile Profile,
        Guid? LegalEntityId,
        string? RoleType,
        Guid? OrganisationGroupId);

    public static bool IsValidUid(string? uid) =>
        !string.IsNullOrEmpty(uid) && uid.Length <= 20 && uid.All(c => c is >= '0' and <= '9');

    public async Task<GroupLookupResponse> LoadAsync(string uid, CancellationToken ct)
    {
        await using var connection = await dataSource.OpenConnectionAsync(ct);
        await using var transaction = await connection.BeginTransactionAsync(IsolationLevel.RepeatableRead, ct);
        await ExecuteAsync(connection, "SET TRANSACTION READ ONLY; SET LOCAL search_path = establishment;", ct);

        await using (var check = new NpgsqlCommand("""
            SELECT to_regclass('establishment.group_identifier') IS NOT NULL
               AND to_regclass('establishment.organisation_group') IS NOT NULL
               AND to_regclass('establishment.organisation_group_member') IS NOT NULL
               AND to_regclass('establishment.establishment_responsibility') IS NOT NULL
               AND to_regclass('establishment.legal_entity_address') IS NOT NULL
               AND to_regclass('establishment.organisation_group_address') IS NOT NULL
            """, connection))
        {
            if (!(bool)(await check.ExecuteScalarAsync(ct))!)
            {
                throw new MissingSchemaException(
                    "The configured database needs the group, membership and address tables replicated to read_projection.");
            }
        }

        var owner = await ReadGroupAsync(connection, uid, ct);
        if (owner is null)
        {
            await transaction.CommitAsync(ct);
            return new GroupLookupResponse(false, null, []);
        }

        IReadOnlyList<GroupEstablishment> establishments = [];
        if (owner.LegalEntityId is Guid legalEntityId
            && ResponsibilityTypeId(owner.RoleType) is int responsibilityTypeId)
        {
            establishments = await ReadRoleEstablishmentsAsync(connection, legalEntityId, responsibilityTypeId, ct);
        }
        else if (owner.OrganisationGroupId is Guid organisationGroupId)
        {
            establishments = await ReadOrganisationGroupEstablishmentsAsync(connection, organisationGroupId, ct);
        }

        await transaction.CommitAsync(ct);
        return new GroupLookupResponse(true, owner.Profile, establishments);
    }

    private static async Task<GroupOwner?> ReadGroupAsync(NpgsqlConnection connection, string uid, CancellationToken ct)
    {
        const string sql = """
            SELECT group_uid.value,
                   coalesce(entity.name, organisation_group.name, role_type.name, organisation_group_type.name, 'Group'),
                   group_id.value,
                   coalesce(trust_type.name, role_type.name, organisation_group_type.name, 'Group'),
                   CASE WHEN group_uid.organisation_group_id IS NOT NULL
                        THEN organisation_group.open_date ELSE entity.incorporation_date END,
                   identifiers.companies_house_number,
                   identifiers.ukprn,
                   CASE WHEN group_uid.organisation_group_id IS NOT NULL
                        THEN organisation_address.address ELSE entity_address.address END,
                   role.legal_entity_id,
                   role_type.name,
                   group_uid.organisation_group_id
            FROM group_identifier group_uid
            JOIN group_identifier_type uid_type
              ON uid_type.group_identifier_type_id = group_uid.group_identifier_type_id
             AND uid_type.name = 'Group UID'
            JOIN group_identifier_issuer issuer
              ON issuer.group_identifier_issuer_id = group_uid.group_identifier_issuer_id
             AND issuer.name = 'GIAS'
            LEFT JOIN establishment_party_role role
              ON role.establishment_party_role_id = group_uid.establishment_party_role_id
            LEFT JOIN establishment_party_role_type role_type
              ON role_type.establishment_party_role_type_id = role.establishment_party_role_type_id
            LEFT JOIN legal_entity entity ON entity.legal_entity_id = role.legal_entity_id
            LEFT JOIN LATERAL (
                SELECT trust.name
                FROM academy_trust_classification classification
                JOIN academy_trust_type trust USING (academy_trust_type_id)
                WHERE classification.legal_entity_id = entity.legal_entity_id
                  AND classification.is_current
            ) trust_type ON true
            LEFT JOIN organisation_group
              ON organisation_group.organisation_group_id = group_uid.organisation_group_id
            LEFT JOIN organisation_group_type
              ON organisation_group_type.organisation_group_type_id = organisation_group.organisation_group_type_id
            LEFT JOIN LATERAL (
                SELECT candidate.value
                FROM group_identifier candidate
                JOIN group_identifier_type candidate_type USING (group_identifier_type_id)
                JOIN group_identifier_issuer candidate_issuer USING (group_identifier_issuer_id)
                WHERE candidate_type.name = 'Group ID'
                  AND candidate_issuer.name = 'GIAS'
                  AND candidate.is_current
                  AND ((group_uid.establishment_party_role_id IS NOT NULL
                        AND candidate.establishment_party_role_id = group_uid.establishment_party_role_id)
                    OR (group_uid.organisation_group_id IS NOT NULL
                        AND candidate.organisation_group_id = group_uid.organisation_group_id))
                ORDER BY candidate.value
                LIMIT 1
            ) group_id ON true
            LEFT JOIN LATERAL (
                SELECT max(identifier.value) FILTER (WHERE identifier_type.name = 'Companies House number') AS companies_house_number,
                       max(identifier.value) FILTER (WHERE identifier_type.name = 'UKPRN') AS ukprn
                FROM organisation_identifier identifier
                JOIN organisation_identifier_type identifier_type USING (organisation_identifier_type_id)
                WHERE identifier.legal_entity_id = entity.legal_entity_id
                  AND identifier.is_current
            ) identifiers ON true
            LEFT JOIN LATERAL (
                SELECT nullif(concat_ws(', ',
                    nullif(btrim(address.address_line_1), ''),
                    nullif(btrim(address.address_line_2), ''),
                    nullif(btrim(address.address_line_3), ''),
                    nullif(btrim(address.town), ''),
                    nullif(btrim(address.county), ''),
                    nullif(btrim(address.postcode), '')), '') AS address
                FROM legal_entity_address link
                JOIN address USING (address_id)
                JOIN address_purpose purpose USING (address_purpose_id)
                WHERE link.legal_entity_id = entity.legal_entity_id
                  AND link.is_current
                ORDER BY CASE purpose.code WHEN 'administrative' THEN 1 WHEN 'contact' THEN 2 ELSE 3 END
                LIMIT 1
            ) entity_address ON true
            LEFT JOIN LATERAL (
                SELECT nullif(concat_ws(', ',
                    nullif(btrim(address.address_line_1), ''),
                    nullif(btrim(address.address_line_2), ''),
                    nullif(btrim(address.address_line_3), ''),
                    nullif(btrim(address.town), ''),
                    nullif(btrim(address.county), ''),
                    nullif(btrim(address.postcode), '')), '') AS address
                FROM organisation_group_address link
                JOIN address USING (address_id)
                JOIN address_purpose purpose USING (address_purpose_id)
                WHERE link.organisation_group_id = organisation_group.organisation_group_id
                  AND link.is_current
                ORDER BY CASE purpose.code WHEN 'administrative' THEN 1 ELSE 2 END
                LIMIT 1
            ) organisation_address ON true
            WHERE group_uid.value = @uid
            """;

        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("uid", uid);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) return null;

        var profile = new GroupProfile(
            reader.GetString(0),
            reader.GetString(1),
            StringOrNull(reader, 2),
            reader.GetString(3),
            StringOrNull(reader, 7),
            StringOrNull(reader, 5),
            StringOrNull(reader, 6),
            DateOrNull(reader, 4));
        return new GroupOwner(profile,
            reader.IsDBNull(8) ? null : reader.GetGuid(8),
            StringOrNull(reader, 9),
            reader.IsDBNull(10) ? null : reader.GetGuid(10));
    }

    private static int? ResponsibilityTypeId(string? roleType) => roleType switch
    {
        "Academy trust" => 1,
        "Foundation trust" => 2,
        "School sponsor" => 3,
        _ => null,
    };

    private static Task<List<GroupEstablishment>> ReadRoleEstablishmentsAsync(
        NpgsqlConnection connection, Guid legalEntityId, int responsibilityTypeId, CancellationToken ct) =>
        ReadEstablishmentsAsync(connection, """
            SELECT DISTINCT e.urn, e.name,
                   nullif(concat_ws(', ',
                       nullif(btrim(address.address_line_1), ''),
                       nullif(btrim(address.address_line_2), ''),
                       nullif(btrim(address.address_line_3), ''),
                       nullif(btrim(address.town), ''),
                       nullif(btrim(address.county), ''),
                       nullif(btrim(address.postcode), '')), ''),
                   concat_ws(', ', phase.name,
                       CASE WHEN route.name IS NULL THEN establishment_type.name
                            ELSE category.name || ' ' || route.name END),
                   e.ukprn::text,
                   CASE WHEN local_authority.code IS NOT NULL AND e.establishment_number IS NOT NULL
                        THEN local_authority.code::text || '/' || lpad(e.establishment_number::text, 4, '0') END,
                   status.name,
                   local_authority.name,
                   responsibility.start_date
            FROM establishment_responsibility responsibility
            JOIN establishment e USING (establishment_id)
            JOIN establishment_type ON establishment_type.establishment_type_id = e.establishment_type_id
            JOIN establishment_type_category category USING (establishment_type_category_id)
            LEFT JOIN academy_route route USING (academy_route_id)
            LEFT JOIN education_phase phase USING (education_phase_id)
            LEFT JOIN establishment_lifecycle lifecycle USING (establishment_id)
            LEFT JOIN establishment_status status USING (establishment_status_id)
            LEFT JOIN establishment_geography geography USING (establishment_id)
            LEFT JOIN local_authority_area local_authority USING (local_authority_area_id)
            LEFT JOIN establishment_to_site main_site
              ON main_site.establishment_id = e.establishment_id AND main_site.is_main_site
            LEFT JOIN site ON site.site_id = main_site.site_id
            LEFT JOIN address ON address.address_id = site.address_id
            WHERE responsibility.legal_entity_id = @owner_id
              AND responsibility.responsibility_type_id = @responsibility_type_id
              AND responsibility.is_current
            ORDER BY e.name, e.urn
            """, legalEntityId, responsibilityTypeId, ct);

    private static Task<List<GroupEstablishment>> ReadOrganisationGroupEstablishmentsAsync(
        NpgsqlConnection connection, Guid organisationGroupId, CancellationToken ct) =>
        ReadEstablishmentsAsync(connection, """
            SELECT e.urn, e.name,
                   nullif(concat_ws(', ',
                       nullif(btrim(address.address_line_1), ''),
                       nullif(btrim(address.address_line_2), ''),
                       nullif(btrim(address.address_line_3), ''),
                       nullif(btrim(address.town), ''),
                       nullif(btrim(address.county), ''),
                       nullif(btrim(address.postcode), '')), ''),
                   concat_ws(', ', phase.name,
                       CASE WHEN route.name IS NULL THEN establishment_type.name
                            ELSE category.name || ' ' || route.name END),
                   e.ukprn::text,
                   CASE WHEN local_authority.code IS NOT NULL AND e.establishment_number IS NOT NULL
                        THEN local_authority.code::text || '/' || lpad(e.establishment_number::text, 4, '0') END,
                   status.name,
                   local_authority.name,
                   membership.joined_date
            FROM organisation_group_member membership
            JOIN establishment e USING (establishment_id)
            JOIN establishment_type ON establishment_type.establishment_type_id = e.establishment_type_id
            JOIN establishment_type_category category USING (establishment_type_category_id)
            LEFT JOIN academy_route route USING (academy_route_id)
            LEFT JOIN education_phase phase USING (education_phase_id)
            LEFT JOIN establishment_lifecycle lifecycle USING (establishment_id)
            LEFT JOIN establishment_status status USING (establishment_status_id)
            LEFT JOIN establishment_geography geography USING (establishment_id)
            LEFT JOIN local_authority_area local_authority USING (local_authority_area_id)
            LEFT JOIN establishment_to_site main_site
              ON main_site.establishment_id = e.establishment_id AND main_site.is_main_site
            LEFT JOIN site ON site.site_id = main_site.site_id
            LEFT JOIN address ON address.address_id = site.address_id
            WHERE membership.organisation_group_id = @owner_id
              AND (membership.joined_date IS NULL OR membership.joined_date <= CURRENT_DATE)
              AND (membership.left_date IS NULL OR membership.left_date > CURRENT_DATE)
            ORDER BY e.name, e.urn
            """, organisationGroupId, null, ct);

    private static async Task<List<GroupEstablishment>> ReadEstablishmentsAsync(
        NpgsqlConnection connection, string sql, Guid ownerId, int? responsibilityTypeId, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand(sql, connection);
        command.Parameters.AddWithValue("owner_id", ownerId);
        if (responsibilityTypeId is int typeId)
        {
            command.Parameters.AddWithValue("responsibility_type_id", typeId);
        }
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<GroupEstablishment>();
        while (await reader.ReadAsync(ct))
        {
            result.Add(new GroupEstablishment(
                reader.GetInt32(0),
                reader.GetString(1),
                StringOrNull(reader, 2),
                StringOrNull(reader, 3),
                StringOrNull(reader, 4),
                StringOrNull(reader, 5),
                StringOrNull(reader, 6),
                StringOrNull(reader, 7),
                DateOrNull(reader, 8)));
        }
        return result;
    }

    private static async Task ExecuteAsync(NpgsqlConnection connection, string sql, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand(sql, connection);
        await command.ExecuteNonQueryAsync(ct);
    }

    private static DateOnly? DateOrNull(NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : reader.GetFieldValue<DateOnly>(ordinal);

    private static string? StringOrNull(NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : reader.GetString(ordinal);
}
