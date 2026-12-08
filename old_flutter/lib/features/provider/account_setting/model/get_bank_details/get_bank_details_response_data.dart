class GetBankDetailsResponseData {
  final String? bankName;
  final String? accountNumber;
  final String? bsbNumber;
  final String? accountHolderName;

  GetBankDetailsResponseData({
    this.bankName,
    this.accountNumber,
    this.bsbNumber,
    this.accountHolderName,
  });

  factory GetBankDetailsResponseData.fromJson(Map<String, dynamic> json) {
    return GetBankDetailsResponseData(
      bankName: json['bankName'],
      accountNumber: json['accountNumber'],
      bsbNumber: json['bsbNumber'],
      accountHolderName: json['accountHolderName'],
    );
  }

  Map<String, dynamic> toJson() => {
    'bankName': bankName,
    'accountNumber': accountNumber,
    'bsbNumber': bsbNumber,
    'accountHolderName': accountHolderName,
  };
}
