class DailyUsage {
  final String day; // 'YYYY-MM-DD'
  final int? mobileRx;
  final int? mobileTx;
  final int? wifiRx;
  final int? wifiTx;
  final int updatedAt; // epoch ms

  const DailyUsage({
    required this.day,
    required this.mobileRx,
    required this.mobileTx,
    required this.wifiRx,
    required this.wifiTx,
    required this.updatedAt,
  });

  int? get mobileTotal => mobileRx == null || mobileTx == null ? null : mobileRx! + mobileTx!;
  int? get wifiTotal => wifiRx == null || wifiTx == null ? null : wifiRx! + wifiTx!;

  factory DailyUsage.fromMap(Map<String, dynamic> map) {
    return DailyUsage(
      day: map['day'] as String,
      mobileRx: map['mobile_rx'] as int?,
      mobileTx: map['mobile_tx'] as int?,
      wifiRx: map['wifi_rx'] as int?,
      wifiTx: map['wifi_tx'] as int?,
      updatedAt: map['updated_at'] as int,
    );
  }
}
