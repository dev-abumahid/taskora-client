class PatchBankDetailsRequest {
  final String? bankName;
  final String? accountNumber;
  final String? bsbNumber;
  final String? accountHolderName;

  PatchBankDetailsRequest({
    this.bankName,
    this.accountNumber,
    this.bsbNumber,
    this.accountHolderName,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (bankName != null) data['bankName'] = bankName;
    if (accountNumber != null) data['accountNumber'] = accountNumber;
    if (bsbNumber != null) data['bsbNumber'] = bsbNumber;
    if (accountHolderName != null) {
      data['accountHolderName'] = accountHolderName;
    }
    return data;
  }
}
