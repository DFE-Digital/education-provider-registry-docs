using System.Collections.Frozen;

namespace EprModelValidation.Records;

public enum ProviderField
{
    LocalAuthority, Region, Phase, ProviderType, OperatingStatus, OpenDate, ReasonOpened,
    DfeNumber, Ukprn, Urn, Pupils, Capacity, FreeSchoolMeals, SenTypes, ResourcedProvision,
    Section41, Address, Website, Telephone, Ofsted, AgeRange, Gender, AdmissionsPolicy,
    Boarding, Nursery, SixthForm, SpecialClasses, FurtherEducationType, ReligiousCharacter,
    ReligiousEthos, Diocese, Groups, Sponsors, Responsibilities, LastChanged,
    Inspectorate, InspectionReport, LastInspectionVisit, NextInspectionVisit,
    SpecialPupilsWithPlan, SpecialPupilsWithoutPlan, ProprietorName,
    GovernmentOfficeRegion, District, Ward, ParliamentaryConstituency, UrbanRural,
    GssLocalAuthorityCode, Easting, Northing, Uprn, Msoa, Lsoa
}

public sealed record ProviderFieldRule(string Label, params string[] ProviderTypes)
{
    // No type restriction preserves the existing display behaviour for that field.
    public bool AppliesTo(string typeCode) => ProviderTypes.Length == 0 || ProviderTypes.Contains(typeCode);
}

/// <summary>
/// Central Details-page and CSV field labels and provider-type visibility rules.
/// Missing values are handled by the renderer, separately from type applicability.
/// This is display policy, not a database constraint or an inferred validation matrix.
/// </summary>
public static class ProviderFieldPolicy
{
    public static readonly FrozenDictionary<ProviderField, ProviderFieldRule> Rules =
        new Dictionary<ProviderField, ProviderFieldRule>
        {
            [ProviderField.LocalAuthority] = new("Local authority"),
            [ProviderField.Region] = new("Region"),
            [ProviderField.Phase] = new("Phase of education"),
            [ProviderField.ProviderType] = new("Education provider type"),
            [ProviderField.OperatingStatus] = new("Operating status"),
            [ProviderField.OpenDate] = new("Open date"),
            [ProviderField.ReasonOpened] = new("Reason establishment opened"),
            [ProviderField.DfeNumber] = new("DfE number"),
            [ProviderField.Ukprn] = new("UK Provider Reference Number (UKPRN)"),
            [ProviderField.Urn] = new("Unique Reference Number (URN)"),
            [ProviderField.Pupils] = new("Number of pupils"),
            [ProviderField.Capacity] = new("School capacity"),
            [ProviderField.FreeSchoolMeals] = new("Pupils eligible for free school meals"),
            [ProviderField.SenTypes] = new("Type of SEN provision"),
            [ProviderField.ResourcedProvision] = new("Resourced provision"),
            [ProviderField.Section41] = new("Section 41 (approved for SEND provision)"),
            [ProviderField.Address] = new("Address"),
            [ProviderField.Website] = new("Website"),
            [ProviderField.Telephone] = new("Telephone"),
            [ProviderField.Ofsted] = new("Ofsted"),
            [ProviderField.AgeRange] = new("Age range"),
            [ProviderField.Gender] = new("Gender"),
            [ProviderField.AdmissionsPolicy] = new("Admissions policy"),
            [ProviderField.Boarding] = new("Boarding provision"),
            [ProviderField.Nursery] = new("Nursery provision"),
            [ProviderField.SixthForm] = new("Sixth form provision"),
            [ProviderField.SpecialClasses] = new("Special classes"),
            [ProviderField.FurtherEducationType] = new("Further education type"),
            [ProviderField.ReligiousCharacter] = new("Religious character"),
            [ProviderField.ReligiousEthos] = new("Religious ethos"),
            [ProviderField.Diocese] = new("Diocese"),
            [ProviderField.Groups] = new("Part of group"),
            [ProviderField.Sponsors] = new("Sponsor"),
            [ProviderField.Responsibilities] = new("Responsibilities"),
            [ProviderField.LastChanged] = new("Date last changed/confirmed"),
            [ProviderField.Inspectorate] = new("Inspectorate name", "08", "10", "11", "37"),
            [ProviderField.SpecialPupilsWithPlan] = new("Number of special pupils under a SEN statement/EHC plan"),
            [ProviderField.SpecialPupilsWithoutPlan] = new("Number of special pupils not under a SEN statement/EHC plan"),
            [ProviderField.ProprietorName] = new("Proprietor's name", "08", "10", "11", "37"),
            [ProviderField.InspectionReport] = new("Inspectorate report", "37"),
            [ProviderField.LastInspectionVisit] = new("Date of last inspection visit", "37"),
            [ProviderField.NextInspectionVisit] = new("Date of next inspection visit", "37"),
            [ProviderField.GovernmentOfficeRegion] = new("Government office region (GOR)"),
            [ProviderField.District] = new("District"),
            [ProviderField.Ward] = new("Ward"),
            [ProviderField.ParliamentaryConstituency] = new("Parliamentary constituency"),
            [ProviderField.UrbanRural] = new("Urban/rural description"),
            [ProviderField.GssLocalAuthorityCode] = new("Government Statistical Service (GSS) local authority code"),
            [ProviderField.Easting] = new("Easting"),
            [ProviderField.Northing] = new("Northing"),
            [ProviderField.Uprn] = new("Unique property reference number (UPRN)"),
            [ProviderField.Msoa] = new("Middle super output area (MSOA)"),
            [ProviderField.Lsoa] = new("Lower super output area (LSOA)"),
        }.ToFrozenDictionary();

    public static bool Shows(ProviderField field, string typeCode) => Rules[field].AppliesTo(typeCode);
    public static string Label(ProviderField field) => Rules[field].Label;
}
