using EprModelValidation.Data;
using Npgsql;

namespace EprModelValidation.Records;

/// <summary>
/// The SQL that reads education providers and groups from the new model. The search
/// index and the record pages share these queries, so a field means the same
/// thing everywhere.
/// </summary>
public static class RecordQueries
{
    private const string ProviderSql = """
        SELECT e.provider_id, e.urn, e.name, e.ukprn::text AS ukprn, e.provider_number,
               t.code AS type_code, t.name AS type_name, category.name AS type_category, route.name AS academy_route,
               phase.name AS phase, fe.name AS fe_type, s41.name AS section_41,
               rc.name AS religious_character, ethos.name AS religious_ethos, diocese.name AS diocese, e.ofsted_link,
               inspectorate.name AS inspectorate, inspectorate_category.name AS inspectorate_category,
               inspection.report_url AS inspection_report_url,
               inspection.last_inspection_visit_date, inspection.next_inspection_visit_date,
               status.name AS status, lifecycle.open_date, lifecycle.close_date,
               opened.name AS reason_opened, closed.name AS reason_closed, lifecycle.last_changed_date,
               la.code AS la_code, la.name AS la_name, coalesce(region.name, la_region.name) AS region,
               district.name AS district, ward.name AS ward, constituency.name AS constituency,
               region.name AS government_office_region, urban_rural.name AS urban_rural,
               gss_la.code AS gss_local_authority_code, site.uprn::text AS uprn,
               msoa.name AS msoa, lsoa.name AS lsoa,
               site.easting::text AS easting, site.northing::text AS northing,
               address.address_line_1, address.address_line_2, address.address_line_3, address.town, address.county, address.postcode,
               contact.website, contact.telephone_number,
               gender.name AS gender, admissions.name AS admissions_policy, boarding.name AS boarding,
               nursery.name AS nursery, sixth.name AS sixth_form, provision.has_special_classes,
               age.lower_statutory_age AS age_low, age.upper_statutory_age AS age_high,
               measures.school_capacity, measures.pupil_count, measures.free_school_meal_measure, measures.census_date,
               measures.special_pupils_with_statement_or_ehc_plan, measures.special_pupils_without_statement_or_ehc_plan,
               measures.special_pupil_census_date,
               specialist_type.name AS specialist_provision,
               resourced.capacity AS resourced_capacity, resourced.pupil_count AS resourced_pupils,
               unit.capacity AS sen_unit_capacity, unit.pupil_count AS sen_unit_pupils,
               (SELECT array_agg(sen.name ORDER BY sen.code)
                  FROM provider_sen link JOIN sen ON sen.sen_id = link.sen_id
                 WHERE link.provider_id = e.provider_id) AS sen_types
        FROM provider e
        JOIN provider_type t ON t.provider_type_id = e.provider_type_id
        JOIN provider_type_category category ON category.provider_type_category_id = t.provider_type_category_id
        LEFT JOIN academy_route route ON route.academy_route_id = t.academy_route_id
        LEFT JOIN education_phase phase ON phase.education_phase_id = e.education_phase_id
        LEFT JOIN further_education_type fe ON fe.further_education_type_id = e.further_education_type_id
        LEFT JOIN section_41_approval_status s41 ON s41.section_41_approval_status_id = e.section_41_approval_status_id
        LEFT JOIN religious_character rc ON rc.religious_character_id = e.religious_character_id
        LEFT JOIN religious_ethos ethos ON ethos.religious_ethos_id = e.religious_ethos_id
        LEFT JOIN diocese ON diocese.diocese_id = e.diocese_id
        LEFT JOIN provider_inspection inspection ON inspection.provider_id = e.provider_id
        LEFT JOIN inspectorate ON inspectorate.inspectorate_id = inspection.inspectorate_id
        LEFT JOIN inspectorate_category ON inspectorate_category.inspectorate_category_id = inspectorate.inspectorate_category_id
        LEFT JOIN provider_lifecycle lifecycle ON lifecycle.provider_id = e.provider_id
        LEFT JOIN provider_status status ON status.provider_status_id = lifecycle.provider_status_id
        LEFT JOIN reason_provider_opened opened ON opened.reason_provider_opened_id = lifecycle.reason_provider_opened_id
        LEFT JOIN reason_provider_closed closed ON closed.reason_provider_closed_id = lifecycle.reason_provider_closed_id
        LEFT JOIN provider_geography geo ON geo.provider_id = e.provider_id
        LEFT JOIN local_authority_area la ON la.local_authority_area_id = geo.local_authority_area_id
        LEFT JOIN government_office_region region ON region.government_office_region_id = geo.government_office_region_id
        LEFT JOIN local_authority_area_government_office_region la_region_link ON la_region_link.local_authority_area_id = la.local_authority_area_id
        LEFT JOIN government_office_region la_region ON la_region.government_office_region_id = la_region_link.government_office_region_id
        LEFT JOIN district_administrative district ON district.id = geo.district_administrative_id
        LEFT JOIN administrative_ward ward ON ward.id = geo.administrative_ward_id
        LEFT JOIN parliamentary_constituency constituency ON constituency.id = geo.parliamentary_constituency_id
        LEFT JOIN urban_rural ON urban_rural.id = geo.urban_rural_id
        LEFT JOIN gss_local_authority_code gss_la ON gss_la.id = la.gss_local_authority_code_id
        LEFT JOIN msoa ON msoa.id = geo.msoa_id
        LEFT JOIN lsoa ON lsoa.id = geo.lsoa_id
        LEFT JOIN provider_to_site main_site ON main_site.provider_id = e.provider_id AND main_site.is_main_site
        LEFT JOIN site ON site.site_id = main_site.site_id
        LEFT JOIN address ON address.address_id = site.address_id
        LEFT JOIN provider_contact contact ON contact.provider_id = e.provider_id
        LEFT JOIN education_admissions_and_provision provision ON provision.provider_id = e.provider_id
        LEFT JOIN gender_of_entry_type gender ON gender.gender_of_entry_type_id = provision.gender_of_entry_type_id
        LEFT JOIN admissions_policy admissions ON admissions.admissions_policy_id = provision.admissions_policy_id
        LEFT JOIN boarding_provision boarding ON boarding.boarding_provision_id = provision.boarding_provision_id
        LEFT JOIN nursery_provision nursery ON nursery.nursery_provision_id = provision.nursery_provision_id
        LEFT JOIN sixth_form_provision sixth ON sixth.sixth_form_provision_id = provision.sixth_form_provision_id
        LEFT JOIN statutory_age_range age ON age.education_admissions_and_provision_id = provision.education_admissions_and_provision_id
        LEFT JOIN capacity_and_pupil_measures measures ON measures.provider_id = e.provider_id
        LEFT JOIN specialist_provision specialist ON specialist.provider_id = e.provider_id
        LEFT JOIN specialist_provision_type specialist_type ON specialist_type.specialist_provision_type_id = specialist.specialist_provision_type_id
        LEFT JOIN resourced_provision resourced ON resourced.specialist_provision_id = specialist.specialist_provision_id
        LEFT JOIN sen_unit_provision unit ON unit.specialist_provision_id = specialist.specialist_provision_id
        """;

