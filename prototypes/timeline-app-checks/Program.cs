using ReorganisationTimeline;
using Npgsql;

// Exercises production title and lifecycle-warning logic. Does not start the web app.
var oldSchool = new ItemParticipant(400558, "Llangattock C.I.W. School", "Closed", [], "from", true);
var newSchool = new ItemParticipant(402322, "Llangattock C.I.W. Primary School", "Opened", [], "to", false);
var checkedCount = 0;
void Expect(string actual, string expected)
{
    if (actual != expected) throw new InvalidOperationException($"Expected '{expected}', got '{actual}'.");
    checkedCount++;
}

Expect(GroupStore.IsValidUid("16336").ToString(), "True");
Expect(GroupStore.IsValidUid("00016336").ToString(), "True");
Expect(GroupStore.IsValidUid("").ToString(), "False");
Expect(GroupStore.IsValidUid("16 336").ToString(), "False");
Expect(GroupStore.IsValidUid(new string('1', 21)).ToString(), "False");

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
Expect(Titles.ForReorganisation("Split", null,
    [oldSchool with {Name="NCEA Duke's Secondary School",Outcome="Continued"},
     newSchool with {Name="NCEA Bishop's Primary School"},
     newSchool with {Urn=145957,Name="NCEA Castle School"}]),
    "Split from NCEA Duke's Secondary School to NCEA Bishop's Primary School and NCEA Castle School");
Expect(Titles.ForReorganisation("Succession",null,[oldSchool with {Outcome="Continued",Status="Open"},newSchool with {Outcome="Continued",Status="Open"}]),
    "Successor: 402322 Llangattock C.I.W. Primary School");
Expect(Titles.ForReorganisation("Spin-out",null,
    [oldSchool with {Urn=135886,Name="NCEA Duke's Secondary School",Outcome="Continued",Status="Open"},
     newSchool with {Urn=145957,Name="NCEA Castle School",Status="Open"}]),"NCEA Castle School spun out");
Expect(TimelineStore.LifecycleWarnings(
    [oldSchool with {Outcome="Continued",Status="Open"},newSchool with {Status="Open"}],
    [new("succession",oldSchool.Urn,newSchool.Urn)]).Count.ToString(),"0");
Expect(TimelineStore.LifecycleWarnings(
    [oldSchool with {Urn=135886,Name="NCEA Duke's Secondary School",Outcome="Continued",Status="Open"},
     newSchool with {Urn=145957,Name="NCEA Castle School",Status="Open"}],
    [new("transfer",135886,145957)]).Count.ToString(),"0");
Expect(TimelineStore.LifecycleWarnings(
    [oldSchool with {Status="Open"},newSchool with {Status="Open"}],
    [new("succession",oldSchool.Urn,newSchool.Urn)]).Count.ToString(),"1");
Expect(TimelineStore.LifecycleWarnings(
    [oldSchool with {Status="Closed"},newSchool with {Status="Open"}],
    [new("succession",oldSchool.Urn,newSchool.Urn)]).Count.ToString(),"0");
using var extract = File.OpenText(Path.Combine(AppContext.BaseDirectory, "data", "establishment-links.csv"));
var sourceLinks = new SourceLinks(extract);
ItemParticipant[] sedbergh = [
    new(121739,"Sedbergh Junior School","Closed",[],"from",false),
    new(112445,"Casterton, Sedbergh Preparatory School","Continued",["Age range changed"],"to",true),
    new(112451,"Sedbergh School","Continued",["Capacity increased"],"to",false)];
var castertonLinks = sourceLinks.ForParticipants(sedbergh,112445);
Expect(castertonLinks.Count.ToString(),"2");
Expect(castertonLinks.Single(l=>l.ToUrn==112451).Label,"Merged - expansion of school capacity");
Expect(castertonLinks.Single(l=>l.ToUrn==112451).LinkDate!.Value.ToString("yyyy-MM-dd"),"2013-09-20");
Expect(sourceLinks.ForParticipants(sedbergh,112451).Single(l=>l.ToUrn==112445).Label,"Merged - change in age range");
Expect(sourceLinks.ForParticipants(sedbergh,999999).Count.ToString(),"6");
Expect(sourceLinks.ForParticipants([sedbergh[1]],112445).Count.ToString(),"0");

