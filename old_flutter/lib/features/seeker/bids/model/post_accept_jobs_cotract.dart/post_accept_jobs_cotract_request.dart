class PostAcceptJobsContractRequest {
  final String id;
  final double depositAmount;
  final String paymentFrequency;
  final bool earlyTermination;
  final bool confidentialityClause;
  final String additionalClause;

  const PostAcceptJobsContractRequest({
    required this.id,
    required this.depositAmount,
    required this.paymentFrequency,
    required this.earlyTermination,
    required this.confidentialityClause,
    required this.additionalClause,
  });

  Map<String, dynamic> toBodyJson() => {
    'depositAmount': depositAmount,
    'paymentFrequency': paymentFrequency,
    'earlyTermination': earlyTermination,
    'confidentialityClause': confidentialityClause,
    'additionalClause': additionalClause,
  };
}
