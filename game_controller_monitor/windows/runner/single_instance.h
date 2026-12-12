#ifndef RUNNER_SINGLE_INSTANCE_H_
#define RUNNER_SINGLE_INSTANCE_H_

#include <windows.h>

#include <string>

// One running instance per executable. Launching the app again brings the
// running window back, even when it is hidden in the notification area.
//
// Keyed on the executable path, so that a development build and the
// installed app can run side by side.
class SingleInstance {
 public:
  SingleInstance();
  ~SingleInstance();

  SingleInstance(const SingleInstance&) = delete;
  SingleInstance& operator=(const SingleInstance&) = delete;

  bool IsFirst() const { return is_first_; }

  // Asks the running instance to show its window.
  void ActivateRunningInstance() const;

  // Posted to the running window by ActivateRunningInstance.
  static UINT ActivateMessage();

 private:
  std::wstring executable_;
  HANDLE instance_mutex_ = nullptr;
  // Fixed name, checked by the installer (AppMutex) before an update.
  HANDLE installer_mutex_ = nullptr;
  bool is_first_ = true;
};

#endif  // RUNNER_SINGLE_INSTANCE_H_