    // Current trust, foundation trust and sponsor links go through the dated
    // responsibility; federations and children's centre groups through
    // membership. Each link resolves to the group's GIAS UID where one exists.
    private const string GroupLinkSql = """
        WITH links AS (
            SELECT r.provider_id, r.legal_entity_id, NULL::uuid AS organisation_group_id,
                   r.responsibility_type_id,
                   CASE r.responsibility_type_id WHEN 1 THEN 1 WHEN 2 THEN 2 WHEN 3 THEN 4 END AS role_type_id
            FROM provider_responsibility r
            WHERE r.is_current AND r.responsibility_type_id IN (1, 2, 3) AND r.legal_entity_id IS NOT NULL
            UNION ALL
            SELECT m.provider_id, NULL, m.organisation_group_id, NULL, NULL
            FROM organisation_group_member m
            WHERE (m.joined_date IS NULL OR m.joined_date <= CURRENT_DATE)
              AND (m.left_date IS NULL OR m.left_date > CURRENT_DATE)
        )
        SELECT DISTINCT ON (e.urn, coalesce(links.legal_entity_id, links.organisation_group_id), links.responsibility_type_id)
               e.urn,
               uid.value AS uid,
               coalesce(entity.name, organisation_group.name) AS name,
               CASE links.responsibility_type_id WHEN 1 THEN 'Academy trust' WHEN 2 THEN 'Foundation trust'
                    WHEN 3 THEN 'Sponsor' ELSE 'Member of group' END AS relationship,
               coalesce(trust_type.name, group_type.name, role_type.name) AS group_type
        FROM links
        JOIN provider e ON e.provider_id = links.provider_id
        LEFT JOIN legal_entity entity ON entity.legal_entity_id = links.legal_entity_id
        LEFT JOIN provider_party_role role
          ON role.legal_entity_id = links.legal_entity_id AND role.provider_party_role_type_id = links.role_type_id
        LEFT JOIN provider_party_role_type role_type ON role_type.provider_party_role_type_id = role.provider_party_role_type_id
        LEFT JOIN organisation_group ON organisation_group.organisation_group_id = links.organisation_group_id
        LEFT JOIN organisation_group_type group_type ON group_type.organisation_group_type_id = organisation_group.organisation_group_type_id
        LEFT JOIN LATERAL (
            SELECT trust.name FROM academy_trust_classification classification
            JOIN academy_trust_type trust ON trust.academy_trust_type_id = classification.academy_trust_type_id
            WHERE links.responsibility_type_id = 1 AND classification.legal_entity_id = links.legal_entity_id AND classification.is_current
        ) trust_type ON true
        LEFT JOIN LATERAL (
            SELECT identifier.value
            FROM group_identifier identifier
            JOIN group_identifier_type identifier_type ON identifier_type.group_identifier_type_id = identifier.group_identifier_type_id
            WHERE identifier_type.name = 'Group UID'
              AND (identifier.provider_party_role_id = role.provider_party_role_id
                   OR identifier.organisation_group_id = links.organisation_group_id)
            ORDER BY identifier.is_current DESC, identifier.value
            LIMIT 1
        ) uid ON true
        WHERE coalesce(entity.name, organisation_group.name) IS NOT NULL
        """;

