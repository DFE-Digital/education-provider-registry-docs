using EprModelValidation.Data;
using EprModelValidation.Records;
using EprModelValidation.Search;
using Npgsql;

// EPR model validation app: tests the new model against the prototype's search,
// filters and record pages. It queries the Read Projection directly, with the
// education-provider-registry-web front end (GOV.UK Frontend, DfE Frontend and MoJ Frontend).
//
//   dotnet run                 start the web app
//   dotnet run -- --benchmark  time representative searches against the database
var builder = WebApplication.CreateBuilder(new WebApplicationOptions
{
    Args = args,
    ContentRootPath = AppContext.BaseDirectory,
    WebRootPath = Path.Combine(AppContext.BaseDirectory, "wwwroot"),
});

var connectionString = builder.Configuration.GetConnectionString("Registry")
    ?? throw new InvalidOperationException("ConnectionStrings:Registry is not set.");

builder.Services.AddSingleton(NpgsqlDataSource.Create(connectionString));
builder.Services.AddSingleton<RegistryDatabase>();
builder.Services.AddSingleton<LoadedProviders>();
builder.Services.AddSingleton<RecordService>();
builder.Services.AddControllersWithViews();

var app = builder.Build();

if (args.Contains("--benchmark"))
{
    return await Benchmark.RunAsync(app.Services.GetRequiredService<RegistryDatabase>(), args);
}

app.UseExceptionHandler("/error");
app.UseStatusCodePagesWithReExecute("/not-found");
app.UseStaticFiles();
app.UseRouting();
app.MapControllers();
app.Run();
return 0;
