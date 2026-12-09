using System.Text.Json.Nodes;

namespace ApiDemo;

/// <summary>Omission rules for provider facts, not pagination or error metadata.</summary>
internal static class PublicationValues
{
    private static readonly HashSet<string> Placeholders = new(StringComparer.OrdinalIgnoreCase)
    {
        "null", "none", "unknown", "not applicable", "not recorded", "not known",
        "not available", "not provided", "not supplied", "not stated", "not collected",
        "n/a", "n.a.", "na", "no", "nil", "missing", "unavailable"
    };

    internal static bool IsPlaceholder(string? value) =>
        string.IsNullOrWhiteSpace(value) || Placeholders.Contains(value.Trim());

    internal static bool IsNegativeClassification(string? name) =>
        IsPlaceholder(name) || name!.Trim().StartsWith("No ", StringComparison.OrdinalIgnoreCase)
        || name.Trim().StartsWith("Does not ", StringComparison.OrdinalIgnoreCase)
        || name.Trim().Equals("Not approved", StringComparison.OrdinalIgnoreCase);

    internal static JsonObject? Coded(string? code, string? name) =>
        string.IsNullOrWhiteSpace(code) || IsNegativeClassification(name)
            ? null : new JsonObject { ["code"] = code, ["name"] = name };

    /// <summary>Remove suppressed leaves and any containers they leave empty.</summary>
    internal static JsonNode? Normalize(JsonNode? node, string? propertyName = null)
    {
        if (node is JsonValue value)
        {
            if (value.TryGetValue<bool>(out var boolean) && !boolean) return null;
            if (value.TryGetValue<string>(out var text) && IsPlaceholder(text)) return null;
        }
        else if (node is JsonObject obj)
        {
            if ((obj.ContainsKey("code") || propertyName is "typeOfSenProvision" or "typeOfResourcedProvision")
                && obj["name"] is JsonValue name && name.TryGetValue<string>(out var label)
                && IsNegativeClassification(label)) return null;

            foreach (var key in obj.Select(property => property.Key).ToArray())
            {
                // Codes have field-specific meanings; e.g. NA may be a real code.
                if (key == "code" && obj[key] is JsonValue code && code.TryGetValue<string>(out var text)
                    && !string.IsNullOrWhiteSpace(text)) continue;
                if (Normalize(obj[key], key) is null) obj.Remove(key);
            }
            if (obj.Count == 0) return null;
        }
        else if (node is JsonArray array)
        {
            for (var index = array.Count - 1; index >= 0; index--)
                if (Normalize(array[index], propertyName) is null) array.RemoveAt(index);
            if (array.Count == 0) return null;
        }
        return node;
    }
}

/// <summary>Build a provider-fact object, omitting negative and empty values.</summary>
internal sealed class Obj
{
    private readonly JsonObject _object = new();

    public Obj Add(string name, JsonNode? value)
    {
        if (PublicationValues.Normalize(value, name) is { } meaningful) _object[name] = meaningful;
        return this;
    }

    public Obj Add(string name, string? value) =>
        PublicationValues.IsPlaceholder(value) ? this : Add(name, JsonValue.Create(value));

    public Obj Add(string name, int? value) =>
        value is null ? this : Add(name, JsonValue.Create(value.Value));

    public Obj Add(string name, bool? value) =>
        value is true ? Add(name, JsonValue.Create(true)) : this;

    public JsonObject? Build() => _object.Count > 0 ? _object : null;
}
