using EprModelValidation.Data;
using Npgsql;

namespace EprModelValidation.Records;

public sealed record GroupMember(int Urn, string Name, string? Phase, string TypeName, string? Status, string? LocalAuthority, DateOnly? JoinedDate);

/// <summary>
/// One governance appointment. The first governance slice holds roles, office
/// holders and terms. It doesn't yet hold the people appointed.
/// </summary>
public sealed record GovernanceAppointment(string Role, string? Offices, DateOnly? StartDate, DateOnly? EndDate)
{
    public bool IsCurrent => EndDate is null || EndDate >= DateOnly.FromDateTime(DateTime.Today);
}

public sealed record Governance(bool Available, IReadOnlyList<GovernanceAppointment> Appointments)
{
    public static readonly Governance Unavailable = new(false, []);
}

public sealed record CouncilLink(string Relationship, string Name, DateOnly? StartDate);

public sealed record EstablishmentPage(EstablishmentRecord Record, IReadOnlyList<CouncilLink> Responsibilities,
    Governance Governance, EstablishmentLinks Links);

public sealed record GroupPage(GroupRecord Group, IReadOnlyList<GroupMember> Members);

/// <summary>Reads everything a record page shows, in one read-only transaction.</summary>
public sealed class RecordService(RegistryDatabase database)
{
    public Task<EstablishmentPage?> LoadEstablishmentAsync(int urn, bool connected, CancellationToken ct) =>
        database.ReadAsync(async connection =>
        {
            var record = (await RecordQueries.ReadEstablishmentsAsync(connection, urn, ct)).SingleOrDefault();
            if (record is null) return null;
            var responsibilities = await ReadResponsibilitiesAsync(connection, record.EstablishmentId, ct);
            var governance = await ReadGovernanceAsync(connection, urn, ct);
            var links = await LinksStore.LoadAsync(connection, record.EstablishmentId, urn, connected, ct);
            return new EstablishmentPage(record, responsibilities, governance, links);
        }, ct);

    public Task<GroupPage?> LoadGroupAsync(string uid, CancellationToken ct) =>
        database.ReadAsync(async connection =>
        {
            if (!await RegistryDatabase.HasRelationsAsync(connection, ct, "establishment.group_identifier", "establishment.organisation_group"))
                return null;
            var group = (await RecordQueries.ReadGroupsAsync(connection, uid, ct)).FirstOrDefault();
            if (group is null) return null;
            return new GroupPage(group, await ReadMembersAsync(connection, group, ct));
        }, ct);

    public Task<bool> IsGroupUidAsync(string uid, CancellationToken ct) =>
        database.ReadAsync(async connection =>
        {
            if (!await RegistryDatabase.HasRelationsAsync(connection, ct, "establishment.group_identifier")) return false;
            await using var command = new NpgsqlCommand("""
                SELECT EXISTS (SELECT 1 FROM group_identifier i
                    JOIN group_identifier_type t ON t.group_identifier_type_id = i.group_identifier_type_id
                    WHERE t.name = 'Group UID' AND i.value = @uid)
                """, connection);
            command.Parameters.AddWithValue("uid", uid);
            return await command.ExecuteScalarAsync(ct) is true;
        }, ct);

    // Maintenance by a council and proprietorship are dated responsibilities in
    // the new model. Trusts and sponsors are shown as groups instead.
    private static async Task<List<CouncilLink>> ReadResponsibilitiesAsync(NpgsqlConnection connection, Guid establishmentId, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand("""
            SELECT CASE r.responsibility_type_id WHEN 5 THEN 'Maintained by' ELSE 'Proprietor' END,
                   coalesce(entity.name, 'An individual'), r.start_date
            FROM establishment_responsibility r
            LEFT JOIN legal_entity entity ON entity.legal_entity_id = r.legal_entity_id
            WHERE r.establishment_id = @id AND r.is_current AND r.responsibility_type_id IN (4, 5)
            ORDER BY r.responsibility_type_id DESC, entity.name
            """, connection);
        command.Parameters.AddWithValue("id", establishmentId);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<CouncilLink>();
        while (await reader.ReadAsync(ct)) result.Add(new CouncilLink(reader.GetString(0), reader.GetString(1), reader.Date(2)));
        return result;
    }

