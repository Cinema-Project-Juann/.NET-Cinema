using System.Collections;
using System.Text.Json;
using Cinema.Api.Common;
using Cinema.Api.Data;
using Cinema.Api.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.EntityFrameworkCore;

namespace Cinema.Api.Controllers.Api;

// Realtime seat map (Go F11): short-lived token over JWT, stream without JWT.
public sealed class SseController : ApiController
{
    private static readonly JsonSerializerOptions Json = new() { PropertyNamingPolicy = SnakeCaseNamingPolicy.Instance };
    private readonly SseHub _hub;
    private readonly CinemaDbContext _db;
    public SseController(SseHub hub, CinemaDbContext db) { _hub = hub; _db = db; }

    [HttpGet("/api/v1/events/token")]
    [Authorize]
    [EnableRateLimiting("public")]
    public IActionResult Token([FromQuery] string show_id)
    {
        if (!Guid.TryParse(show_id, out _))
            throw ApiException.BadRequest("bad show_id", "bad_show");
        var t = _hub.IssueToken(show_id);
        return OkData(new
        {
            token = t,
            expires_in = (int)SseHub.TokenTtl.TotalSeconds,
            stream_url = $"/api/v1/events/shows/{show_id}?token={t}",
        });
    }

    [HttpGet("/api/v1/events/shows/{id}")]
    [AllowAnonymous]
    public async Task Stream(string id, [FromQuery] string token, CancellationToken ct)
    {
        if (!_hub.CheckToken(token, id))
        {
            Response.StatusCode = 401;
            await Response.WriteAsync("""{"code":40100,"message":"unauthorized"}""", ct);
            return;
        }
        Response.Headers.ContentType = "text/event-stream";
        Response.Headers.CacheControl = "no-cache";
        Response.Headers["X-Accel-Buffering"] = "no";
        var hallId = Guid.TryParse(id, out var showGuid)
            ? await _db.Showtimes.Where(x => x.Id == showGuid).Select(x => (Guid?)x.HallId).FirstOrDefaultAsync(ct)
            : null;
        var (subId, reader) = _hub.Subscribe(id);
        using var timeout = new CancellationTokenSource(TimeSpan.FromMinutes(30));
        using var linked = CancellationTokenSource.CreateLinkedTokenSource(ct, timeout.Token, HttpContext.RequestAborted);
        try
        {
            // Same frames as the Go service: "connected" first, then "seats" batches of {id, status}.
            await Response.WriteAsync("retry: 3000\n\n", linked.Token);
            await WriteEvent("connected", new { showtime_id = id, hall_id = hallId }, linked.Token);
            await Response.Body.FlushAsync(linked.Token);
            using var ping = new PeriodicTimer(TimeSpan.FromSeconds(15));
            var tickTask = ping.WaitForNextTickAsync(linked.Token).AsTask();
            while (!linked.Token.IsCancellationRequested)
            {
                var readTask = reader.WaitToReadAsync(linked.Token).AsTask();
                var done = await Task.WhenAny(readTask, tickTask);
                if (done == tickTask)
                {
                    await tickTask; // observe (throws on cancel)
                    tickTask = ping.WaitForNextTickAsync(linked.Token).AsTask();
                    await Response.WriteAsync(": ping\n\n", linked.Token);
                }
                else
                {
                    // Coalesce what is queued; the last status of a seat wins.
                    var batch = new Dictionary<string, string>();
                    while (reader.TryRead(out var ev))
                        foreach (var seatId in (IEnumerable)ev.Data)
                            batch[seatId!.ToString()!] = ev.Type;
                    if (batch.Count > 0)
                        await WriteEvent("seats", new
                        {
                            showtime_id = id,
                            hall_id = hallId,
                            seats = batch.Select(x => new { id = x.Key, status = x.Value }),
                        }, linked.Token);
                }
                await Response.Body.FlushAsync(linked.Token);
            }
        }
        catch (OperationCanceledException) { }
        finally { _hub.Unsubscribe(id, subId); }
    }

    private Task WriteEvent(string name, object data, CancellationToken ct)
        => Response.WriteAsync($"event: {name}\ndata: {JsonSerializer.Serialize(data, Json)}\n\n", ct);
}
