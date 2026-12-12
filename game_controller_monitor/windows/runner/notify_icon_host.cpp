#include "notify_icon_host.h"

#include <flutter/standard_method_codec.h>
#include <shellapi.h>
#include <windowsx.h>

#include <cwchar>

#include "window_activation.h"

namespace {

constexpr UINT kCallbackMessage = WM_APP + 1;
constexpr UINT kOpenCommand = 1;
constexpr UINT kQuitCommand = 2;

std::wstring Utf16FromUtf8(const std::string& text) {
  if (text.empty()) {
    return L"";
  }
  const int length = ::MultiByteToWideChar(
      CP_UTF8, 0, text.data(), static_cast<int>(text.size()), nullptr, 0);
  std::wstring result(length, L'\0');
  ::MultiByteToWideChar(CP_UTF8, 0, text.data(), static_cast<int>(text.size()),
                        result.data(), length);
  return result;
}

template <typename T>
const T* Field(const flutter::EncodableMap& map, const char* key) {
  const auto entry = map.find(flutter::EncodableValue(key));
  return entry == map.end() ? nullptr : std::get_if<T>(&entry->second);
}

int SmallIconSize() {
  return ::GetSystemMetricsForDpi(SM_CXSMICON, ::GetDpiForSystem());
}

bool TaskbarUsesLightTheme() {
  DWORD value = 0;
  DWORD size = sizeof(value);
  const LSTATUS status = ::RegGetValueW(
      HKEY_CURRENT_USER,
      L"Software\\Microsoft\\Windows\\CurrentVersion\\Themes\\Personalize",
      L"SystemUsesLightTheme", RRF_RT_REG_DWORD, nullptr, &value, &size);
  return status == ERROR_SUCCESS && value != 0;
}

// |rgba| holds straight (not premultiplied) RGBA pixels, row by row from the
// top: what Dart's ImageByteFormat.rawStraightRgba produces.
HICON IconFromRgba(const std::vector<uint8_t>& rgba, int width, int height) {
  if (width <= 0 || height <= 0 ||
      rgba.size() != static_cast<size_t>(width) * height * 4) {
    return nullptr;
  }
  BITMAPV5HEADER header{};
  header.bV5Size = sizeof(header);
  header.bV5Width = width;
  header.bV5Height = -height;  // Top-down rows.
  header.bV5Planes = 1;
  header.bV5BitCount = 32;
  header.bV5Compression = BI_BITFIELDS;
  header.bV5RedMask = 0x00FF0000;
  header.bV5GreenMask = 0x0000FF00;
  header.bV5BlueMask = 0x000000FF;
  header.bV5AlphaMask = 0xFF000000;

  void* bits = nullptr;
  HDC screen = ::GetDC(nullptr);
  HBITMAP color =
      ::CreateDIBSection(screen, reinterpret_cast<BITMAPINFO*>(&header),
                         DIB_RGB_COLORS, &bits, nullptr, 0);
  ::ReleaseDC(nullptr, screen);
  if (!color) {
    return nullptr;
  }
  auto* pixels = static_cast<uint8_t*>(bits);
  for (size_t i = 0; i < rgba.size(); i += 4) {
    pixels[i] = rgba[i + 2];      // B
    pixels[i + 1] = rgba[i + 1];  // G
    pixels[i + 2] = rgba[i];      // R
    pixels[i + 3] = rgba[i + 3];  // A
  }
  // Unused with an alpha channel, but required, and must be blank.
  const std::vector<uint8_t> mask_bits(((width + 15) / 16) * 2 * height, 0);
  HBITMAP mask = ::CreateBitmap(width, height, 1, 1, mask_bits.data());

  ICONINFO info{TRUE, 0, 0, mask, color};
  HICON icon = ::CreateIconIndirect(&info);
  ::DeleteObject(mask);
  ::DeleteObject(color);
  return icon;
}

}  // namespace

NotifyIconHost::NotifyIconHost(HWND window,
                               flutter::BinaryMessenger* messenger)
    : window_(window),
      channel_(std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          messenger, "game_controller_monitor/notify_icons",
          &flutter::StandardMethodCodec::GetInstance())),
      taskbar_created_message_(::RegisterWindowMessageW(L"TaskbarCreated")) {
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    HandleMethodCall(call, std::move(result));
  });
}

NotifyIconHost::~NotifyIconHost() {
  channel_->SetMethodCallHandler(nullptr);
  for (UINT index = 0; index < icons_.size(); ++index) {
    Remove(index);
    ::DestroyIcon(icons_[index].handle);
  }
}

std::optional<LRESULT> NotifyIconHost::HandleMessage(UINT message,
                                                     WPARAM wparam,
                                                     LPARAM lparam) {
  if (message == kCallbackMessage) {
    switch (LOWORD(lparam)) {
      case NIN_SELECT:
      case NIN_KEYSELECT:
        ActivateWindow(window_);
        break;
      case WM_CONTEXTMENU:
        ShowContextMenu(GET_X_LPARAM(wparam), GET_Y_LPARAM(wparam));
        break;
    }
    return 0;
  }
  if (message == taskbar_created_message_) {
    // Explorer restarted, or was not ready yet when the session opened.
    for (UINT index = 0; index < icons_.size(); ++index) {
      Add(index);
    }
    return std::nullopt;
  }
  switch (message) {
    case WM_CLOSE:
      if (hide_on_close_) {
        ::ShowWindow(window_, SW_HIDE);
        return 0;
      }
      break;
    case WM_SETTINGCHANGE:
      if (lparam && wcscmp(reinterpret_cast<const wchar_t*>(lparam),
                           L"ImmersiveColorSet") == 0) {
        channel_->InvokeMethod("styleChanged", nullptr);
      }
      break;
    case WM_DPICHANGED:
      channel_->InvokeMethod("styleChanged", nullptr);
      break;
  }
  return std::nullopt;
}

