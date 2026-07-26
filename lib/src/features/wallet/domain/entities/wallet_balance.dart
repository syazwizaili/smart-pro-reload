class WalletBalance {
  const WalletBalance({
    required this.availableCents,
    required this.reloadCents,
    required this.currencyCode,
    required this.updatedAt,
  });

  final int availableCents;
  final int reloadCents;
  final String currencyCode;
  final DateTime updatedAt;

  WalletBalance copyWith({
    int? availableCents,
    int? reloadCents,
    String? currencyCode,
    DateTime? updatedAt,
  }) {
    return WalletBalance(
      availableCents: availableCents ?? this.availableCents,
      reloadCents: reloadCents ?? this.reloadCents,
      currencyCode: currencyCode ?? this.currencyCode,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
