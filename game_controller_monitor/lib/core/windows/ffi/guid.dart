import 'dart:ffi';

/// Native layout of a Win32 `GUID`.
final class Guid extends Struct {
  @Uint32()
  external int data1;

  @Uint16()
  external int data2;

  @Uint16()
  external int data3;

  @Array(8)
  external Array<Uint8> data4;

  /// Fills this GUID from its canonical form, braces optional:
  /// `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.
  void setFrom(String canonical) {
    final hex = canonical.replaceAll(RegExp(r'[{}\-]'), '');
    if (hex.length != 32) {
      throw FormatException('Invalid GUID', canonical);
    }
    int part(int start, int end) =>
        int.parse(hex.substring(start, end), radix: 16);

    data1 = part(0, 8);
    data2 = part(8, 12);
    data3 = part(12, 16);
    for (var i = 0; i < 8; i++) {
      data4[i] = part(16 + i * 2, 18 + i * 2);
    }
  }

  /// Lowercase canonical form, without braces.
  String toCanonicalString() {
    String hex(int value, int width) =>
        value.toRadixString(16).padLeft(width, '0');
    final tail = [for (var i = 0; i < 8; i++) hex(data4[i], 2)].join();
    return '${hex(data1, 8)}-${hex(data2, 4)}-${hex(data3, 4)}-'
        '${tail.substring(0, 4)}-${tail.substring(4)}';
  }
}

extension GuidAllocation on Allocator {
  Pointer<Guid> guid(String canonical) =>
      (this<Guid>()..ref.setFrom(canonical));
}