    private const string GroupSql = """
        SELECT uid.value AS uid, group_id.value AS group_id,
               coalesce(entity.name, organisation_group.name) AS name,
               coalesce(group_type.name, trust_type.name, role_type.name) AS group_type,
               CASE WHEN organisation_group.organisation_group_id IS NOT NULL THEN organisation_group.open_date
                    ELSE coalesce(entity.incorporation_date, role.start_date) END AS open_date,
               CASE WHEN organisation_group.organisation_group_id IS NOT NULL THEN organisation_group.close_date
                    ELSE coalesce(role.end_date, entity.dissolution_date) END AS close_date,
               (entity.incorporation_date IS NOT NULL) AS incorporated,
               identifiers.companies_house_number, identifiers.ukprn,
               la.code AS la_code, la.name AS la_name, region.name AS region,
               address.address_line_1, address.address_line_2, address.address_line_3, address.town, address.county, address.postcode,
               members.member_count,
               role.legal_entity_id, role.provider_party_role_type_id AS role_type_id, organisation_group.organisation_group_id,
               organisation_group.organisation_group_type_id
        FROM group_identifier uid
        JOIN group_identifier_type uid_type ON uid_type.group_identifier_type_id = uid.group_identifier_type_id AND uid_type.name = 'Group UID'
        JOIN group_identifier_issuer issuer ON issuer.group_identifier_issuer_id = uid.group_identifier_issuer_id AND issuer.name = 'GIAS'
        LEFT JOIN provider_party_role role ON role.provider_party_role_id = uid.provider_party_role_id
        LEFT JOIN provider_party_role_type role_type ON role_type.provider_party_role_type_id = role.provider_party_role_type_id
        LEFT JOIN legal_entity entity ON entity.legal_entity_id = role.legal_entity_id
        LEFT JOIN LATERAL (
            SELECT trust.name FROM academy_trust_classification classification
            JOIN academy_trust_type trust ON trust.academy_trust_type_id = classification.academy_trust_type_id
            WHERE classification.legal_entity_id = entity.legal_entity_id AND classification.is_current
        ) trust_type ON true
        LEFT JOIN organisation_group ON organisation_group.organisation_group_id = uid.organisation_group_id
        LEFT JOIN organisation_group_type group_type ON group_type.organisation_group_type_id = organisation_group.organisation_group_type_id
        LEFT JOIN LATERAL (
            SELECT candidate.value FROM group_identifier candidate
            JOIN group_identifier_type candidate_type ON candidate_type.group_identifier_type_id = candidate.group_identifier_type_id
            WHERE candidate_type.name = 'Group ID' AND candidate.is_current
              AND ((uid.provider_party_role_id IS NOT NULL AND candidate.provider_party_role_id = uid.provider_party_role_id)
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
                WHERE link.organisation_group_id = organisation_group.organisation_group_id AND link.is_current
            ) chosen JOIN address a ON a.address_id = chosen.address_id
            ORDER BY chosen.rank LIMIT 1
        ) address ON true
        LEFT JOIN local_authority_area la ON la.local_authority_area_id = organisation_group.local_authority_area_id
        LEFT JOIN local_authority_area_government_office_region region_link ON region_link.local_authority_area_id = la.local_authority_area_id
        LEFT JOIN government_office_region region ON region.government_office_region_id = region_link.government_office_region_id
        LEFT JOIN LATERAL (
            SELECT count(*)::int AS member_count FROM (
                SELECT m.provider_id FROM organisation_group_member m
                WHERE m.organisation_group_id = organisation_group.organisation_group_id
                  AND (m.joined_date IS NULL OR m.joined_date <= CURRENT_DATE)
                  AND (m.left_date IS NULL OR m.left_date > CURRENT_DATE)
                UNION
                SELECT r.provider_id FROM provider_responsibility r
                WHERE r.legal_entity_id = entity.legal_entity_id AND r.is_current
                  AND r.responsibility_type_id = CASE role.provider_party_role_type_id WHEN 1 THEN 1 WHEN 2 THEN 2 END
            ) current_members
        ) members ON true
        WHERE (role_type.name IN ('Academy trust', 'Foundation trust') OR organisation_group.organisation_group_id IS NOT NULL)
        """;

