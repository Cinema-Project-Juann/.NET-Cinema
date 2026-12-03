using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace Cinema.Api.Views;

// i18n helper: dictionaries generated from the Go frontend locales.
// Language comes from the `cp.lang` cookie (vi default) set by /account/lang.
public static class Lang
{
    // Small supplemental strings (CTA labels that have no standalone key in the Go locales).
    private static readonly Dictionary<string, string> ViExtra = new()
    {
        ["x.mergeCoupleCta"] = "Ghép ghế đôi",
        ["x.hallPanelHead"] = "Sơ đồ ghế",
        ["x.mergeNeedsTwo"] = "Chọn đúng 2 ghế liền kề cùng hàng để ghép",
        ["x.fromDate"] = "Ngày bắt đầu",
        ["x.toDate"] = "Ngày kết thúc",
        ["x.startTime"] = "Bắt đầu",
        ["x.endTime"] = "Kết thúc",
        ["x.datePlaceholder"] = "Chọn thời điểm",
        ["x.drawerClose"] = "Đóng",
        ["v.required"] = "Vui lòng nhập trường này",
        ["v.emailRequired"] = "Vui lòng nhập email",
        ["v.passwordRequired"] = "Vui lòng nhập mật khẩu",
        ["v.email"] = "Email không hợp lệ",
        ["v.password"] = "Mật khẩu phải từ 6 đến 72 ký tự",
        ["v.passwordMismatch"] = "Mật khẩu xác nhận không khớp",
        ["v.fullName"] = "Họ tên phải từ 2 đến 255 ký tự",
        ["v.max100"] = "Tối đa 100 ký tự",
        ["v.max255"] = "Tối đa 255 ký tự",
        ["v.max2000"] = "Tối đa 2000 ký tự",
        ["v.max5000"] = "Tối đa 5000 ký tự",
        ["v.duration"] = "Thời lượng phải từ 1 đến 600 phút",
        ["v.invalidOption"] = "Giá trị không hợp lệ",
        ["v.mediaUrl"] = "Phải là URL http(s) hoặc ảnh đã tải lên (/media/...)",
        ["v.formInvalid"] = "Vui lòng kiểm tra lại các trường được đánh dấu",
        ["x.lock"] = "Khóa",
        ["x.unlock"] = "Mở khóa",
        ["x.apply"] = "Áp dụng",
        ["x.movieSaved"] = "Đã lưu phim",
        ["x.movieDeleted"] = "Đã xóa phim",
        ["x.userCreated"] = "Đã tạo tài khoản",
        ["x.roleChanged"] = "Đã đổi vai trò",
        ["x.userLocked"] = "Đã khóa tài khoản",
        ["x.userUnlocked"] = "Đã mở khóa tài khoản",
    };
    private static readonly Dictionary<string, string> EnExtra = new()
    {
        ["x.mergeCoupleCta"] = "Merge seats",
        ["x.hallPanelHead"] = "Seat map",
        ["x.mergeNeedsTwo"] = "Select exactly 2 adjacent seats in the same row to merge",
        ["x.fromDate"] = "Start date",
        ["x.toDate"] = "End date",
        ["x.startTime"] = "Start time",
        ["x.endTime"] = "End time",
        ["x.datePlaceholder"] = "Select date",
        ["x.drawerClose"] = "Close",
        ["v.required"] = "This field is required",
        ["v.emailRequired"] = "Please enter an email",
        ["v.passwordRequired"] = "Please enter a password",
        ["v.email"] = "Invalid email address",
        ["v.password"] = "Password must be 6 to 72 characters",
        ["v.passwordMismatch"] = "Passwords do not match",
        ["v.fullName"] = "Full name must be 2 to 255 characters",
        ["v.max100"] = "At most 100 characters",
        ["v.max255"] = "At most 255 characters",
        ["v.max2000"] = "At most 2000 characters",
        ["v.max5000"] = "At most 5000 characters",
        ["v.duration"] = "Duration must be 1 to 600 minutes",
        ["v.invalidOption"] = "Invalid value",
        ["v.mediaUrl"] = "Must be an http(s) URL or an uploaded image (/media/...)",
        ["v.formInvalid"] = "Please check the highlighted fields",
        ["x.lock"] = "Lock",
        ["x.unlock"] = "Unlock",
        ["x.apply"] = "Apply",
        ["x.movieSaved"] = "Movie saved",
        ["x.movieDeleted"] = "Movie deleted",
        ["x.userCreated"] = "Account created",
        ["x.roleChanged"] = "Role changed",
        ["x.userLocked"] = "Account locked",
        ["x.userUnlocked"] = "Account unlocked",
    };

    public static string CurrentLang(ControllerContext ctx)
        => ctx.HttpContext.Request.Cookies["cp.lang"] == "en" ? "en" : "vi";

    public static string T(this IHtmlHelper html, string key)
    {
        var lang = html.ViewContext.HttpContext.Request.Cookies["cp.lang"] == "en" ? "en" : "vi";
        var dict = lang == "en" ? LangData.En : LangData.Vi;
        var extra = lang == "en" ? EnExtra : ViExtra;
        if (dict.TryGetValue(key, out var v)) return v;
        return extra.TryGetValue(key, out var x) ? x : key;
    }

    public static string T(this Microsoft.AspNetCore.Mvc.ViewFeatures.ViewDataDictionary _, string key, string lang)
        => (lang == "en" ? LangData.En : LangData.Vi).TryGetValue(key, out var v) ? v : key;

    // Dictionaries for the JS kit (window.CP_LANG), including the supplemental keys.
    public static Dictionary<string, string> ForJs(string lang)
    {
        var dict = new Dictionary<string, string>(lang == "en" ? LangData.En : LangData.Vi);
        foreach (var kv in lang == "en" ? EnExtra : ViExtra) dict[kv.Key] = kv.Value;
        return dict;
    }
}
