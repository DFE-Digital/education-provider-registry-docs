using System.Text.Json.Nodes;
using System.Text.RegularExpressions;
using ApiDemo;

var checks = 0;
void Check(bool condition, string message)
{
    if (!condition) throw new InvalidOperationException(message);
    checks++;
}

foreach (var name in new[] { "No boarders", "No Nursery Classes", "Does not have a sixth form",
    "Not approved", "None", "Not applicable", "Not recorded", "Unknown", "NULL", " N/A ", "" })
    Check(PublicationValues.Coded("2", name) is null, $"Suppressed classification: {name}");

foreach (var name in new[] { "Boarding school", "Has Nursery Classes", "Has a sixth form",
    "Approved", "Non-selective", "Inter- / non- denominational", "Change Religious Character" })
    Check(PublicationValues.Coded("02", name)?["code"]!.GetValue<string>() == "02",
        $"Keep positive facts, meaningful classifications and leading zeroes: {name}");

Check(PublicationValues.Coded("0", "Meaningful classification") is not null, "Zero is not a universal placeholder code");
Check(new Obj().Add("classification", PublicationValues.Coded("NA", "Meaningful classification"))
    .Build()?["classification"]?["code"]?.GetValue<string>() == "NA", "Do not interpret codes as placeholder labels");
Check(PublicationValues.Normalize(JsonValue.Create(0.0m)) is not null, "Zero percentages remain meaningful");
Check(PublicationValues.Normalize(JsonValue.Create(false)) is null, "False JSON nodes follow the same rule as boolean overloads");
var facts = new Obj().Add("falseFlag", false).Add("nullFlag", (bool?)null).Add("trueFlag", true)
    .Add("zeroCount", 0).Add("empty", " ").Add("placeholder", "Not recorded")
    .Add("emptyArray", new JsonArray()).Add("emptyObject", new JsonObject()).Build()!;
Check(facts.Count == 2 && facts["trueFlag"]!.GetValue<bool>() && facts["zeroCount"]!.GetValue<int>() == 0,
    "Only positive flags and meaningful zeroes remain");

var nested = JsonNode.Parse("""
    {"urn":"123456","educationProviderName":"No Limits School",
     "educationAdmissionsAndProvision":{"boardingProvision":{"code":"1","name":"No boarders"},
       "nurseryProvision":{"code":"2","name":"No Nursery Classes"},
       "sixthFormProvision":{"code":"2","name":"Does not have a sixth form"},"specialClassProvision":false},
     "faithContext":{"religiousCharacter":{"code":"06","name":"None"}},
     "senAndResourcedProvision":{"typeOfSenProvision":[{"name":"None"},{"name":"Autistic Spectrum Disorder"}]},
     "sites":[{"siteId":"a","isMainSite":false},{"siteId":"b","isMainSite":true}],
     "sponsor":{"name":"No Limits"}}
    """)!;
PublicationValues.Normalize(nested);
Check(nested["educationAdmissionsAndProvision"] is null && nested["faithContext"] is null,
    "Remove parents left empty by negative facts");
Check(nested["sites"]![0]!["isMainSite"] is null && nested["sites"]![1]!["isMainSite"]!.GetValue<bool>(),
    "Site flags are true-only");
Check(nested["senAndResourcedProvision"]!["typeOfSenProvision"]!.AsArray().Count == 1, "Remove placeholder array entries");
Check(nested["sponsor"]!["name"]!.GetValue<string>() == "No Limits", "Do not mistake real organisation names for negative classifications");

if (args.Length > 0)
{
    var root = Path.GetFullPath(args[0]);
    int VerifyProviders(JsonNode? node)
    {
        if (node is JsonObject obj)
        {
            if (obj["urn"] is JsonValue && obj["educationProviderName"] is JsonValue)
            {
                var clean = PublicationValues.Normalize(obj.DeepClone());
                Check(JsonNode.DeepEquals(obj, clean), "Provider example or capture contains a suppressed fact");
                return 1;
            }
            return obj.Sum(property => VerifyProviders(property.Value));
        }
        return node is JsonArray array ? array.Sum(VerifyProviders) : 0;
    }
    var document = JsonNode.Parse(File.ReadAllText(Path.Combine(root, "education-provider-api.openapi.json")))!;
    Check(VerifyProviders(document) > 0, "Published contract examples inspected");
    var definitions = document["definitions"]!.AsObject();
    Check(!definitions["Site"]!["required"]!.AsArray().Any(value => value!.GetValue<string>() == "isMainSite"),
        "isMainSite is optional in the contract");
    foreach (var definition in definitions)
        if (definition.Value?["properties"] is JsonObject properties)
            foreach (var property in properties)
                if (property.Value?["type"]?.GetValue<string>() == "boolean")
                    Check(property.Value["enum"] is JsonArray allowed && allowed.Count == 1 && allowed[0]!.GetValue<bool>(),
                        $"Provider boolean permits only true: {definition.Key}.{property.Key}");

    foreach (var markdown in Directory.GetFiles(root, "*.md"))
        foreach (Match block in Regex.Matches(File.ReadAllText(markdown), @"```json\s*\r?\n(.*?)\r?\n```", RegexOptions.Singleline))
            VerifyProviders(JsonNode.Parse(block.Groups[1].Value));

    foreach (var file in Directory.GetFiles(Path.Combine(root, "api-demo", "precanned-responses"), "GET*.json"))
    {
        var capture = JsonNode.Parse(File.ReadAllText(file))!;
        var page = capture as JsonObject;
        var hasNext = page?["hasNextPage"]?.DeepClone();
        var hasNextMember = page?.ContainsKey("hasNextPage") == true;
        VerifyProviders(capture);
        Check(!hasNextMember || JsonNode.DeepEquals(hasNext, page!["hasNextPage"]), "Pagination metadata is retained");
    }
}
Console.WriteLine($"PASS: {checks} provider omission and contract checks. No database access.");
