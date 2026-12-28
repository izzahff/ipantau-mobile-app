/// Text on the bell badge: nothing when all are read, "9+" when many.
String badgeNotifikasi(int n) {
  if (n <= 0) return '';
  return n > 9 ? '9+' : '$n';
}

/// Notifications that have no read time yet.
int bilBelumBaca(List<Map<String, dynamic>> senarai) => senarai.where((e) => e['dibaca_pada'] == null).length;
