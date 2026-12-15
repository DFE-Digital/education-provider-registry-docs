namespace EprModelValidation.Records;

public enum RecordKind { Provider, Group }

public sealed record Address(string? Line1, string? Line2, string? Line3, string? Town, string? County, string? Postcode)
{
    public string? Street => Join(Line1, Line2, Line3);
    public string? OneLine => Join(Line1, Line2, Line3, Town, County, Postcode);

    private static string? Join(params string?[] parts)
    {
        var text = string.Join(", ", parts.Where(p => !string.IsNullOrWhiteSpace(p)).Select(p => p!.Trim()));
        return text.Length == 0 ? null : text;
    }
}

/// <summary>A current link from an education provider to a group, trust or council.</summary>
public sealed record GroupLink(string? Uid, string Name, string Relationship, string? GroupType);

/// <summary>One education provider, read from the new model.</summary>
public sealed class ProviderRecord
{
    public Guid ProviderId { get; init; }
    public int Urn { get; init; }
    public required string Name { get; init; }
    public string? Ukprn { get; init; }
    public int? ProviderNumber { get; init; }
    public required string TypeCode { get; init; }
    public required string TypeName { get; init; }
    public required string TypeCategory { get; init; }
    public string? AcademyRoute { get; init; }
    public string? Phase { get; init; }
    public string? FurtherEducationType { get; init; }
    public string? Section41 { get; init; }
    public string? ReligiousCharacter { get; init; }
    public string? ReligiousEthos { get; init; }
    public string? Diocese { get; init; }
    public string? OfstedLink { get; init; }
    public string? Inspectorate { get; init; }
    public string? InspectorateCategory { get; init; }
    public string? InspectionReportUrl { get; init; }
    public DateOnly? LastInspectionVisit { get; init; }
    public DateOnly? NextInspectionVisit { get; init; }
    public string? Status { get; init; }
    public DateOnly? OpenDate { get; init; }
    public DateOnly? CloseDate { get; init; }
    public string? ReasonOpened { get; init; }
    public string? ReasonClosed { get; init; }
    public DateOnly? LastChanged { get; init; }
    public int? LaCode { get; init; }
    public string? LocalAuthority { get; init; }
    public string? Region { get; init; }
    public string? District { get; init; }
    public string? Ward { get; init; }
    public string? Constituency { get; init; }
    public string? GovernmentOfficeRegion { get; init; }
    public string? UrbanRural { get; init; }
    public string? GssLocalAuthorityCode { get; init; }
    public string? Uprn { get; init; }
    public string? Msoa { get; init; }
    public string? Lsoa { get; init; }
    public string? Easting { get; init; }
    public string? Northing { get; init; }
    public required Address Address { get; init; }
    public string? Website { get; init; }
    public string? Telephone { get; init; }
    public string? Gender { get; init; }
    public string? AdmissionsPolicy { get; init; }
    public int? SpecialPupilsWithPlan { get; init; }
    public int? SpecialPupilsWithoutPlan { get; init; }
    public DateOnly? SpecialPupilCensusDate { get; init; }
    public string? Boarding { get; init; }
    public string? Nursery { get; init; }
    public string? SixthForm { get; init; }
    public bool? HasSpecialClasses { get; init; }
    public int? AgeLow { get; init; }
    public int? AgeHigh { get; init; }
    public int? Capacity { get; init; }
    public int? Pupils { get; init; }
    public int? FreeSchoolMeals { get; init; }
    public DateOnly? CensusDate { get; init; }
    public string? SpecialistProvision { get; init; }
    public int? ResourcedCapacity { get; init; }
    public int? ResourcedPupils { get; init; }
    public int? SenUnitCapacity { get; init; }
    public int? SenUnitPupils { get; init; }
    public IReadOnlyList<string> SenTypes { get; init; } = [];
    public IReadOnlyList<GroupLink> Groups { get; set; } = [];

    /// <summary>DfE number (LAESTAB), shown as LA code, slash, four-digit education provider number.</summary>
    public string? DfeNumber => LaCode is int la && ProviderNumber is int number ? $"{la:000}/{number:0000}" : null;

    public bool IsOpen => Status is not null && Status.StartsWith("Open", StringComparison.OrdinalIgnoreCase);
}

/// <summary>A trust, foundation trust, federation or children's centre group, identified by its GIAS group UID.</summary>
public sealed class GroupRecord
{
    public required string Uid { get; init; }
    public string? GroupId { get; init; }
    public required string Name { get; init; }
    public required string GroupType { get; init; }
    public DateOnly? OpenDate { get; init; }
    public DateOnly? CloseDate { get; init; }
    public bool IsIncorporated { get; init; }
    public string? CompaniesHouseNumber { get; init; }
    public string? Ukprn { get; init; }
    public int? LaCode { get; init; }
    public string? LocalAuthority { get; init; }
    public string? Region { get; init; }
    public required Address Address { get; init; }
    public int MemberCount { get; init; }
    public Guid? LegalEntityId { get; init; }
    public int? RoleTypeId { get; init; }
    public Guid? OrganisationGroupId { get; init; }
    public int? OrganisationGroupTypeId { get; init; }

    // Children's-centre groups (2) and collaborations (3) have no group governance tab.
    public bool ShowsGovernance => OrganisationGroupTypeId is not (2 or 3);

    public string Status => CloseDate is DateOnly closed && closed <= DateOnly.FromDateTime(DateTime.Today) ? "Closed" : "Open";

    /// <summary>The word the prototype uses for this group's members.</summary>
    public string MemberNoun => GroupType switch
    {
        _ when GroupType.Contains("academy trust", StringComparison.OrdinalIgnoreCase) => "academies",
        _ when GroupType.StartsWith("Children", StringComparison.OrdinalIgnoreCase) => "centres",
        _ => "providers",
    };
}
