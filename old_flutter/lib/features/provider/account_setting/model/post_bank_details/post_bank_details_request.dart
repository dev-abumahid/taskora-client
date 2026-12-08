class PostBankDetailsRequest {
  final String bankName;
  final String accountNumber;
  final String bsbNumber;
  final String accountHolderName;

  PostBankDetailsRequest({
    required this.bankName,
    required this.accountNumber,
    required this.bsbNumber,
    required this.accountHolderName,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['bankName'] = bankName;
    data['accountNumber'] = accountNumber;
    data['bsbNumber'] = bsbNumber;
    data['accountHolderName'] = accountHolderName;
    return data;
  }
}