    public static Task<List<ProviderRecord>> ReadProvidersAsync(NpgsqlConnection connection, int urn, CancellationToken ct) =>
        ReadProvidersAsync(connection, "e.urn = @urn", [new NpgsqlParameter("urn", urn)], ct);

    /// <summary>Reads education providers matching a WHERE fragment over the aliases in <see cref="ProviderSql"/>.</summary>
    public static async Task<List<ProviderRecord>> ReadProvidersAsync(NpgsqlConnection connection, string? where,
        IEnumerable<NpgsqlParameter> parameters, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand(ProviderSql + (where is null ? "" : " WHERE " + where), connection);
        foreach (var parameter in parameters) command.Parameters.Add(parameter.Clone());
        command.CommandTimeout = 300;
        var result = new List<ProviderRecord>();
        await using (var reader = await command.ExecuteReaderAsync(ct))
        {
            while (await reader.ReadAsync(ct)) result.Add(ReadProvider(reader));
        }

        if (result.Count == 0) return result;
        var links = await ReadGroupLinksAsync(connection, result.Count <= 5000 ? result.Select(r => r.Urn).ToArray() : null, ct);
        foreach (var record in result)
        {
            if (links.TryGetValue(record.Urn, out var list)) record.Groups = list;
        }
        return result;
    }

