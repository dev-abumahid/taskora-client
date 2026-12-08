class PostJobReviewRequest {
  final String jobId;
  final int rating;
  final bool deliveredOnBudget;
  final bool deliveredOnTime;
  final String comment;

  const PostJobReviewRequest({
    required this.jobId,
    required this.rating,
    required this.deliveredOnBudget,
    required this.deliveredOnTime,
    required this.comment,
  });

  Map<String, dynamic> toJson() => {
    'jobId': jobId,
    'rating': rating,
    'deliveredOnBudget': deliveredOnBudget,
    'deliveredOnTime': deliveredOnTime,
    'comment': comment,
  };
}
