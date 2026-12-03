using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding;

namespace Cinema.Api.Common;

// Turns a failed [ApiController] model-state check (data annotations, missing
// required fields, malformed JSON) into the same envelope the services use:
// { code: 40001, message: "validation failed", reason: "validation_failed",
//   details: { snake_case_field: message } } so the React/Razor forms can map
// errors onto fields exactly as they do for service-level validation.
public static class ValidationResponse
{
    public static IActionResult Create(ActionContext ctx)
    {
        // A body that fails to parse also flags the action parameter itself
        // ("The r field is required.") - an internal name, not a field the client sent.
        var bodyParams = ctx.ActionDescriptor.Parameters
            .Where(p => p.BindingInfo?.BindingSource == BindingSource.Body)
            .Select(p => p.Name)
            .ToHashSet(StringComparer.OrdinalIgnoreCase);
        var details = ToDetails(ctx.ModelState, bodyParams);
        return new BadRequestObjectResult(new ApiBody<object>(
            ErrorCodes.Validation, "validation failed", null, "validation_failed", details));
    }

    public static Dictionary<string, string> ToDetails(ModelStateDictionary state,
        IReadOnlySet<string>? skipKeys = null)
    {
        var details = new Dictionary<string, string>();
        foreach (var (key, entry) in state)
        {
            var error = entry.Errors.FirstOrDefault();
            if (error is null) continue;
            if (skipKeys is not null && skipKeys.Contains(key) && state.Count > 1) continue;
            var field = FieldName(key);
            if (details.ContainsKey(field)) continue;
            // JSON reader errors ("$.seat_ids[0]") carry .NET type names; keep them generic.
            details[field] = key.StartsWith('$') || string.IsNullOrWhiteSpace(error.ErrorMessage)
                ? "invalid value"
                : error.ErrorMessage;
        }
        return details;
    }

    // "$.release_date" (JSON reader), "Title" (annotation) or "r.Title" -> "title".
    public static string FieldName(string key)
    {
        if (string.IsNullOrEmpty(key) || key == "$") return "body";
        var k = key.StartsWith("$.") ? key[2..] : key;
        var dot = k.LastIndexOf('.');
        if (dot >= 0) k = k[(dot + 1)..];
        var bracket = k.IndexOf('[');
        if (bracket > 0) k = k[..bracket];
        return k.Contains('_') ? k : SnakeCaseNamingPolicy.Instance.ConvertName(k);
    }
}
