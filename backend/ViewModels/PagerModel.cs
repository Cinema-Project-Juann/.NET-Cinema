namespace Cinema.Api.ViewModels;

// Server-side paging state rendered by Views/Shared/_Pager.cshtml.
public sealed class PagerModel
{
    public static readonly int[] PageSizes = [10, 20, 50];

    public int Page { get; init; } = 1;
    public int PageSize { get; init; } = 10;
    public long Total { get; init; }
    public int TotalPages => PageSize <= 0 ? 0 : (int)((Total + PageSize - 1) / PageSize);

    // Path + query string without page/page_size; _Pager appends them.
    public string BaseUrl { get; init; } = "";

    public static (int Page, int PageSize) Normalize(int? page, int? pageSize)
    {
        var size = pageSize is { } s && PageSizes.Contains(s) ? s : 10;
        return (page is > 0 ? page.Value : 1, size);
    }

    public string UrlFor(int page, int? pageSize = null)
    {
        var sep = BaseUrl.Contains('?') ? "&" : "?";
        return $"{BaseUrl}{sep}page={page}&page_size={pageSize ?? PageSize}";
    }
}
