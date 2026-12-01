using ReorganisationTimeline;

// Calls the production title formatter only. Does not start the web app.
var oldSchool = new ItemParticipant(400558, "Llangattock C.I.W. School", "Closed", [], "from", true);
var newSchool = new ItemParticipant(402322, "Llangattock C.I.W. Primary School", "Opened", [], "to", false);
var checkedCount = 0;
void Expect(string actual, string expected)
{
    if (actual != expected) throw new InvalidOperationException($"Expected '{expected}', got '{actual}'.");
    checkedCount++;
}

Expect(Titles.ForReorganisation("Succession", null, [oldSchool, newSchool]),
    "Successor: 402322 Llangattock C.I.W. Primary School");
Expect(Titles.ForReorganisation("Succession", null, [oldSchool with { IsEntered = false }, newSchool with { IsEntered = true }]),
    "Predecessor: 400558 Llangattock C.I.W. School");
Expect(Titles.ForReorganisation("Succession", null, [oldSchool with { IsEntered = false }, newSchool]),
    "Llangattock C.I.W. Primary School succeeded Llangattock C.I.W. School");
Expect(Titles.ForReorganisation("Succession", "Academy conversion", [oldSchool, newSchool]),
    "Successor: 402322 Llangattock C.I.W. Primary School");
Expect(Titles.ForReorganisation("Succession", "Academy conversion",
    [oldSchool with { Urn = 102446, Name = "Rosedale College" }, newSchool with { Urn = 137077, Name = "Rosedale College" }]),
    "Successor: 137077 Rosedale College");
Expect(Titles.ForPair("succession", "Old school", "New school", enteredFrom: true), "Successor: New school");
Expect(Titles.ForPair("succession", "Old school", "New school", enteredTo: true), "Predecessor: Old school");
Expect(Titles.ForReorganisation("Merge", null, [oldSchool, newSchool with { Outcome = "Continued" }]),
    "Llangattock C.I.W. School merged into Llangattock C.I.W. Primary School");
Expect(Titles.ForReorganisation("Merge", null,
    [oldSchool with { Name = "Sedbergh Junior School" },
     newSchool with { Name = "Casterton", Outcome = "Continued" },
     newSchool with { Urn = 112451, Name = "Sedbergh School", Outcome = "Continued" }]),
    "Sedbergh Junior School merged into Casterton and Sedbergh School");
Expect(Titles.ForReorganisation("Amalgamation", null,
    [oldSchool with { Urn = 130546, Name = "Joseph Priestley College" }, newSchool with { Urn = 135771, Name = "Leeds City College", Outcome = "Continued" }]),
    "Joseph Priestley College amalgamated into Leeds City College");
Expect(Titles.ForReorganisation("Amalgamation", null, [oldSchool, newSchool]),
    "Llangattock C.I.W. Primary School formed");
Console.WriteLine($"PASS: {checkedCount} timeline language checks. Web app was not started.");
