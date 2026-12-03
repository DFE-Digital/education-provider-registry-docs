namespace ReorganisationTimeline;

/// <summary>Plain-English titles, because the database stores no title for a reorganisation.</summary>
public static class Titles
{
    public static string ForReorganisation(string pattern, string? cause, IReadOnlyList<ItemParticipant> people)
    {
        string Names(string outcome) => Join(people.Where(p => p.Outcome == outcome).Select(p => p.Name).ToList());
        var closed = Names("Closed");
        var opened = Names("Opened");
        var continued = Names("Continued");
        if (pattern == "Succession")
        {
            string References(string outcome) => Join(people.Where(p => p.Outcome == outcome)
                .Select(p => $"{p.Urn} {p.Name}").ToList());
            var entered = people.FirstOrDefault(p => p.IsEntered);
            if (entered?.Outcome == "Closed") return $"Successor: {References("Opened")}";
            if (entered?.Outcome == "Opened") return $"Predecessor: {References("Closed")}";
            if (entered is not null && closed == "")
            {
                var others = Join(people.Where(p => p.Urn != entered.Urn)
                    .Select(p => $"{p.Urn} {p.Name}").ToList());
                return entered.Side == "from" ? $"Successor: {others}" : $"Predecessor: {others}";
            }
            return $"{opened} succeeded {closed}";
        }

        return pattern switch
        {
            "Merge" when closed != "" && continued != "" => $"{closed} merged into {continued}",
            "Merge" => "Provision merged into continuing establishments",
            "Amalgamation" when opened != "" => $"{opened} formed",
            "Amalgamation" when continued != "" => $"{closed} amalgamated into {continued}",
            "Split" when closed != "" => $"{closed} split",
            "Split" when continued != "" && opened != "" => $"Split from {continued} to {opened}",
            "Spin-out" when opened != "" => $"{opened} spun out",
            "Transfer between continuing establishments" => "Provision transferred between establishments",
            _ when closed != "" => $"{closed} reorganised",
            _ => "Establishments reorganised",
        };
    }

    public static string ForPair(string kind, string from, string to, bool enteredFrom = false, bool enteredTo = false) =>
        kind == "succession"
            ? enteredFrom ? $"Successor: {to}" : enteredTo ? $"Predecessor: {from}" : $"{to} succeeded {from}"
            : $"Provision transferred from {from} to {to}";

    private static string Join(IReadOnlyList<string> names) => names.Count switch
    {
        0 => "",
        1 => names[0],
        2 => $"{names[0]} and {names[1]}",
        _ => string.Join(", ", names.Take(names.Count - 1)) + " and " + names[^1],
    };
}
