#ifndef RUNNER_WINDOW_ACTIVATION_H_
#define RUNNER_WINDOW_ACTIVATION_H_

#include <windows.h>

// Brings the window back from the taskbar or the notification area.
inline void ActivateWindow(HWND window) {
  ::ShowWindow(window, ::IsIconic(window) ? SW_RESTORE : SW_SHOW);
  ::SetForegroundWindow(window);
}

#endif  // RUNNER_WINDOW_ACTIVATION_H_
