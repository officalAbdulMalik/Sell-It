abstract class AppReviewEvent {}

class FetchAppReviewsEvent extends AppReviewEvent {
  final int page;
  final int limit;

  FetchAppReviewsEvent({this.page = 1, this.limit = 10});
}

class PostAppReviewEvent extends AppReviewEvent {
  final int rating;
  final String feedback;
  final String platform;

  PostAppReviewEvent({
    required this.rating,
    required this.feedback,
    required this.platform,
  });
}
