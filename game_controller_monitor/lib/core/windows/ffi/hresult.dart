/// `RPC_E_CHANGED_MODE`: COM is already initialised on this thread with
/// another apartment model, which is fine for agile WinRT objects.
const int rpcEChangedMode = -0x7FFEFEFA;

bool succeeded(int hresult) => hresult >= 0;

/// `HRESULT_FROM_WIN32`, for the APIs returning a Win32 error code.
int hresultFromWin32(int error) =>
    error <= 0 ? error : (0x80070000 | (error & 0xFFFF)) - 0x100000000;

void checkHResult(int hresult, String operation) {
  if (!succeeded(hresult)) throw WindowsApiException(operation, hresult);
}

class WindowsApiException implements Exception {
  const WindowsApiException(this.operation, this.hresult);

  final String operation;
  final int hresult;

  @override
  String toString() {
    final code = (hresult & 0xFFFFFFFF).toRadixString(16).padLeft(8, '0');
    return 'WindowsApiException: $operation failed (HRESULT 0x$code)';
  }
}