    public static Task<List<GroupRecord>> ReadGroupsAsync(NpgsqlConnection connection, string uid, CancellationToken ct) =>
        ReadGroupsAsync(connection, "uid.value = @uid", [new NpgsqlParameter("uid", uid)], ct);

    /// <summary>Reads groups matching a WHERE fragment over the aliases in <see cref="GroupSql"/>.</summary>
    public static async Task<List<GroupRecord>> ReadGroupsAsync(NpgsqlConnection connection, string? where,
        IEnumerable<NpgsqlParameter> parameters, CancellationToken ct)
    {
        await using var command = new NpgsqlCommand(GroupSql + (where is null ? "" : " AND (" + where + ")"), connection);
        foreach (var parameter in parameters) command.Parameters.Add(parameter.Clone());
        command.CommandTimeout = 300;
        var result = new List<GroupRecord>();
        await using var reader = await command.ExecuteReaderAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            result.Add(new GroupRecord
            {
                Uid = reader.Text("uid")!,
                GroupId = reader.Text("group_id"),
                Name = reader.Text("name") ?? "Unnamed group",
                GroupType = reader.Text("group_type") ?? "Group",
                OpenDate = reader.Date("open_date"),
                CloseDate = reader.Date("close_date"),
                IsIncorporated = reader.Bool("incorporated") == true,
                CompaniesHouseNumber = reader.Text("companies_house_number"),
                Ukprn = reader.Text("ukprn"),
                LaCode = reader.Int("la_code"),
                LocalAuthority = reader.Text("la_name"),
                Region = reader.Text("region"),
                Address = new Address(reader.Text("address_line_1"), reader.Text("address_line_2"), reader.Text("address_line_3"),
                    reader.Text("town"), reader.Text("county"), reader.Text("postcode")),
                MemberCount = reader.Int("member_count") ?? 0,
                LegalEntityId = reader.IsDBNull(reader.GetOrdinal("legal_entity_id")) ? null : reader.GetGuid(reader.GetOrdinal("legal_entity_id")),
                RoleTypeId = reader.Int("role_type_id"),
                OrganisationGroupId = reader.IsDBNull(reader.GetOrdinal("organisation_group_id")) ? null : reader.GetGuid(reader.GetOrdinal("organisation_group_id")),
                OrganisationGroupTypeId = reader.Int("organisation_group_type_id"),
            });
        }
        return result;
    }

    private static async Task<Dictionary<int, List<GroupLink>>> ReadGroupLinksAsync(NpgsqlConnection connection, int[]? urns, CancellationToken ct)
    {
        var result = new Dictionary<int, List<GroupLink>>();
        if (!await RegistryDatabase.HasRelationsAsync(connection, ct,
                "education_provider.provider_responsibility", "education_provider.organisation_group_member",
                "education_provider.group_identifier", "education_provider.provider_party_role"))
        {
            return result;
        }
        await using var command = new NpgsqlCommand(
            "SELECT * FROM (" + GroupLinkSql + (urns is null ? "" : " AND e.urn = ANY(@urns)") + ") links ORDER BY urn, relationship, name", connection);
        if (urns is not null) command.Parameters.AddWithValue("urns", urns);
        command.CommandTimeout = 300;
        await using var reader = await command.ExecuteReaderAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            var key = reader.GetInt32(0);
            if (!result.TryGetValue(key, out var list)) result[key] = list = [];
            list.Add(new GroupLink(reader.Text("uid"), reader.Text("name")!, reader.Text("relationship")!, reader.Text("group_type")));
        }
        return result;
    }

    private static ProviderRecord ReadProvider(NpgsqlDataReader reader) => new()
    {
        ProviderId = reader.GetGuid(reader.GetOrdinal("provider_id")),
        Urn = reader.GetInt32(reader.GetOrdinal("urn")),
        Name = reader.Text("name")!,
        Ukprn = reader.Text("ukprn"),
        ProviderNumber = reader.Int("provider_number"),
        TypeCode = reader.Text("type_code")!,
        TypeName = reader.Text("type_name")!,
        TypeCategory = reader.Text("type_category")!,
        AcademyRoute = reader.Text("academy_route"),
        Phase = reader.Text("phase"),
        FurtherEducationType = reader.Text("fe_type"),
        Section41 = reader.Text("section_41"),
        ReligiousCharacter = reader.Text("religious_character"),
        ReligiousEthos = reader.Text("religious_ethos"),
        Diocese = reader.Text("diocese"),
        OfstedLink = reader.Text("ofsted_link"),
        Inspectorate = reader.Text("inspectorate"),
        InspectorateCategory = reader.Text("inspectorate_category"),
        InspectionReportUrl = reader.Text("inspection_report_url"),
        LastInspectionVisit = reader.Date("last_inspection_visit_date"),
        NextInspectionVisit = reader.Date("next_inspection_visit_date"),
        Status = reader.Text("status"),
        OpenDate = reader.Date("open_date"),
        CloseDate = reader.Date("close_date"),
        ReasonOpened = reader.Text("reason_opened"),
        ReasonClosed = reader.Text("reason_closed"),
        LastChanged = reader.Date("last_changed_date"),
        LaCode = reader.Int("la_code"),
        LocalAuthority = reader.Text("la_name"),
        Region = reader.Text("region"),
        District = reader.Text("district"),
        Ward = reader.Text("ward"),
        Constituency = reader.Text("constituency"),
        GovernmentOfficeRegion = reader.Text("government_office_region"),
        UrbanRural = reader.Text("urban_rural"),
        GssLocalAuthorityCode = reader.Text("gss_local_authority_code"),
        Uprn = reader.Text("uprn"),
        Msoa = reader.Text("msoa"),
        Lsoa = reader.Text("lsoa"),
        Easting = reader.Text("easting"),
        Northing = reader.Text("northing"),
        Address = new Address(reader.Text("address_line_1"), reader.Text("address_line_2"), reader.Text("address_line_3"),
            reader.Text("town"), reader.Text("county"), reader.Text("postcode")),
        Website = reader.Text("website"),
        Telephone = reader.Text("telephone_number"),
        Gender = reader.Text("gender"),
        AdmissionsPolicy = reader.Text("admissions_policy"),
        SpecialPupilsWithPlan = reader.Int("special_pupils_with_statement_or_ehc_plan"),
        SpecialPupilsWithoutPlan = reader.Int("special_pupils_without_statement_or_ehc_plan"),
        SpecialPupilCensusDate = reader.Date("special_pupil_census_date"),
        Boarding = reader.Text("boarding"),
        Nursery = reader.Text("nursery"),
        SixthForm = reader.Text("sixth_form"),
        HasSpecialClasses = reader.Bool("has_special_classes"),
        AgeLow = reader.Int("age_low"),
        AgeHigh = reader.Int("age_high"),
        Capacity = reader.Int("school_capacity"),
        Pupils = reader.Int("pupil_count"),
        FreeSchoolMeals = reader.Int("free_school_meal_measure"),
        CensusDate = reader.Date("census_date"),
        SpecialistProvision = reader.Text("specialist_provision"),
        ResourcedCapacity = reader.Int("resourced_capacity"),
        ResourcedPupils = reader.Int("resourced_pupils"),
        SenUnitCapacity = reader.Int("sen_unit_capacity"),
        SenUnitPupils = reader.Int("sen_unit_pupils"),
        SenTypes = reader.TextArray("sen_types"),
    };
}
