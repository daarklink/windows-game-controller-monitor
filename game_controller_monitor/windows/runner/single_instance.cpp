#include "single_instance.h"

#include <cwchar>
#include <functional>

namespace {

// Declared in win32_window.cpp.
constexpr wchar_t kRunnerWindowClass[] = L"FLUTTER_RUNNER_WIN32_WINDOW";

// Must match AppMutex in installer/GameControllerMonitor.iss.
constexpr wchar_t kInstallerMutex[] = L"GameControllerMonitorRunning";

std::wstring Lowercase(std::wstring text) {
  ::CharLowerBuffW(text.data(), static_cast<DWORD>(text.size()));
  return text;
}

std::wstring CurrentExecutable() {
  std::wstring path(MAX_PATH, L'\0');
  DWORD length;
  while ((length = ::GetModuleFileNameW(nullptr, path.data(),
                                        static_cast<DWORD>(path.size()))) ==
         path.size()) {
    path.resize(path.size() * 2);
  }
  path.resize(length);
  return Lowercase(path);
}

std::wstring ExecutableOf(DWORD process_id) {
  HANDLE process =
      ::OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, process_id);
  if (!process) {
    return L"";
  }
  std::wstring path(32768, L'\0');
  DWORD length = static_cast<DWORD>(path.size());
  const bool found =
      ::QueryFullProcessImageNameW(process, 0, path.data(), &length);
  ::CloseHandle(process);
  path.resize(found ? length : 0);
  return Lowercase(path);
}

struct Search {
  const std::wstring* executable;
  HWND window;
};

BOOL CALLBACK FindRunningWindow(HWND window, LPARAM lparam) {
  auto* search = reinterpret_cast<Search*>(lparam);
  wchar_t class_name[64];
  if (!::GetClassNameW(window, class_name, 64) ||
      wcscmp(class_name, kRunnerWindowClass) != 0) {
    return TRUE;
  }
  DWORD process_id = 0;
  ::GetWindowThreadProcessId(window, &process_id);
  if (process_id == ::GetCurrentProcessId() ||
      ExecutableOf(process_id) != *search->executable) {
    return TRUE;
  }
  search->window = window;
  return FALSE;
}

}  // namespace

SingleInstance::SingleInstance() : executable_(CurrentExecutable()) {
  wchar_t name[64];
  swprintf_s(name, L"Local\\GameControllerMonitor-%016zx",
             std::hash<std::wstring>{}(executable_));
  instance_mutex_ = ::CreateMutexW(nullptr, FALSE, name);
  is_first_ = ::GetLastError() != ERROR_ALREADY_EXISTS;
  installer_mutex_ = ::CreateMutexW(nullptr, FALSE, kInstallerMutex);
}

SingleInstance::~SingleInstance() {
  if (instance_mutex_) {
    ::CloseHandle(instance_mutex_);
  }
  if (installer_mutex_) {
    ::CloseHandle(installer_mutex_);
  }
}

void SingleInstance::ActivateRunningInstance() const {
  Search search{&executable_, nullptr};
  ::EnumWindows(FindRunningWindow, reinterpret_cast<LPARAM>(&search));
  if (!search.window) {
    return;
  }
  // This process was just launched by the user, so it may hand the
  // foreground over to the running one.
  DWORD process_id = 0;
  ::GetWindowThreadProcessId(search.window, &process_id);
  ::AllowSetForegroundWindow(process_id);
  ::PostMessageW(search.window, ActivateMessage(), 0, 0);
}

UINT SingleInstance::ActivateMessage() {
  static const UINT message =
      ::RegisterWindowMessageW(L"GameControllerMonitor.Activate");
  return message;
}
