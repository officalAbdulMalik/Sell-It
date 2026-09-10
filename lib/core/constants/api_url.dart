class ApiUrl {
  static const String baseUrl =
//   "https://wicked-friends-drum.loca.lt/api";
      // "https://moody-ties-read.loca.lt/api";
      //'https://ccd1-182-184-222-71.ngrok-free.app/api';
    'https://sell-it-dgfjhrbyahf3bshh.centralindia-01.azurewebsites.net/api';
  static const String storageBaseUrl =
      'https://f005.backblazeb2.com/file/techwow/';
  static const String login = '$baseUrl/auth/signin';
  static const String register = '$baseUrl/auth/signup';
  static const String forgotPassword = '$baseUrl/auth/forgot-password';
  static const String verifyEmail = '$baseUrl/auth/verify-email';
  static const String socialLogin = '$baseUrl/auth/social-login';
  static const String verifyResetOtp = '$baseUrl/auth/verify-reset-otp';
  static const String resetPassword = '$baseUrl/auth/reset-password';
  static const String changePassword = '$baseUrl/user/change-password';
  static const String deleteAccount = '$baseUrl/user/delete-account';
  static const String trackMarketplaceInteraction = '$baseUrl/actions/marketplace/track';
  static const String search = '$baseUrl/search';
  static const String recentSearches = '$baseUrl/search/recent';
  static const String clearRecentSearches = '$baseUrl/search/recent/clear';
  static const String searchSuggestions = '$baseUrl/search/suggestions';
  static String deleteRecentSearch(String id) => '$baseUrl/search/recent/$id';
  static String searchPlaces(String query) => '$baseUrl/places/search?q=$query';
  // repair section
  static const String myBookings = '$baseUrl/user/booking/my-bookings?status=';
  static const String getCategories = '$baseUrl/user/catelog/get-categories';
  static const String getBrands = '$baseUrl/user/catelog/get-brands';
  static const String getModels = '$baseUrl/user/catelog/get-models';
  static const String getParts = '$baseUrl/user/catelog/get-parts';
  static const String getBundleOffers = '$baseUrl/user/catelog/bundle-offers';
  static const String createBooking = '$baseUrl/user/booking/create';
  static String getStores(double lat, double lng) =>
      '$baseUrl/store/nearby?lat=$lat&lng=$lng';
  //user info
  static const String getUserInfo = '$baseUrl/user/info';
  static const String getUserProfile = '$baseUrl/user/profile';
  static String getPublicProfile(String id, {int page = 1}) =>
      '$baseUrl/user/profile/$id?page=$page';
  static const String updateUserInfo = '$baseUrl/user/update-info';
  static const String postReview = '$baseUrl/review/post';
  static const String postAppReview = '$baseUrl/app-reviews/post';
  static const String getAppReviews = '$baseUrl/app-reviews';
  static String resolveUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    return url.startsWith('http') ? url : '$storageBaseUrl$url';
  }

  static String uploadImage(String folder) =>
      '$baseUrl/upload/images?folder=$folder';
  //ai buy back end point
  static const String getCategoriesBuyBack = '$baseUrl/buyback-category/get';
  static const String getBrandsBuyBack = '$baseUrl/buyback-brand/get';
  static const String getModelsBuyBack = '$baseUrl/buyback-model/get';
  static const String createModelAssesment = '$baseUrl/assesment/create';
  static const String createAssesmentImageUpload =
      '$baseUrl/assesment/upload-image/';
  static const String submitAssessment = '$baseUrl/assesment/submit';
  static const String getAssesment = '$baseUrl/assesment/my-submissions';
  static const String patchAssessmentEndPoint =
      '$baseUrl/assesment/generate-ai';
  static const String updateAssessmentData =
      '$baseUrl/assesment/update/:assessmentId';
  static const String analyzeVideo = '$baseUrl/buyback/analyze-video';
  static const String buybackAnalyze = '$baseUrl/buyback/analyze';
  static String getBuybackAssessment(String id) =>
      '$baseUrl/buyback/assessment/$id';
  static const String getMyAssessments = '$baseUrl/buyback/my-assessments';

  // shop section end point
  static const String getProducts = '$baseUrl/user/catelog/get-products';
  static const String getProduct = '$baseUrl/user/catelog/get-product';
  static const String getTrendingProducts =
      '$baseUrl/user/catelog/get-trending-products';
  static const String createPaymentIntent = '$baseUrl/payment/create-intent';
  static const String createOrder = '$baseUrl/orders/create';
  static const String getOrder = '$baseUrl/orders/my-orders';
  static const String chargeCard = '$baseUrl/payment/charge-card';

  // payment
  static const String addCard = '$baseUrl/payment/add-card';
  static const String getCards = '$baseUrl/payment/get-cards';
  static const String removeCard =
      '$baseUrl/payment/remove-card'; // Add parameter when using
  static const String setDefaultPaymentMethod =
      '$baseUrl/payment/set-default-payment-method'; // Add parameter when using
  // notification
  static const String createNotification = '$baseUrl/user/test-notification';
  static const String updateFcm = '$baseUrl/notifications/update-fcm';
  static const String userFcmToken = '$baseUrl/user/fcm-token';
  static const String getNotifications = '$baseUrl/notifications';
  static const String markAllNotificationsAsRead =
      '$baseUrl/notifications/read-all';
  static String markNotificationAsRead(String id) =>
      '$baseUrl/notifications/$id/read';
  // stripe
  static const String StripePublishedKey =
      "pk_test_51OErWQEg99xjeZX1tuCJky4CsWs2zZZF6rte9NCpfwekuwLg2C1BC8yiGNXjXjXwenPw2EWn5TkcXpJcsWDKhBD400G8H8mD1v";
  // static const String StripeSecretKey =
  //     "sk_test_51OErWQEg99xjeZX1xciJdinaFtd9QDcPxYcQdvAt5ji6VBcDQnKtyEC73rERSrS1kzo2YhMGmbbzU94oHh6WIiUa00cOB9Kutx";
  // FAQS
  static const String getFaqs = "$baseUrl/user/catelog/get-faqs";
  // CHATS
  static const String sendMessage = "$baseUrl/user/techbot/chat";
  static const String getChats = "$baseUrl/user/techbot/history";
  // CHAT BOT (Ads)
  static const String chatBotAsk = "$baseUrl/chatbot/ask";
  static const String chatBotHistory = "$baseUrl/chatbot/history";
  // BOOKING CHAT

  static const String chatSocketUrl =
      'https://sell-it-dgfjhrbyahf3bshh.centralindia-01.azurewebsites.net';
  static const String createRoom = '$baseUrl/chat/room';
  static const String sendRoomMessage = '$baseUrl/chat/message';
  static const String sendRoomMediaMessage = '$baseUrl/chat/message/media';
  static String deleteSingleMessage(String messageId) =>
      '$baseUrl/chat/message/$messageId';
  static String deleteAllMessages(String roomId) =>
      '$baseUrl/chat/delete/$roomId';
  static String getRoomMessages(String roomId) =>
      '$baseUrl/chat/history/$roomId';
  static const String getInbox = '$baseUrl/chat/inbox';

  // ads
  static const String getAds = "$baseUrl/advertisement";
  static String editAd(String adId) => "$baseUrl/marketplace/edit-ad/$adId";
  static String duplicateAd(String adId) =>
      "$baseUrl/marketplace/my-ads/$adId/duplicate";
  static String getRecommendedAds(String adId) =>
      "$baseUrl/ads/$adId/recommended";

  // home section latest updates
  static const String getLatestUpdates = "$baseUrl/user/recent-updates";

  // marketplace feed
  static const String getMarketplaceFeed = "$baseUrl/marketplace/feed";

  // support
  static const String contactSupport = '$baseUrl/support/contact';

  // report
  static const String reportUser = '$baseUrl/actions/report';

  // block
  static const String blockUser = '$baseUrl/actions/block';
  static const String unblockUser = '$baseUrl/actions/unblock';
  // media
  static const String uploadImages = '$baseUrl/media/upload-image';

  // listing upload (direct-to-storage, pre-signed)
  static const String listingUploadSign = '$baseUrl/listing/upload/sign';
  static const String listingGenerate = '$baseUrl/listing/generate';

  /// Server-sent events stream: status/progress/complete for one ad's
  /// generation job. Not a socket — a plain GET with a chunked response body.
  static String listingEvents(String adId) => '$baseUrl/listing/$adId/events';
  /// Same resource URL for both `GET` (fetch) and `PATCH` (update) — the
  /// verb decides which.
  static String getListing(String adId) => '$baseUrl/listing/$adId';
  static String publishListing(String adId) => '$baseUrl/listing/$adId/publish';

  /// Single-file sign, scoped to an ad that already exists (as opposed to
  /// [listingUploadSign]'s bulk sign during the initial create flow). Used
  /// for anything uploaded afterwards, e.g. a manually-picked thumbnail or
  /// the video once it's uploaded separately in the background.
  static String uploadSignFor(String adId) => '$baseUrl/listing/$adId/upload/sign';

  /// Tells the server to start processing the video once it's been PUT to
  /// the presigned URL from [uploadSignFor] — the server responds with
  /// `videoStatus` on [getListing] once it's done.
  static String videoProcess(String adId) => '$baseUrl/listing/$adId/video/process';

  // offer
  static const String makeOffer = '$baseUrl/actions/offer';

  // chat actions
  static String deleteRoom(String roomId) => '$baseUrl/chat/$roomId';

  // favorites
  static const String getFavorites = '$baseUrl/favorites';
  static String toggleFavorite(String adId) => '$baseUrl/favorites/$adId';

  // address
  static const String getAddresses = '$baseUrl/address';
  static const String createAddress = '$baseUrl/address/create';
  static String updateAddress(String id) => '$baseUrl/address/update/$id';
  static String deleteAddress(String id) => '$baseUrl/address/delete/$id';
}