void NotifyIconHost::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue>& call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  const std::string& method = call.method_name();
  if (method == "style") {
    result->Success(Style());
  } else if (method == "setIcons") {
    const auto* icons = std::get_if<flutter::EncodableList>(call.arguments());
    if (!icons) {
      result->Error("bad_arguments", "setIcons expects a list");
      return;
    }
    SetIcons(*icons);
    result->Success();
  } else if (method == "setHideOnClose") {
    const auto* hide = std::get_if<bool>(call.arguments());
    hide_on_close_ = hide && *hide;
    result->Success();
  } else {
    result->NotImplemented();
  }
}

flutter::EncodableValue NotifyIconHost::Style() const {
  return flutter::EncodableValue(flutter::EncodableMap{
      {flutter::EncodableValue("size"), flutter::EncodableValue(SmallIconSize())},
      {flutter::EncodableValue("lightTaskbar"),
       flutter::EncodableValue(TaskbarUsesLightTheme())},
  });
}

void NotifyIconHost::SetIcons(const flutter::EncodableList& icons) {
  for (UINT index = 0; index < icons.size(); ++index) {
    const auto* fields = std::get_if<flutter::EncodableMap>(&icons[index]);
    const auto* tooltip = fields ? Field<std::string>(*fields, "tooltip") : nullptr;
    HICON handle = fields ? CreateIcon(*fields) : nullptr;
    if (!handle) {
      continue;
    }
    Icon icon{handle, tooltip ? Utf16FromUtf8(*tooltip) : L""};
    if (index < icons_.size()) {
      HICON previous = icons_[index].handle;
      icons_[index] = icon;
      Modify(index);
      ::DestroyIcon(previous);  // The shell keeps its own copy.
    } else {
      icons_.push_back(icon);
      Add(index);
    }
  }
  while (icons_.size() > icons.size()) {
    const UINT index = static_cast<UINT>(icons_.size() - 1);
    Remove(index);
    ::DestroyIcon(icons_[index].handle);
    icons_.pop_back();
  }
}

HICON NotifyIconHost::CreateIcon(const flutter::EncodableMap& icon) const {
  if (const auto* path = Field<std::string>(icon, "iconPath")) {
    const int size = SmallIconSize();
    return static_cast<HICON>(::LoadImageW(nullptr, Utf16FromUtf8(*path).c_str(),
                                           IMAGE_ICON, size, size,
                                           LR_LOADFROMFILE));
  }
  const auto* rgba = Field<std::vector<uint8_t>>(icon, "rgba");
  const auto* width = Field<int32_t>(icon, "width");
  const auto* height = Field<int32_t>(icon, "height");
  return rgba && width && height ? IconFromRgba(*rgba, *width, *height)
                                 : nullptr;
}

void NotifyIconHost::Add(UINT index) const {
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = index + 1;
  data.uFlags = NIF_MESSAGE | NIF_ICON | NIF_TIP | NIF_SHOWTIP;
  data.uCallbackMessage = kCallbackMessage;
  data.hIcon = icons_[index].handle;
  wcsncpy_s(data.szTip, icons_[index].tooltip.c_str(), _TRUNCATE);
  // Fails while Explorer is not ready: TaskbarCreated will add it again.
  if (::Shell_NotifyIconW(NIM_ADD, &data)) {
    data.uVersion = NOTIFYICON_VERSION_4;
    ::Shell_NotifyIconW(NIM_SETVERSION, &data);
  }
}

void NotifyIconHost::Modify(UINT index) const {
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = index + 1;
  data.uFlags = NIF_ICON | NIF_TIP | NIF_SHOWTIP;
  data.hIcon = icons_[index].handle;
  wcsncpy_s(data.szTip, icons_[index].tooltip.c_str(), _TRUNCATE);
  if (!::Shell_NotifyIconW(NIM_MODIFY, &data)) {
    Add(index);
  }
}

void NotifyIconHost::Remove(UINT index) const {
  NOTIFYICONDATAW data{};
  data.cbSize = sizeof(data);
  data.hWnd = window_;
  data.uID = index + 1;
  ::Shell_NotifyIconW(NIM_DELETE, &data);
}

void NotifyIconHost::ShowContextMenu(int x, int y) {
  HMENU menu = ::CreatePopupMenu();
  ::AppendMenuW(menu, MF_STRING, kOpenCommand, L"Ouvrir Game Controller Monitor");
  ::AppendMenuW(menu, MF_SEPARATOR, 0, nullptr);
  ::AppendMenuW(menu, MF_STRING, kQuitCommand, L"Quitter");
  ::SetMenuDefaultItem(menu, kOpenCommand, FALSE);

  // Without the foreground, the menu would not close on an outside click.
  ::SetForegroundWindow(window_);
  const UINT alignment = ::GetSystemMetrics(SM_MENUDROPALIGNMENT)
                             ? TPM_RIGHTALIGN
                             : TPM_LEFTALIGN;
  const UINT command = ::TrackPopupMenuEx(
      menu, TPM_RETURNCMD | TPM_NONOTIFY | TPM_RIGHTBUTTON | alignment, x, y,
      window_, nullptr);
  ::PostMessageW(window_, WM_NULL, 0, 0);
  ::DestroyMenu(menu);

  if (command == kOpenCommand) {
    ActivateWindow(window_);
  } else if (command == kQuitCommand) {
    // Posted: closing destroys this host, which must not happen while one
    // of its methods is running.
    hide_on_close_ = false;
    ::PostMessageW(window_, WM_CLOSE, 0, 0);
  }
}
