using Npgsql;
using ReorganisationTimeline;

// Reorganisation and group lookup prototype.
//   GET /                      the home page
//   GET /reorganisations.html  the reorganisation timeline
//   GET /groups.html           the group lookup page
//   GET /api/timeline?urn=...  reorganisations for that URN, optionally with connected ones
//   GET /api/group?uid=...     group details and member education providers

// Read appsettings.json and wwwroot from next to the program, wherever it is started from.
var builder = WebApplication.CreateBuilder(new WebApplicationOptions
{
    Args = args,
    ContentRootPath = AppContext.BaseDirectory,
    WebRootPath = Path.Combine(AppContext.BaseDirectory, "wwwroot"),
});

var connectionString = builder.Configuration.GetConnectionString("Registry")
    ?? throw new InvalidOperationException("ConnectionStrings:Registry is not set.");
using var sourceReader = File.OpenText(Path.Combine(AppContext.BaseDirectory, "data", "provider-links.csv"));
var dataSource = NpgsqlDataSource.Create(connectionString);
builder.Services.AddSingleton(dataSource);
builder.Services.AddSingleton(new TimelineStore(dataSource, new SourceLinks(sourceReader)));
builder.Services.AddSingleton<GroupStore>();

var app = builder.Build();
app.UseDefaultFiles();
app.UseStaticFiles();

app.MapGet("/api/timeline", async (string? urn, bool? connected, TimelineStore store, ILogger<TimelineStore> log, CancellationToken ct) =>
{
    if (!int.TryParse(urn, out var value) || value < 1 || value > 999999)
    {
        return Results.BadRequest(new { error = "Enter a URN between 1 and 999999." });
    }
    try
    {
        return Results.Ok(await store.LoadAsync(value, connected ?? true, ct));
    }
    catch (MissingSchemaException e)
    {
        return Results.Json(new { error = e.Message }, statusCode: StatusCodes.Status503ServiceUnavailable);
    }
    catch (NpgsqlException e)
    {
        log.LogError(e, "Database read failed for URN {Urn}", value);
        return Results.Json(new { error = "Could not read the database. " + e.Message },
            statusCode: StatusCodes.Status503ServiceUnavailable);
    }
});

app.MapGet("/api/group", async (string? uid, GroupStore store, ILogger<GroupStore> log, CancellationToken ct) =>
{
    if (!GroupStore.IsValidUid(uid))
    {
        return Results.BadRequest(new { error = "Enter a numeric group UID of up to 20 digits." });
    }
    try
    {
        return Results.Ok(await store.LoadAsync(uid!, ct));
    }
    catch (MissingSchemaException e)
    {
        return Results.Json(new { error = e.Message }, statusCode: StatusCodes.Status503ServiceUnavailable);
    }
    catch (NpgsqlException e)
    {
        log.LogError(e, "Database read failed for group UID {GroupUid}", uid);
        return Results.Json(new { error = "Could not read the database. " + e.Message },
            statusCode: StatusCodes.Status503ServiceUnavailable);
    }
});

app.Run();