if (args.Contains("--verify-sedbergh"))
{
    await using var db = NpgsqlDataSource.Create("Host=127.0.0.1;Port=5432;Database=read_projection;Username=postgres;Options=-c default_transaction_read_only=on");
    var store = new TimelineStore(db,sourceLinks);
    foreach(var urn in new[]{112445,112451})
    {
        var direct = await store.LoadAsync(urn,false,CancellationToken.None);
        Expect(direct.Items.Count.ToString(),"1");
        var merger = direct.Items.Single();
        Expect(merger.Pattern!,"Merge");
        Expect(merger.Participants.Count.ToString(),"3");
        Expect(merger.Pairs.Count.ToString(),"2");
        Expect(merger.Pairs.All(p=>p.Kind=="succession").ToString(),"True");
        Expect(merger.Participants.Single(p=>p.Urn==112451).Effects.Single(),"Capacity increased");
        Expect(merger.Participants.Single(p=>p.Urn==112445).Effects.Single(),"Age range changed");
        Expect(merger.SourceLinks!.Single(l=>l.ToUrn==(urn==112445?112451:112445)).Label,
            urn==112445?"Merged - expansion of school capacity":"Merged - change in age range");
        var connected = await store.LoadAsync(urn,true,CancellationToken.None);
        var sameMerger = connected.Items.Single(i=>i.Key==merger.Key);
        Expect(sameMerger.Title,merger.Title);
        Expect(sameMerger.Participants.Count.ToString(),"3");
    }
    var poplar = (await store.LoadAsync(131441,false,CancellationToken.None)).Items.Single();
    Expect(poplar.Date!.Value.ToString("yyyy-MM-dd"),"2014-10-01");
    Expect(poplar.DateSource!,"closure");
    var expansion = poplar.SourceLinks!.Single(l=>l.ToUrn==133660);
    Expect(expansion.Label,"Expansion");
    Expect(expansion.LinkDate!.Value.ToString("yyyy-MM-dd"),"2014-10-21");
    var ncea = await store.LoadAsync(135886,false,CancellationToken.None);
    Expect(ncea.Items.Count.ToString(),"2");
    Expect(ncea.Items.Count(i=>i.Pattern=="Spin-out").ToString(),"0");
    var split = ncea.Items.Single(i=>i.Pattern=="Split");
    Expect(split.Participants.Count.ToString(),"3");
    Expect(split.Participants.Single(p=>p.Urn==135886).Outcome,"Continued");
    Expect(split.Participants.Count(p=>p.Outcome=="Opened").ToString(),"2");
    Expect(split.Pairs.Count.ToString(),"2");
    Expect(split.Pairs.All(p=>p.Kind=="succession").ToString(),"True");
    Expect(split.SourceLinks!.Count(l=>l.Label=="Successor - Split School").ToString(),"2");
    Expect(split.Title,"Split from NCEA Duke's Secondary School to NCEA Bishop's Primary School and NCEA Castle School");
}

var groupArgument = args.FirstOrDefault(a => a.StartsWith("--verify-group=", StringComparison.Ordinal));
if (groupArgument is not null)
{
    var uid = groupArgument["--verify-group=".Length..];
    if (!GroupStore.IsValidUid(uid)) throw new ArgumentException("Supply a numeric group UID after --verify-group=.");
    await using var db = NpgsqlDataSource.Create("Host=127.0.0.1;Port=5432;Database=read_projection;Username=postgres;Options=-c default_transaction_read_only=on");
    var group = await new GroupStore(db).LoadAsync(uid, CancellationToken.None);
    if (!group.Found || group.Group is null)
        throw new InvalidOperationException($"Group UID {uid} was not found in read_projection.");
    Expect(group.Group.Uid, uid);
    if (group.Establishments.Count == 0)
        throw new InvalidOperationException($"Group UID {uid} has no establishment members in read_projection.");
    Console.WriteLine($"PASS: group UID {uid} returned {group.Establishments.Count} establishments.");
}

Console.WriteLine($"PASS: {checkedCount} prototype language, lifecycle, source-link and group UID checks. Web app was not started.");
