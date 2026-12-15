using System.Globalization;
using System.Text;
using EprModelValidation.Records;

namespace EprModelValidation.Search;

/// <summary>
/// The prototype's CSV layout. Headteacher is left out because the new model
/// doesn't hold people yet.
/// </summary>
public static class CsvExport
{
    private static readonly string[] Header =
    [
        "URN or UID", "Record type", "Name", "Type", "Detailed type", "Operating status", "Open date", "Closed date",
        "Region", "Local authority", "Phase of education", "Street", "Town", "County", "Postcode", "DfE number (LAESTAB)",
        "UKPRN", "Gender", "Age low", "Age high", "School capacity", "Number of pupils", "Pupils in resourced provision",
        "Resourced provision capacity", "Pupils in SEN unit", "SEN unit capacity", "Type of SEN provision", "Resourced provision",
        "Section 41 (approved for SEND provision)", "Boarding provision", "Nursery provision", "Sixth form provision",
        "Admissions policy", "Special classes", "Religious character", "Diocese", "Website", "Date last changed/confirmed", "Part of group",
        "Inspectorate name", "Inspectorate report", "Date of last inspection visit", "Date of next inspection visit",
        "Number of special pupils under a SEN statement/EHC plan", "Number of special pupils not under a SEN statement/EHC plan",
    ];

    public static byte[] Write(IEnumerable<SearchDocument> documents)
    {
        var builder = new StringBuilder();
        builder.Append('﻿');
        AppendRow(builder, Header);
        foreach (var document in documents) AppendRow(builder, Row(document));
        return Encoding.UTF8.GetBytes(builder.ToString());
    }

    private static IEnumerable<string?> Row(SearchDocument d)
    {
        if (d.Provider is { } e)
        {
            return
            [
                e.Urn.ToString(CultureInfo.InvariantCulture), "URN", e.Name, e.TypeCategory, e.TypeName, e.Status, Date(e.OpenDate), Date(e.CloseDate),
                e.Region, e.LocalAuthority, e.Phase, e.Address.Street, e.Address.Town, e.Address.County, e.Address.Postcode, e.DfeNumber,
                e.Ukprn, e.Gender, Number(e.AgeLow), Number(e.AgeHigh), Number(e.Capacity), Number(e.Pupils), Number(e.ResourcedPupils),
                Number(e.ResourcedCapacity), Number(e.SenUnitPupils), Number(e.SenUnitCapacity), string.Join("; ", e.SenTypes),
                e.SpecialistProvision, e.Section41, e.Boarding, e.Nursery, e.SixthForm, e.AdmissionsPolicy,
                e.HasSpecialClasses switch { true => "Has special classes", false => "No special classes", _ => null },
                e.ReligiousCharacter, e.Diocese, e.Website, Date(e.LastChanged), string.Join("; ", e.Groups.Select(g => g.Name)),
                InspectionValue(ProviderField.Inspectorate, e.Inspectorate, e.TypeCode),
                InspectionValue(ProviderField.InspectionReport, e.InspectionReportUrl, e.TypeCode),
                InspectionValue(ProviderField.LastInspectionVisit, Date(e.LastInspectionVisit), e.TypeCode),
                InspectionValue(ProviderField.NextInspectionVisit, Date(e.NextInspectionVisit), e.TypeCode),
                Number(e.SpecialPupilsWithPlan), Number(e.SpecialPupilsWithoutPlan),
            ];
        }
        var g = d.Group!;
        string?[] group =
        [
            g.Uid, "UID", g.Name, g.GroupType, null, g.Status, Date(g.OpenDate), Date(g.CloseDate),
            g.Region, g.LocalAuthority, null, g.Address.Street, g.Address.Town, g.Address.County, g.Address.Postcode, null, g.Ukprn,
        ];
        return group.Concat(Enumerable.Repeat<string?>(null, Header.Length - group.Length));
    }

    private static string? Date(DateOnly? date) => date?.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
    private static string? InspectionValue(ProviderField field, string? value, string typeCode) =>
        ProviderFieldPolicy.Shows(field, typeCode) ? value : null;
    private static string? Number(int? value) => value?.ToString(CultureInfo.InvariantCulture);

    private static void AppendRow(StringBuilder builder, IEnumerable<string?> values)
    {
        builder.AppendJoin(',', values.Select(Escape));
        builder.Append("\r\n");
    }

    private static string Escape(string? value)
    {
        if (string.IsNullOrEmpty(value)) return "";
        return value.IndexOfAny([',', '"', '\r', '\n']) >= 0 ? "\"" + value.Replace("\"", "\"\"") + "\"" : value;
    }
}
