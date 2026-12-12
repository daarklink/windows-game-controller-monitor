#ifndef RUNNER_NOTIFY_ICON_HOST_H_
#define RUNNER_NOTIFY_ICON_HOST_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>
#include <windows.h>

#include <memory>
#include <optional>
#include <string>
#include <vector>

// Notification area icons, driven from Dart over the
// "game_controller_monitor/notify_icons" channel
// (lib/app/tray/method_channel_notify_icon_host.dart).
//
// Dart sends the whole list of icons. Icon i always gets the id i + 1, so
// Windows remembers per slot whether the user pinned it to the taskbar.
// Clicks, the context menu and the window closing are handled here: they
// must run on the window thread and answer synchronously.
class NotifyIconHost {
 public:
  NotifyIconHost(HWND window, flutter::BinaryMessenger* messenger);
  ~NotifyIconHost();

  NotifyIconHost(const NotifyIconHost&) = delete;
  NotifyIconHost& operator=(const NotifyIconHost&) = delete;

  // Returns a result for the messages it consumes.
  std::optional<LRESULT> HandleMessage(UINT message, WPARAM wparam,
                                       LPARAM lparam);

 private:
  struct Icon {
    HICON handle;
    std::wstring tooltip;
  };

  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue>& call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
  flutter::EncodableValue Style() const;
  void SetIcons(const flutter::EncodableList& icons);
  HICON CreateIcon(const flutter::EncodableMap& icon) const;
  void Add(UINT index) const;
  void Modify(UINT index) const;
  void Remove(UINT index) const;
  void ShowContextMenu(int x, int y);

  HWND window_;
  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  std::vector<Icon> icons_;
  bool hide_on_close_ = false;
  const UINT taskbar_created_message_;
};

#endif  // RUNNER_NOTIFY_ICON_HOST_H_