    private static async Task<Governance> ReadGovernanceAsync(NpgsqlConnection connection, int urn, CancellationToken ct)
    {
        if (!await RegistryDatabase.HasRelationsAsync(connection, ct,
                "governance.governance_appointment", "governance.governance_role_type",
                "governance.term_of_office", "governance.office_holder_assignment"))
        {
            return Governance.Unavailable;
        }
        await using var command = new NpgsqlCommand("""
            SELECT role.name, offices.names, term.start_date, term.end_date
            FROM governance.governance_appointment appointment
            JOIN governance.governance_role_type role ON role.governance_role_type_id = appointment.governance_role_type_id
            LEFT JOIN governance.term_of_office term ON term.governance_appointment_id = appointment.governance_appointment_id
            LEFT JOIN LATERAL (
                SELECT string_agg(office.name, ', ' ORDER BY office.name) AS names
                FROM governance.office_holder_assignment holder
                JOIN governance.governance_role_type office ON office.governance_role_type_id = holder.governance_role_type_id
                WHERE holder.governance_appointment_id = appointment.governance_appointment_id
                  AND (holder.end_date IS NULL OR holder.end_date >= CURRENT_DATE)
            ) offices ON true
            WHERE appointment.establishment_urn = @urn
            ORDER BY offices.names IS NULL, role.name, term.start_date NULLS LAST
            """, connection);
        command.Parameters.AddWithValue("urn", urn);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var result = new List<GovernanceAppointment>();
        while (await reader.ReadAsync(ct))
            result.Add(new GovernanceAppointment(reader.GetString(0), reader.Text(1), reader.Date(2), reader.Date(3)));
        return new Governance(true, result);
    }

    private static async Task<List<GroupMember>> ReadMembersAsync(NpgsqlConnection connection, GroupRecord group, CancellationToken ct)
    {
        const string columns = """
            SELECT DISTINCT e.urn, e.name, phase.name AS phase, t.name AS type_name, status.name AS status, la.name AS la_name, {0} AS joined
            FROM {1}
            JOIN establishment e ON e.establishment_id = link.establishment_id
            JOIN establishment_type t ON t.establishment_type_id = e.establishment_type_id
            LEFT JOIN education_phase phase ON phase.education_phase_id = e.education_phase_id
            LEFT JOIN establishment_lifecycle lifecycle ON lifecycle.establishment_id = e.establishment_id
            LEFT JOIN establishment_status status ON status.establishment_status_id = lifecycle.establishment_status_id
            LEFT JOIN establishment_geography geo ON geo.establishment_id = e.establishment_id
            LEFT JOIN local_authority_area la ON la.local_authority_area_id = geo.local_authority_area_id
            WHERE {2}
            ORDER BY e.name, e.urn
            """;
        string sql;
        NpgsqlCommand command;
        if (group.OrganisationGroupId is Guid organisationGroupId)
        {
            sql = string.Format(columns, "link.joined_date", "organisation_group_member link",
                "link.organisation_group_id = @owner AND (link.joined_date IS NULL OR link.joined_date <= CURRENT_DATE) AND (link.left_date IS NULL OR link.left_date > CURRENT_DATE)");
            command = new NpgsqlCommand(sql, connection);
            command.Parameters.AddWithValue("owner", organisationGroupId);
        }
        else if (group.LegalEntityId is Guid legalEntityId && group.RoleTypeId is 1 or 2)
        {
            sql = string.Format(columns, "link.start_date", "establishment_responsibility link",
                "link.legal_entity_id = @owner AND link.responsibility_type_id = @type AND link.is_current");
            command = new NpgsqlCommand(sql, connection);
            command.Parameters.AddWithValue("owner", legalEntityId);
            command.Parameters.AddWithValue("type", group.RoleTypeId!.Value);
        }
        else
        {
            return [];
        }

        await using (command)
        {
            await using var reader = await command.ExecuteReaderAsync(ct);
            var result = new List<GroupMember>();
            while (await reader.ReadAsync(ct))
            {
                result.Add(new GroupMember(reader.GetInt32(0), reader.GetString(1), reader.Text(2), reader.GetString(3),
                    reader.Text(4), reader.Text(5), reader.Date(6)));
            }
            return result;
        }
    }
}
