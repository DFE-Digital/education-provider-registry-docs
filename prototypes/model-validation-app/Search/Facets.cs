namespace EprModelValidation.Search;

public enum FacetScope { Both, Provider, Group }
public enum FacetStyle { Checkbox, Autocomplete, TypeGroups }

/// <summary>
/// A filter over one value of a record, expressed as SQL against the model.
/// <see cref="ProviderSql"/> reads the value for an education provider row and
/// <see cref="GroupSql"/> for a group row (see <see cref="SqlSearch"/> for the
/// aliases). A null expression means the facet doesn't apply to that kind.
/// Facets that can be blank offer a "Not recorded" option. The new model never
/// stores "Not applicable", so that prototype option becomes "Not recorded".
/// </summary>
public sealed record Facet(string Key, string Label, FacetStyle Style, string? ProviderSql, string? GroupSql,
    string? NotRecordedLabel = null, string? LookupKey = null, bool MultiValued = false)
{
    public const string NotRecorded = "Not recorded";

    public FacetScope Scope => ProviderSql is not null && GroupSql is not null ? FacetScope.Both
        : ProviderSql is not null ? FacetScope.Provider : FacetScope.Group;

    public string LabelFor(string value) => value == NotRecorded && NotRecordedLabel is not null ? NotRecordedLabel : value;
}

public static class Facets
{
    /// <summary>The prototype's filters, in its order. Date and age ranges are handled separately.</summary>
    public static readonly IReadOnlyList<Facet> All =
    [
        new("status", "Operating status", FacetStyle.Checkbox, "status.name", "g.status", LookupKey: "status"),
        new("region", "Region", FacetStyle.Checkbox, "coalesce(region.name, la_region.name)", "g.region", "No region recorded", "region"),
        new("local_authority", "Local authority", FacetStyle.Autocomplete, "la.name", "g.la_name", LookupKey: "local_authority"),
        new("phase", "Phase of education", FacetStyle.Checkbox, "phase.name", null, "No phase recorded", "phase"),
        new("type", "Education provider type", FacetStyle.TypeGroups, "t.name", null),
        new("group_type", "Education group type", FacetStyle.Checkbox, null, "g.group_type", LookupKey: "group_type"),
        new("fe_type", "Further education type", FacetStyle.Checkbox, "fe.name", null, LookupKey: "fe_type"),
        new("section_41", "Section 41 (approved for SEND provision)", FacetStyle.Checkbox, "s41.name", null, "No approval status recorded", "section_41"),
        new("sen_type", "Type of SEN provision", FacetStyle.Checkbox, "sen.name", null, "No type of SEN provision recorded", "sen_type", MultiValued: true),
        new("resourced_provision", "Resourced provision", FacetStyle.Checkbox, "specialist_type.name", null, "No resourced provision recorded", "resourced_provision"),
        new("gender", "Gender", FacetStyle.Checkbox, "gender.name", null, "No gender of entry recorded", "gender"),
        new("special_classes", "Special classes", FacetStyle.Checkbox,
            "CASE provision.has_special_classes WHEN true THEN 'Has special classes' WHEN false THEN 'No special classes' END",
            null, "No special classes recorded", "special_classes"),
        new("admissions_policy", "Admissions policy", FacetStyle.Checkbox, "admissions.name", null, "No admissions policy recorded", "admissions_policy"),
        new("boarding", "Boarding provision", FacetStyle.Checkbox, "boarding.name", null, "No boarding provision recorded", "boarding"),
        new("nursery_provision", "Nursery provision", FacetStyle.Checkbox, "nursery.name", null, "No nursery provision recorded", "nursery_provision"),
        new("sixth_form", "Sixth form provision", FacetStyle.Checkbox, "sixth.name", null, "No sixth form provision recorded", "sixth_form"),
        new("religious_character", "Religious character", FacetStyle.Checkbox, "rc.name", null, "No religious character recorded", "religious_character"),
        new("religious_ethos", "Religious ethos", FacetStyle.Checkbox, "ethos.name", null, "No religious ethos recorded", "religious_ethos"),
        new("diocese", "Diocese", FacetStyle.Autocomplete, "diocese.name", null, LookupKey: "diocese"),
    ];

    public static readonly IReadOnlyDictionary<string, Facet> ByKey = All.ToDictionary(f => f.Key);

    /// <summary>
    /// The filters the prototype shows for each record type. All results show every filter,
    /// providers every filter but group type, and groups only operating status and group type.
    /// </summary>
    public static bool ShownFor(Facet facet, string? kind) => kind switch
    {
        "group" => facet.Key is "status" or "group_type",
        "provider" => facet.ProviderSql is not null,
        _ => true,
    };

    /// <summary>The order the prototype lists provider type groups in.</summary>
    public static readonly IReadOnlyList<string> CategoryOrder =
    [
        "Academies", "Local authority maintained schools", "Free Schools", "Independent schools", "Special schools",
        "Colleges", "Children's Centres", "Other types", "Universities", "Welsh schools", "Online provider",
    ];

    public static readonly IReadOnlyList<string> DefaultStatuses = ["Open", "Open, but proposed to close"];
}
