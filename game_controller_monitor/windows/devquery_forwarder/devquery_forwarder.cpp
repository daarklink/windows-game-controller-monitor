// DevCreateObjectQuery pins the module that contains its result callback, and
// fails with ERROR_MOD_NOT_FOUND when the callback lives outside any module,
// which is the case of Dart FFI trampolines (NativeCallable). This forwarder
// lives in a real DLL and relays every call to the Dart callback given as the
// query context. All the device query logic stays on the Dart side.

#include <windows.h>

using DevQueryResultCallback = void(WINAPI*)(void* query, void* context,
                                             const void* action_data);

extern "C" __declspec(dllexport) void WINAPI
ForwardDevQueryResult(void* query, void* context, const void* action_data) {
  reinterpret_cast<DevQueryResultCallback>(context)(query, nullptr,
                                                    action_data);
}
