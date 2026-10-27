import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// The title of the application
  ///
  /// In en, this message translates to:
  /// **'Sell it'**
  String get appTitle;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @joinUsToGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Join us to get started.'**
  String get joinUsToGetStarted;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Alex Doe'**
  String get fullNameHint;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'alex@example.com'**
  String get emailHint;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'**********'**
  String get passwordHint;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @alreadyHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAnAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @signInDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter your details to sign in.'**
  String get signInDescription;

  /// No description provided for @forgotPasswordQuestion.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordQuestion;

  /// No description provided for @dontHaveAnAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAnAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter your email to receive a code.'**
  String get resetPasswordDescription;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send Reset Link'**
  String get sendResetLink;

  /// No description provided for @checkYourEmail.
  ///
  /// In en, this message translates to:
  /// **'Check your Email'**
  String get checkYourEmail;

  /// No description provided for @sentCodeTo.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to '**
  String get sentCodeTo;

  /// No description provided for @verifyCode.
  ///
  /// In en, this message translates to:
  /// **'Verify Code'**
  String get verifyCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @newPasswordDescription.
  ///
  /// In en, this message translates to:
  /// **'Create a new secure password'**
  String get newPasswordDescription;

  /// No description provided for @confirmNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm New Password'**
  String get confirmNewPassword;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @changeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change app language'**
  String get changeLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu (اردو)'**
  String get urdu;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @helpAndSupport.
  ///
  /// In en, this message translates to:
  /// **'Help & Support'**
  String get helpAndSupport;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterEmail;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get enterValidEmail;

  /// No description provided for @didYouMeanTypo.
  ///
  /// In en, this message translates to:
  /// **'Did you mean \"{typoMatch}\"? Please check for typos.'**
  String didYouMeanTypo(String typoMatch);

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPassword;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters long'**
  String get passwordLength;

  /// No description provided for @enterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get enterFullName;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get enterPhone;

  /// No description provided for @enterValidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get enterValidPhone;

  /// No description provided for @confirmNewPasswordValidation.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your new password'**
  String get confirmNewPasswordValidation;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @codeMustBe6Digits.
  ///
  /// In en, this message translates to:
  /// **'Code must be 6 digits'**
  String get codeMustBe6Digits;

  /// No description provided for @otpPrefix.
  ///
  /// In en, this message translates to:
  /// **'OTP: '**
  String get otpPrefix;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @loginOrSignUp.
  ///
  /// In en, this message translates to:
  /// **'Login or sign up to access full app'**
  String get loginOrSignUp;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @backToLogin.
  ///
  /// In en, this message translates to:
  /// **'BACK TO LOGIN'**
  String get backToLogin;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @myAds.
  ///
  /// In en, this message translates to:
  /// **'My Ads'**
  String get myAds;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @sell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get sell;

  /// No description provided for @adsLeft.
  ///
  /// In en, this message translates to:
  /// **'Ads left'**
  String get adsLeft;

  /// No description provided for @increaseAdLimit.
  ///
  /// In en, this message translates to:
  /// **'Increase Ad Limit'**
  String get increaseAdLimit;

  /// No description provided for @favourites.
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get favourites;

  /// No description provided for @paymentOptions.
  ///
  /// In en, this message translates to:
  /// **'Payment options'**
  String get paymentOptions;

  /// No description provided for @addresses.
  ///
  /// In en, this message translates to:
  /// **'Addresses'**
  String get addresses;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get feedback;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @logoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logoutTitle;

  /// No description provided for @logoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutSubtitle;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @yesLogout.
  ///
  /// In en, this message translates to:
  /// **'Yes, Logout'**
  String get yesLogout;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Edit your profile & contact details'**
  String get editProfileSubtitle;

  /// No description provided for @publicProfile.
  ///
  /// In en, this message translates to:
  /// **'Public Profile'**
  String get publicProfile;

  /// No description provided for @publicProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See how others view your profile'**
  String get publicProfileSubtitle;

  /// No description provided for @helpUsImprove.
  ///
  /// In en, this message translates to:
  /// **'Help Us Improve!'**
  String get helpUsImprove;

  /// No description provided for @feedbackSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your opinion matters. Share your feedback to\nhelp us improve.'**
  String get feedbackSubtitle;

  /// No description provided for @shareExperienceHint.
  ///
  /// In en, this message translates to:
  /// **'Share your experience'**
  String get shareExperienceHint;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @buyMoreAdsButton.
  ///
  /// In en, this message translates to:
  /// **'Buy More Ads'**
  String get buyMoreAdsButton;

  /// No description provided for @searchAd.
  ///
  /// In en, this message translates to:
  /// **'Search Ad'**
  String get searchAd;

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @payment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get payment;

  /// No description provided for @addMoreAdsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add 10 more ads to your account'**
  String get addMoreAdsSubtitle;

  /// No description provided for @choosePaymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Choose Payment Method'**
  String get choosePaymentMethod;

  /// No description provided for @myAddresses.
  ///
  /// In en, this message translates to:
  /// **'My Addresses'**
  String get myAddresses;

  /// No description provided for @searchAddress.
  ///
  /// In en, this message translates to:
  /// **'Search Address'**
  String get searchAddress;

  /// No description provided for @noAddressesFound.
  ///
  /// In en, this message translates to:
  /// **'No addresses found. Add a new one!'**
  String get noAddressesFound;

  /// No description provided for @addNewAddress.
  ///
  /// In en, this message translates to:
  /// **'Add New Address'**
  String get addNewAddress;

  /// No description provided for @deleteAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Address'**
  String get deleteAddressTitle;

  /// No description provided for @deleteAddressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this\naddress?'**
  String get deleteAddressSubtitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @phoneNoLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone No.'**
  String get phoneNoLabel;

  /// No description provided for @addressLabel.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addressLabel;

  /// No description provided for @cityAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'City/Area'**
  String get cityAreaLabel;

  /// No description provided for @fillAllFieldsError.
  ///
  /// In en, this message translates to:
  /// **'Please fill all fields'**
  String get fillAllFieldsError;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @enterNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterNameHint;

  /// No description provided for @enterAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your address'**
  String get enterAddressHint;

  /// No description provided for @selectCityAreaHint.
  ///
  /// In en, this message translates to:
  /// **'Select city/area'**
  String get selectCityAreaHint;

  /// No description provided for @enterFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get enterFullNameHint;

  /// No description provided for @tellAboutYourselfHint.
  ///
  /// In en, this message translates to:
  /// **'Tell something about yourself'**
  String get tellAboutYourselfHint;

  /// No description provided for @selectGenderHint.
  ///
  /// In en, this message translates to:
  /// **'Select gender'**
  String get selectGenderHint;

  /// No description provided for @dobHint.
  ///
  /// In en, this message translates to:
  /// **'DD/MM/YYYY'**
  String get dobHint;

  /// No description provided for @enterEmailAddressHint.
  ///
  /// In en, this message translates to:
  /// **'Enter email address'**
  String get enterEmailAddressHint;

  /// No description provided for @increaseAdLimitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Increase your ad limit to post more'**
  String get increaseAdLimitSubtitle;

  /// No description provided for @favouriteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your favourite items'**
  String get favouriteSubtitle;

  /// No description provided for @paymentOptionsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage payment methods and transactions'**
  String get paymentOptionsSubtitle;

  /// No description provided for @addressesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Address and billing info'**
  String get addressesSubtitle;

  /// No description provided for @settingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and manage account'**
  String get settingsSubtitle;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @editAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Address'**
  String get editAddressTitle;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @notificationSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recommendations and special communication'**
  String get notificationSettingsSubtitle;

  /// No description provided for @manageAccount.
  ///
  /// In en, this message translates to:
  /// **'Manage Account'**
  String get manageAccount;

  /// No description provided for @manageAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take action on account'**
  String get manageAccountSubtitle;

  /// No description provided for @activateNotificationsTo.
  ///
  /// In en, this message translates to:
  /// **'Activate notifications to:'**
  String get activateNotificationsTo;

  /// No description provided for @notifItem1.
  ///
  /// In en, this message translates to:
  /// **'Close deals, whether you sell or buy'**
  String get notifItem1;

  /// No description provided for @notifItem2.
  ///
  /// In en, this message translates to:
  /// **'Get updates about you ads'**
  String get notifItem2;

  /// No description provided for @notifItem3.
  ///
  /// In en, this message translates to:
  /// **'New ads in your search'**
  String get notifItem3;

  /// No description provided for @notifItem4.
  ///
  /// In en, this message translates to:
  /// **'Get profile and status updates'**
  String get notifItem4;

  /// No description provided for @notifDeactivateDesc.
  ///
  /// In en, this message translates to:
  /// **'You can always deactivate them in your device settings'**
  String get notifDeactivateDesc;

  /// No description provided for @goToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettings;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push Notifications'**
  String get pushNotifications;

  /// No description provided for @messages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messages;

  /// No description provided for @payments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get payments;

  /// No description provided for @promotionsOffers.
  ///
  /// In en, this message translates to:
  /// **'Promotions & Offers'**
  String get promotionsOffers;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @securityAlerts.
  ///
  /// In en, this message translates to:
  /// **'Security Alerts'**
  String get securityAlerts;

  /// No description provided for @showPhoneInAds.
  ///
  /// In en, this message translates to:
  /// **'Show phone number in ads'**
  String get showPhoneInAds;

  /// No description provided for @showPhoneInAdsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Hide or show your phone number in ads'**
  String get showPhoneInAdsSubtitle;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set new unique password'**
  String get changePasswordSubtitle;

  /// No description provided for @deleteAccountConfirmSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your\naccount?'**
  String get deleteAccountConfirmSubtitle;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current Password'**
  String get currentPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @passwordChangedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Password changed successfully'**
  String get passwordChangedSuccess;

  /// No description provided for @enterOldPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter old password'**
  String get enterOldPassword;

  /// No description provided for @enterNewPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter new password'**
  String get enterNewPassword;

  /// No description provided for @enterNewPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Enter new password again'**
  String get enterNewPasswordAgain;

  /// No description provided for @pwdReq1.
  ///
  /// In en, this message translates to:
  /// **'Must have at least 8 characters'**
  String get pwdReq1;

  /// No description provided for @pwdReq2.
  ///
  /// In en, this message translates to:
  /// **'Must have at least 1 number'**
  String get pwdReq2;

  /// No description provided for @pwdReq3.
  ///
  /// In en, this message translates to:
  /// **'Must have at least 1 letter'**
  String get pwdReq3;

  /// No description provided for @pwdReq4.
  ///
  /// In en, this message translates to:
  /// **'Must have at least 1 special character (@,#,\$,%,etc)'**
  String get pwdReq4;

  /// No description provided for @helpCenter.
  ///
  /// In en, this message translates to:
  /// **'Help Center'**
  String get helpCenter;

  /// No description provided for @helpCenterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See FAQ and Contact Support'**
  String get helpCenterSubtitle;

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// No description provided for @inviteFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends to buy and sell'**
  String get inviteFriendsSubtitle;

  /// No description provided for @inviteFriendsShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out Sell It app! Invite your friends to buy and sell.'**
  String get inviteFriendsShareText;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @searchTopics.
  ///
  /// In en, this message translates to:
  /// **'Search topics'**
  String get searchTopics;

  /// No description provided for @noResultFound.
  ///
  /// In en, this message translates to:
  /// **'No Result Found'**
  String get noResultFound;

  /// No description provided for @noFaqResultDesc.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any articles matching. Try a different term or get in touch with us.'**
  String get noFaqResultDesc;

  /// No description provided for @faqs.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqs;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @chatWithBot.
  ///
  /// In en, this message translates to:
  /// **'Chat with our Bot'**
  String get chatWithBot;

  /// No description provided for @describeIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your issue'**
  String get describeIssueHint;

  /// No description provided for @issueDetailHint.
  ///
  /// In en, this message translates to:
  /// **'Please describe your issue in detail...'**
  String get issueDetailHint;

  /// No description provided for @subjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get subjectLabel;

  /// No description provided for @messageLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageLabel;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send Request'**
  String get sendRequest;

  /// No description provided for @requestSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'Request sent successfully!'**
  String get requestSentSuccess;

  /// No description provided for @fillSubjectMessageError.
  ///
  /// In en, this message translates to:
  /// **'Please fill in subject and message.'**
  String get fillSubjectMessageError;

  /// No description provided for @locations.
  ///
  /// In en, this message translates to:
  /// **'Locations'**
  String get locations;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search City'**
  String get searchCity;

  /// No description provided for @useMyCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useMyCurrentLocation;

  /// No description provided for @detectedLocation.
  ///
  /// In en, this message translates to:
  /// **'Detected: {city}'**
  String detectedLocation(String city);

  /// No description provided for @recent.
  ///
  /// In en, this message translates to:
  /// **'RECENT'**
  String get recent;

  /// No description provided for @popularCities.
  ///
  /// In en, this message translates to:
  /// **'POPULAR CITIES'**
  String get popularCities;

  /// No description provided for @welcomeBackName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String welcomeBackName(String name);

  /// No description provided for @startNow.
  ///
  /// In en, this message translates to:
  /// **'Start now'**
  String get startNow;

  /// No description provided for @advertiseYourCompany.
  ///
  /// In en, this message translates to:
  /// **'Advertise Your\nCompany\nOn Sell It'**
  String get advertiseYourCompany;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @couldNotLoadFeed.
  ///
  /// In en, this message translates to:
  /// **'Could not load feed'**
  String get couldNotLoadFeed;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @recentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get recentlyViewed;

  /// No description provided for @popularProducts.
  ///
  /// In en, this message translates to:
  /// **'Popular Products'**
  String get popularProducts;

  /// No description provided for @otherCategories.
  ///
  /// In en, this message translates to:
  /// **'Other Categories'**
  String get otherCategories;

  /// No description provided for @noProductsFoundFor.
  ///
  /// In en, this message translates to:
  /// **'No products found for \"{query}\"'**
  String noProductsFoundFor(String query);

  /// No description provided for @noProductsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No products available at the moment'**
  String get noProductsAvailable;

  /// No description provided for @itemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String itemsCount(int count);

  /// No description provided for @failedToLoadAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to load ad'**
  String get failedToLoadAd;

  /// No description provided for @couldNotLaunchPhoneDialer.
  ///
  /// In en, this message translates to:
  /// **'Could not launch phone dialer'**
  String get couldNotLaunchPhoneDialer;

  /// No description provided for @chatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chatsTitle;

  /// No description provided for @goodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon 👋'**
  String get goodAfternoon;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @buying.
  ///
  /// In en, this message translates to:
  /// **'Buying'**
  String get buying;

  /// No description provided for @selling.
  ///
  /// In en, this message translates to:
  /// **'Selling'**
  String get selling;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @deleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete Message'**
  String get deleteMessage;

  /// No description provided for @deleteMessageConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this\nMessage?'**
  String get deleteMessageConfirm;

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete Chat'**
  String get deleteChat;

  /// No description provided for @deleteChatConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this\nChat?'**
  String get deleteChatConfirm;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report User'**
  String get reportUser;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block User'**
  String get blockUser;

  /// No description provided for @blockUserConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to block this\nUser?'**
  String get blockUserConfirm;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get commentHint;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Report submitted successfully.'**
  String get reportSubmitted;

  /// No description provided for @locationServicesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled.'**
  String get locationServicesDisabled;

  /// No description provided for @locationPermsDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are denied.'**
  String get locationPermsDenied;

  /// No description provided for @locationPermsPermDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied.'**
  String get locationPermsPermDenied;

  /// No description provided for @couldNotLaunchMaps.
  ///
  /// In en, this message translates to:
  /// **'Could not launch Google Maps.'**
  String get couldNotLaunchMaps;

  /// No description provided for @searchConversations.
  ///
  /// In en, this message translates to:
  /// **'Search Conversations'**
  String get searchConversations;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @options.
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options;

  /// No description provided for @noDetailsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No details available'**
  String get noDetailsAvailable;

  /// No description provided for @editAd.
  ///
  /// In en, this message translates to:
  /// **'Edit Ad'**
  String get editAd;

  /// No description provided for @editSubmission.
  ///
  /// In en, this message translates to:
  /// **'Edit Submission'**
  String get editSubmission;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @promoteAd.
  ///
  /// In en, this message translates to:
  /// **'Promote Ad'**
  String get promoteAd;

  /// No description provided for @promote.
  ///
  /// In en, this message translates to:
  /// **'Promote'**
  String get promote;

  /// No description provided for @pauseAd.
  ///
  /// In en, this message translates to:
  /// **'Pause Ad'**
  String get pauseAd;

  /// No description provided for @reactivateAd.
  ///
  /// In en, this message translates to:
  /// **'Reactivate Ad'**
  String get reactivateAd;

  /// No description provided for @reactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivate;

  /// No description provided for @markAsSold.
  ///
  /// In en, this message translates to:
  /// **'Mark as Sold'**
  String get markAsSold;

  /// No description provided for @markSold.
  ///
  /// In en, this message translates to:
  /// **'Mark Sold'**
  String get markSold;

  /// No description provided for @deleteAd.
  ///
  /// In en, this message translates to:
  /// **'Delete Ad'**
  String get deleteAd;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @totalViews.
  ///
  /// In en, this message translates to:
  /// **'Total Views'**
  String get totalViews;

  /// No description provided for @totalClicks.
  ///
  /// In en, this message translates to:
  /// **'Total Clicks'**
  String get totalClicks;

  /// No description provided for @totalSaves.
  ///
  /// In en, this message translates to:
  /// **'Total Saves'**
  String get totalSaves;

  /// No description provided for @totalShares.
  ///
  /// In en, this message translates to:
  /// **'Total Shares'**
  String get totalShares;

  /// No description provided for @totalChats.
  ///
  /// In en, this message translates to:
  /// **'Total Chats'**
  String get totalChats;

  /// No description provided for @totalLeads.
  ///
  /// In en, this message translates to:
  /// **'Total Leads'**
  String get totalLeads;

  /// No description provided for @convRate.
  ///
  /// In en, this message translates to:
  /// **'Conv. Rate'**
  String get convRate;

  /// No description provided for @safetyTip1.
  ///
  /// In en, this message translates to:
  /// **'Meet in a safe, public place to inspect.'**
  String get safetyTip1;

  /// No description provided for @safetyTip2.
  ///
  /// In en, this message translates to:
  /// **'Never go alone to meet a buyer / seller.'**
  String get safetyTip2;

  /// No description provided for @safetyTip3.
  ///
  /// In en, this message translates to:
  /// **'Never pay without seeing the item first.'**
  String get safetyTip3;

  /// No description provided for @safetyTip4.
  ///
  /// In en, this message translates to:
  /// **'Avoid wire transfers — use secure payment.'**
  String get safetyTip4;

  /// No description provided for @offer.
  ///
  /// In en, this message translates to:
  /// **'Offer'**
  String get offer;

  /// No description provided for @catPhones.
  ///
  /// In en, this message translates to:
  /// **'Phones'**
  String get catPhones;

  /// No description provided for @catCars.
  ///
  /// In en, this message translates to:
  /// **'Cars'**
  String get catCars;

  /// No description provided for @catBuyProperty.
  ///
  /// In en, this message translates to:
  /// **'Buy Property'**
  String get catBuyProperty;

  /// No description provided for @catForRent.
  ///
  /// In en, this message translates to:
  /// **'For Rent'**
  String get catForRent;

  /// No description provided for @catElectronics.
  ///
  /// In en, this message translates to:
  /// **'Electronics'**
  String get catElectronics;

  /// No description provided for @catBikes.
  ///
  /// In en, this message translates to:
  /// **'Bikes'**
  String get catBikes;

  /// No description provided for @catBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get catBusiness;

  /// No description provided for @catServices.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get catServices;

  /// No description provided for @catPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get catPets;

  /// No description provided for @catFurniture.
  ///
  /// In en, this message translates to:
  /// **'Furniture'**
  String get catFurniture;

  /// No description provided for @catFashion.
  ///
  /// In en, this message translates to:
  /// **'Fashion'**
  String get catFashion;

  /// No description provided for @catSports.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get catSports;

  /// No description provided for @catKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get catKids;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'NEW'**
  String get conditionNew;

  /// No description provided for @conditionUsed.
  ///
  /// In en, this message translates to:
  /// **'USED'**
  String get conditionUsed;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullNameLabel;

  /// No description provided for @fullNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Full name is required'**
  String get fullNameRequired;

  /// No description provided for @aboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutLabel;

  /// No description provided for @aboutEmpty.
  ///
  /// In en, this message translates to:
  /// **'About section cannot be empty'**
  String get aboutEmpty;

  /// No description provided for @genderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get genderLabel;

  /// No description provided for @genderRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select a gender'**
  String get genderRequired;

  /// No description provided for @dobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get dobLabel;

  /// No description provided for @dobRequired.
  ///
  /// In en, this message translates to:
  /// **'Date of birth is required'**
  String get dobRequired;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone No.'**
  String get phoneLabel;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Phone number is required'**
  String get phoneRequired;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get emailInvalid;

  /// No description provided for @linkedAccountsLabel.
  ///
  /// In en, this message translates to:
  /// **'Linked Accounts'**
  String get linkedAccountsLabel;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @connect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// No description provided for @appleConnectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect your account to your apple account for simplicity and ease'**
  String get appleConnectSubtitle;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: '**
  String get errorPrefix;

  /// No description provided for @publicProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Public Profile'**
  String get publicProfileTitle;

  /// No description provided for @shareProfilePrefix.
  ///
  /// In en, this message translates to:
  /// **'Check out '**
  String get shareProfilePrefix;

  /// No description provided for @shareProfileSuffix.
  ///
  /// In en, this message translates to:
  /// **' profile on Sell It! '**
  String get shareProfileSuffix;

  /// No description provided for @shareProfileFallback.
  ///
  /// In en, this message translates to:
  /// **'Check out this profile on Sell It! cellit://'**
  String get shareProfileFallback;

  /// No description provided for @publishedListings.
  ///
  /// In en, this message translates to:
  /// **'Published Listing'**
  String get publishedListings;

  /// No description provided for @seeAllCount.
  ///
  /// In en, this message translates to:
  /// **'See All ({count})'**
  String seeAllCount(int count);

  /// No description provided for @noPublishedListings.
  ///
  /// In en, this message translates to:
  /// **'No published listings'**
  String get noPublishedListings;

  /// No description provided for @soldAdsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sold Ads'**
  String get soldAdsTitle;

  /// No description provided for @noSoldAds.
  ///
  /// In en, this message translates to:
  /// **'No sold ads'**
  String get noSoldAds;

  /// No description provided for @callBtn.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get callBtn;

  /// No description provided for @chatBtn.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chatBtn;

  /// No description provided for @unknownUser.
  ///
  /// In en, this message translates to:
  /// **'Unknown User'**
  String get unknownUser;

  /// No description provided for @noLocation.
  ///
  /// In en, this message translates to:
  /// **'No Location'**
  String get noLocation;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {year}'**
  String memberSince(String year);

  /// No description provided for @activeNow.
  ///
  /// In en, this message translates to:
  /// **'Active now'**
  String get activeNow;

  /// No description provided for @performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get performance;

  /// No description provided for @avgResponseTime.
  ///
  /// In en, this message translates to:
  /// **'Avg. Response Time'**
  String get avgResponseTime;

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @responseRate.
  ///
  /// In en, this message translates to:
  /// **'Response Rate'**
  String get responseRate;

  /// No description provided for @ofMessages.
  ///
  /// In en, this message translates to:
  /// **'{rate}% of messages'**
  String ofMessages(int rate);

  /// No description provided for @lastResponded.
  ///
  /// In en, this message translates to:
  /// **'Last Responded'**
  String get lastResponded;

  /// No description provided for @recently.
  ///
  /// In en, this message translates to:
  /// **'Recently'**
  String get recently;

  /// No description provided for @readLess.
  ///
  /// In en, this message translates to:
  /// **'Read less'**
  String get readLess;

  /// No description provided for @readMore.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// No description provided for @safetyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'SAFETY TIPS'**
  String get safetyTipsTitle;

  /// No description provided for @noTitle.
  ///
  /// In en, this message translates to:
  /// **'No Title'**
  String get noTitle;

  /// No description provided for @adUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ad usage'**
  String get adUsageTitle;

  /// No description provided for @limitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get limitReached;

  /// No description provided for @outOfTenAdsUsed.
  ///
  /// In en, this message translates to:
  /// **' / 10 ads used'**
  String get outOfTenAdsUsed;

  /// No description provided for @zeroAdsRemaining.
  ///
  /// In en, this message translates to:
  /// **'0 ads remaining'**
  String get zeroAdsRemaining;

  /// No description provided for @extraAdPack.
  ///
  /// In en, this message translates to:
  /// **'Extra Ad Pack'**
  String get extraAdPack;

  /// No description provided for @oneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time'**
  String get oneTime;

  /// No description provided for @lifetimeValidity.
  ///
  /// In en, this message translates to:
  /// **'Lifetime validity · no recurring charges'**
  String get lifetimeValidity;

  /// No description provided for @additionalAdsCheck1.
  ///
  /// In en, this message translates to:
  /// **'+10 Additional Ads'**
  String get additionalAdsCheck1;

  /// No description provided for @additionalAdsCheck2.
  ///
  /// In en, this message translates to:
  /// **'No expiry — use anytime'**
  String get additionalAdsCheck2;

  /// No description provided for @additionalAdsCheck3.
  ///
  /// In en, this message translates to:
  /// **'Instant activation'**
  String get additionalAdsCheck3;

  /// No description provided for @additionalAdsCheck4.
  ///
  /// In en, this message translates to:
  /// **'Priority listing eligibility'**
  String get additionalAdsCheck4;

  /// No description provided for @discountBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Only \$100 per additional ad'**
  String get discountBannerTitle;

  /// No description provided for @discountBannerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transparent flat pricing — no surprises'**
  String get discountBannerSubtitle;

  /// No description provided for @whyUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Why upgrade'**
  String get whyUpgradeTitle;

  /// No description provided for @reachMoreBuyers.
  ///
  /// In en, this message translates to:
  /// **'Reach more buyers'**
  String get reachMoreBuyers;

  /// No description provided for @getInFrontOfShoppers.
  ///
  /// In en, this message translates to:
  /// **'Get in front of more shoppers'**
  String get getInFrontOfShoppers;

  /// No description provided for @growPresence.
  ///
  /// In en, this message translates to:
  /// **'Grow your presence'**
  String get growPresence;

  /// No description provided for @buildBiggerStore.
  ///
  /// In en, this message translates to:
  /// **'Build a bigger store front'**
  String get buildBiggerStore;

  /// No description provided for @moreSalesChances.
  ///
  /// In en, this message translates to:
  /// **'More sales chances'**
  String get moreSalesChances;

  /// No description provided for @listingOpportunity.
  ///
  /// In en, this message translates to:
  /// **'Every listing is an opportunity'**
  String get listingOpportunity;

  /// No description provided for @noWaitingLimits.
  ///
  /// In en, this message translates to:
  /// **'No waiting limits'**
  String get noWaitingLimits;

  /// No description provided for @postInstantly.
  ///
  /// In en, this message translates to:
  /// **'Post instantly, anytime'**
  String get postInstantly;

  /// No description provided for @aboutAdLimitsTitle.
  ///
  /// In en, this message translates to:
  /// **'About ad limits'**
  String get aboutAdLimitsTitle;

  /// No description provided for @aboutAdLimitsDesc.
  ///
  /// In en, this message translates to:
  /// **'Ad limits keep the marketplace fair and listings high-quality. Upgrading lets active sellers list more without waiting — your extra ads activate instantly after payment and never expire.'**
  String get aboutAdLimitsDesc;

  /// No description provided for @securePayment.
  ///
  /// In en, this message translates to:
  /// **'Secure payment'**
  String get securePayment;

  /// No description provided for @instantActivationCheck.
  ///
  /// In en, this message translates to:
  /// **'Instant activation'**
  String get instantActivationCheck;

  /// No description provided for @noHiddenCharges.
  ///
  /// In en, this message translates to:
  /// **'No hidden charges'**
  String get noHiddenCharges;

  /// No description provided for @verifiedMarketplace.
  ///
  /// In en, this message translates to:
  /// **'Verified marketplace'**
  String get verifiedMarketplace;

  /// No description provided for @noBtn.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get noBtn;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your\naccount?'**
  String get deleteAccountConfirm;

  /// No description provided for @sessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired. Please log in again.'**
  String get sessionExpired;

  /// No description provided for @noInternetConnection.
  ///
  /// In en, this message translates to:
  /// **'No Internet Connection'**
  String get noInternetConnection;

  /// No description provided for @requestTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Network Request timed out'**
  String get requestTimedOut;

  /// No description provided for @unauthorized.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized'**
  String get unauthorized;

  /// No description provided for @notFound.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get notFound;

  /// No description provided for @serverErrorCode.
  ///
  /// In en, this message translates to:
  /// **'Server Error: {code}'**
  String serverErrorCode(int code);

  /// No description provided for @badRequest.
  ///
  /// In en, this message translates to:
  /// **'Bad Request'**
  String get badRequest;

  /// No description provided for @requestFailedCode.
  ///
  /// In en, this message translates to:
  /// **'Request failed ({code})'**
  String requestFailedCode(int code);

  /// No description provided for @errorDuringCommunication.
  ///
  /// In en, this message translates to:
  /// **'Error During Communication'**
  String get errorDuringCommunication;

  /// No description provided for @invalidRequest.
  ///
  /// In en, this message translates to:
  /// **'Invalid Request'**
  String get invalidRequest;

  /// No description provided for @unauthorizedRequest.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized Request'**
  String get unauthorizedRequest;

  /// No description provided for @invalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid Input'**
  String get invalidInput;

  /// No description provided for @authNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Please check your network.'**
  String get authNoInternet;

  /// No description provided for @authTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out. Please try again.'**
  String get authTimedOut;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password. Please try again.'**
  String get authInvalidCredentials;

  /// No description provided for @authAccountNotFound.
  ///
  /// In en, this message translates to:
  /// **'No account found with this email.'**
  String get authAccountNotFound;

  /// No description provided for @authEmailAlreadyRegistered.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Please login instead.'**
  String get authEmailAlreadyRegistered;

  /// No description provided for @authPasswordFormat.
  ///
  /// In en, this message translates to:
  /// **'The password format is incorrect or too short.'**
  String get authPasswordFormat;

  /// No description provided for @authFailedGeneric.
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again later.'**
  String get authFailedGeneric;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again.'**
  String get loginFailed;

  /// No description provided for @requestFailedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Request failed. Please try again.'**
  String get requestFailedTryAgain;

  /// No description provided for @verificationFailed.
  ///
  /// In en, this message translates to:
  /// **'Verification failed. Please try again.'**
  String get verificationFailed;

  /// No description provided for @invalidResetOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid or expired password reset OTP'**
  String get invalidResetOtp;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset failed. Please try again.'**
  String get resetFailed;

  /// No description provided for @socialLoginFailed.
  ///
  /// In en, this message translates to:
  /// **'Social login failed. Please try again.'**
  String get socialLoginFailed;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @fillRequiredFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill in all required fields'**
  String get fillRequiredFields;

  /// No description provided for @passwordLength6.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters long'**
  String get passwordLength6;

  /// No description provided for @signupFailed.
  ///
  /// In en, this message translates to:
  /// **'Signup failed. Please try again.'**
  String get signupFailed;

  /// No description provided for @otpWithMessage.
  ///
  /// In en, this message translates to:
  /// **'OTP: {otp} - {message}'**
  String otpWithMessage(String otp, String message);

  /// No description provided for @messageWithOtp.
  ///
  /// In en, this message translates to:
  /// **'{message}. OTP: {otp}'**
  String messageWithOtp(String message, String otp);

  /// No description provided for @sentCodeToEmail.
  ///
  /// In en, this message translates to:
  /// **'We sent a code to {email}'**
  String sentCodeToEmail(String email);

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @fillAllPasswordFields.
  ///
  /// In en, this message translates to:
  /// **'Please fill all password fields'**
  String get fillAllPasswordFields;

  /// No description provided for @newPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'New password and confirm password do not match'**
  String get newPasswordMismatch;

  /// No description provided for @accountSettings.
  ///
  /// In en, this message translates to:
  /// **'Account Settings'**
  String get accountSettings;

  /// No description provided for @notificationSettingsSubtitleTablet.
  ///
  /// In en, this message translates to:
  /// **'Recommendations and Special Communication.'**
  String get notificationSettingsSubtitleTablet;

  /// No description provided for @accountSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take action on account security and privacy.'**
  String get accountSettingsSubtitle;

  /// No description provided for @notificationTab.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationTab;

  /// No description provided for @changePasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePasswordTitle;

  /// No description provided for @oldPassword.
  ///
  /// In en, this message translates to:
  /// **'Old Password'**
  String get oldPassword;

  /// No description provided for @deleteAccountPermanentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your\naccount permanently?'**
  String get deleteAccountPermanentConfirm;

  /// No description provided for @createListingFromAction.
  ///
  /// In en, this message translates to:
  /// **'Create a new listing from this action.'**
  String get createListingFromAction;

  /// No description provided for @profileSettingsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Profile and settings will appear here.'**
  String get profileSettingsPlaceholder;

  /// No description provided for @favourite.
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get favourite;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @failedToLoadNotifications.
  ///
  /// In en, this message translates to:
  /// **'Failed to load notifications'**
  String get failedToLoadNotifications;

  /// No description provided for @failedToMarkNotificationRead.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark notification as read'**
  String get failedToMarkNotificationRead;

  /// No description provided for @failedToMarkAllNotificationsRead.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark all notifications as read'**
  String get failedToMarkAllNotificationsRead;

  /// No description provided for @chatHistoryTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out while loading chat history.'**
  String get chatHistoryTimeout;

  /// No description provided for @aiTooSlow.
  ///
  /// In en, this message translates to:
  /// **'The AI is taking too long to respond. Please try again later.'**
  String get aiTooSlow;

  /// No description provided for @aiEmptyResponse.
  ///
  /// In en, this message translates to:
  /// **'I received an empty response. Could you try rephrasing that?'**
  String get aiEmptyResponse;

  /// No description provided for @failedToLoadAppReviews.
  ///
  /// In en, this message translates to:
  /// **'Failed to load app reviews'**
  String get failedToLoadAppReviews;

  /// No description provided for @supportRequestTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out due to slow internet connection.'**
  String get supportRequestTimeout;

  /// No description provided for @onboardingComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Onboarding Screen (Coming Soon)'**
  String get onboardingComingSoon;

  /// No description provided for @profileComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Profile Screen (Coming Soon)'**
  String get profileComingSoon;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Route not found'**
  String get routeNotFound;

  /// No description provided for @mediaProcessingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Media processing was cancelled.'**
  String get mediaProcessingCancelled;

  /// No description provided for @conditionLikeNew.
  ///
  /// In en, this message translates to:
  /// **'LIKE NEW'**
  String get conditionLikeNew;

  /// No description provided for @conditionRefurbished.
  ///
  /// In en, this message translates to:
  /// **'REFURBISHED'**
  String get conditionRefurbished;

  /// No description provided for @conditionOpenBox.
  ///
  /// In en, this message translates to:
  /// **'OPEN BOX'**
  String get conditionOpenBox;

  /// No description provided for @conditionForParts.
  ///
  /// In en, this message translates to:
  /// **'FOR PARTS'**
  String get conditionForParts;

  /// No description provided for @timeYearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}y ago'**
  String timeYearsAgo(int n);

  /// No description provided for @timeMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}mo ago'**
  String timeMonthsAgo(int n);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}d ago'**
  String timeDaysAgo(int n);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}h ago'**
  String timeHoursAgo(int n);

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n}m ago'**
  String timeMinutesAgo(int n);

  /// No description provided for @allLocations.
  ///
  /// In en, this message translates to:
  /// **'All Locations'**
  String get allLocations;

  /// No description provided for @locationDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location Disabled'**
  String get locationDisabled;

  /// No description provided for @selectLocation.
  ///
  /// In en, this message translates to:
  /// **'Select Location'**
  String get selectLocation;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission Denied'**
  String get permissionDenied;

  /// No description provided for @permissionDeniedForever.
  ///
  /// In en, this message translates to:
  /// **'Permission Denied Forever'**
  String get permissionDeniedForever;

  /// No description provided for @locationNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Location Not Available'**
  String get locationNotAvailable;

  /// No description provided for @unknownLocation.
  ///
  /// In en, this message translates to:
  /// **'Unknown Location'**
  String get unknownLocation;

  /// No description provided for @detectingLocation.
  ///
  /// In en, this message translates to:
  /// **'Detecting location...'**
  String get detectingLocation;

  /// No description provided for @fetchingLocation.
  ///
  /// In en, this message translates to:
  /// **'Fetching location...'**
  String get fetchingLocation;

  /// No description provided for @itemFallback.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get itemFallback;

  /// No description provided for @priceOnRequest.
  ///
  /// In en, this message translates to:
  /// **'Price on Request'**
  String get priceOnRequest;

  /// No description provided for @pakistan.
  ///
  /// In en, this message translates to:
  /// **'Pakistan'**
  String get pakistan;

  /// No description provided for @noItemsInCategory.
  ///
  /// In en, this message translates to:
  /// **'No items in \"{category}\"'**
  String noItemsInCategory(String category);

  /// No description provided for @checkBackLater.
  ///
  /// In en, this message translates to:
  /// **'Check back later for new listings.'**
  String get checkBackLater;

  /// No description provided for @seller.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get seller;

  /// No description provided for @shareListingText.
  ///
  /// In en, this message translates to:
  /// **'📱 Check out this listing on Sell It!\n\n🔥 Item: {title}\n💰 Price: {price}\n✨ Condition: {condition}\n\nTap the link below to view it in the app:\n{link}\n\nOr download the Sell It app from the App Store or Google Play to view more details and contact the seller!'**
  String shareListingText(
    String title,
    String price,
    String condition,
    String link,
  );

  /// No description provided for @shareListingShortText.
  ///
  /// In en, this message translates to:
  /// **'📱 Check out this listing on Sell It!\n\n🔥 Item: {title}\n💰 Price: {price}\n✨ Condition: {condition}\n\nTap the link to view: {link}'**
  String shareListingShortText(
    String title,
    String price,
    String condition,
    String link,
  );

  /// No description provided for @shareListingEmailSubject.
  ///
  /// In en, this message translates to:
  /// **'Check out this listing on Sell It: {title}'**
  String shareListingEmailSubject(String title);

  /// No description provided for @cannotChatOwnListing.
  ///
  /// In en, this message translates to:
  /// **'You cannot start a chat on your own listing.'**
  String get cannotChatOwnListing;

  /// No description provided for @searchForProducts.
  ///
  /// In en, this message translates to:
  /// **'Search for products'**
  String get searchForProducts;

  /// No description provided for @advertiseYourCompanyOnSellIt.
  ///
  /// In en, this message translates to:
  /// **'Advertise Your\nCompany On Sell It'**
  String get advertiseYourCompanyOnSellIt;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @resetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset All'**
  String get resetAll;

  /// No description provided for @noPlacesFound.
  ///
  /// In en, this message translates to:
  /// **'No places found'**
  String get noPlacesFound;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See All'**
  String get seeAll;

  /// No description provided for @memberSinceListings.
  ///
  /// In en, this message translates to:
  /// **'Member since {date} • {count} listings'**
  String memberSinceListings(String date, int count);

  /// No description provided for @showPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Show phone number'**
  String get showPhoneNumber;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied to clipboard!'**
  String get linkCopied;

  /// No description provided for @filterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get filterAny;

  /// No description provided for @filterNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get filterNew;

  /// No description provided for @filterUsed.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get filterUsed;

  /// No description provided for @filterToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get filterToday;

  /// No description provided for @filterThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get filterThisWeek;

  /// No description provided for @filterThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get filterThisMonth;

  /// No description provided for @filterAnywhere.
  ///
  /// In en, this message translates to:
  /// **'Anywhere'**
  String get filterAnywhere;

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(int km);

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewest;

  /// No description provided for @sortPriceLow.
  ///
  /// In en, this message translates to:
  /// **'Price: Low to High'**
  String get sortPriceLow;

  /// No description provided for @sortPriceHigh.
  ///
  /// In en, this message translates to:
  /// **'Price: High to Low'**
  String get sortPriceHigh;

  /// No description provided for @sortNearest.
  ///
  /// In en, this message translates to:
  /// **'Nearest to me'**
  String get sortNearest;

  /// No description provided for @sortMostViewed.
  ///
  /// In en, this message translates to:
  /// **'Most viewed'**
  String get sortMostViewed;

  /// No description provided for @sortTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get sortTrending;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortPrefix.
  ///
  /// In en, this message translates to:
  /// **'Sort: '**
  String get sortPrefix;

  /// No description provided for @locationServicesDisabledSort.
  ///
  /// In en, this message translates to:
  /// **'Location services are disabled. Cannot sort by nearest.'**
  String get locationServicesDisabledSort;

  /// No description provided for @locationPermsDeniedSort.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are denied. Cannot sort by nearest.'**
  String get locationPermsDeniedSort;

  /// No description provided for @locationPermsPermDeniedSort.
  ///
  /// In en, this message translates to:
  /// **'Location permissions are permanently denied. Cannot sort by nearest.'**
  String get locationPermsPermDeniedSort;

  /// No description provided for @failedToGetLocation.
  ///
  /// In en, this message translates to:
  /// **'Failed to get location: {error}'**
  String failedToGetLocation(String error);

  /// No description provided for @failedToLoadSearchResults.
  ///
  /// In en, this message translates to:
  /// **'Failed to load search results'**
  String get failedToLoadSearchResults;

  /// No description provided for @filters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @conditionSection.
  ///
  /// In en, this message translates to:
  /// **'CONDITION'**
  String get conditionSection;

  /// No description provided for @postedSection.
  ///
  /// In en, this message translates to:
  /// **'POSTED'**
  String get postedSection;

  /// No description provided for @locationSection.
  ///
  /// In en, this message translates to:
  /// **'LOCATION'**
  String get locationSection;

  /// No description provided for @priceRangeSection.
  ///
  /// In en, this message translates to:
  /// **'PRICE RANGE'**
  String get priceRangeSection;

  /// No description provided for @featuredListings.
  ///
  /// In en, this message translates to:
  /// **'Featured listings'**
  String get featuredListings;

  /// No description provided for @trendingListings.
  ///
  /// In en, this message translates to:
  /// **'Trending listings'**
  String get trendingListings;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @recentSearch.
  ///
  /// In en, this message translates to:
  /// **'RECENT SEARCH'**
  String get recentSearch;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @browseCategories.
  ///
  /// In en, this message translates to:
  /// **'BROWSE CATEGORIES'**
  String get browseCategories;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @noResultsFoundFor.
  ///
  /// In en, this message translates to:
  /// **'No results found for '**
  String get noResultsFoundFor;

  /// No description provided for @tryClearingFilters.
  ///
  /// In en, this message translates to:
  /// **', try clearing the filters or changing the search term'**
  String get tryClearingFilters;

  /// No description provided for @currencyRsPrefix.
  ///
  /// In en, this message translates to:
  /// **'Rs '**
  String get currencyRsPrefix;

  /// No description provided for @setPrice.
  ///
  /// In en, this message translates to:
  /// **'Set Price'**
  String get setPrice;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply Filters'**
  String get applyFilters;

  /// No description provided for @minRs.
  ///
  /// In en, this message translates to:
  /// **'Min - Rs'**
  String get minRs;

  /// No description provided for @maxRs.
  ///
  /// In en, this message translates to:
  /// **'Max - Rs'**
  String get maxRs;

  /// No description provided for @maxDash.
  ///
  /// In en, this message translates to:
  /// **'Max - '**
  String get maxDash;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @shareProductText.
  ///
  /// In en, this message translates to:
  /// **'Check out this amazing product: {title} for {price} on Sell It!\n\nTap the link below to view it in the app:\n{link}'**
  String shareProductText(String title, String price, String link);

  /// No description provided for @shareListingNoConditionText.
  ///
  /// In en, this message translates to:
  /// **'📱 Check out this listing on Sell It!\n\n🔥 Item: {title}\n💰 Price: {price}\n\nTap the link to view: {link}'**
  String shareListingNoConditionText(String title, String price, String link);

  /// No description provided for @fieldBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get fieldBrand;

  /// No description provided for @fieldModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get fieldModel;

  /// No description provided for @fieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// No description provided for @fieldYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get fieldYear;

  /// No description provided for @fieldProcessor.
  ///
  /// In en, this message translates to:
  /// **'Processor'**
  String get fieldProcessor;

  /// No description provided for @fieldMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get fieldMemory;

  /// No description provided for @fieldStorage.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get fieldStorage;

  /// No description provided for @fieldCondition.
  ///
  /// In en, this message translates to:
  /// **'Condition'**
  String get fieldCondition;

  /// No description provided for @showLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get showLess;

  /// No description provided for @showAllFields.
  ///
  /// In en, this message translates to:
  /// **'Show all {count} fields'**
  String showAllFields(int count);

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @noRecommendedAds.
  ///
  /// In en, this message translates to:
  /// **'No recommended ads'**
  String get noRecommendedAds;

  /// No description provided for @recommendedForYou.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommendedForYou;

  /// No description provided for @reportAd.
  ///
  /// In en, this message translates to:
  /// **'Report Ad'**
  String get reportAd;

  /// No description provided for @memberSinceDotListings.
  ///
  /// In en, this message translates to:
  /// **'Member since {date} · {count} listings'**
  String memberSinceDotListings(String date, int count);

  /// No description provided for @offerRs.
  ///
  /// In en, this message translates to:
  /// **'Offer: Rs {amount}'**
  String offerRs(String amount);

  /// No description provided for @voiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceNote;

  /// No description provided for @signInToStartChat.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to start a chat.'**
  String get signInToStartChat;

  /// No description provided for @sessionExpiredSignInToChat.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in to chat.'**
  String get sessionExpiredSignInToChat;

  /// No description provided for @cannotReplyConversation.
  ///
  /// In en, this message translates to:
  /// **'You cannot reply to this conversation'**
  String get cannotReplyConversation;

  /// No description provided for @youBlockedUser.
  ///
  /// In en, this message translates to:
  /// **'You blocked this user'**
  String get youBlockedUser;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @failedToDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete message.'**
  String get failedToDeleteMessage;

  /// No description provided for @failedToDeleteChat.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete chat.'**
  String get failedToDeleteChat;

  /// No description provided for @onlineNow.
  ///
  /// In en, this message translates to:
  /// **'Online now'**
  String get onlineNow;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @lastSeenAt.
  ///
  /// In en, this message translates to:
  /// **'Last seen at {time}'**
  String lastSeenAt(String time);

  /// No description provided for @lastSeenRaw.
  ///
  /// In en, this message translates to:
  /// **'Last seen {time}'**
  String lastSeenRaw(String time);

  /// No description provided for @quickReplyAvailable.
  ///
  /// In en, this message translates to:
  /// **'Is this still available? 👋'**
  String get quickReplyAvailable;

  /// No description provided for @quickReplyLowerPrice.
  ///
  /// In en, this message translates to:
  /// **'Can you lower the price?'**
  String get quickReplyLowerPrice;

  /// No description provided for @quickReplyPickUpToday.
  ///
  /// In en, this message translates to:
  /// **'I can pick it up today'**
  String get quickReplyPickUpToday;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @errorGettingLocation.
  ///
  /// In en, this message translates to:
  /// **'Error getting location: {error}'**
  String errorGettingLocation(String error);

  /// No description provided for @yourOffer.
  ///
  /// In en, this message translates to:
  /// **'Your Offer'**
  String get yourOffer;

  /// No description provided for @offerReceived.
  ///
  /// In en, this message translates to:
  /// **'Offer Received'**
  String get offerReceived;

  /// No description provided for @askingPrice.
  ///
  /// In en, this message translates to:
  /// **'Asking Price'**
  String get askingPrice;

  /// No description provided for @listedAt.
  ///
  /// In en, this message translates to:
  /// **'Listed at {price}'**
  String listedAt(String price);

  /// No description provided for @ofAsking.
  ///
  /// In en, this message translates to:
  /// **' · {percentage} of asking'**
  String ofAsking(String percentage);

  /// No description provided for @couldNotLaunchMapsShort.
  ///
  /// In en, this message translates to:
  /// **'Could not launch Maps.'**
  String get couldNotLaunchMapsShort;

  /// No description provided for @reportInappropriatePicture.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate profile picture'**
  String get reportInappropriatePicture;

  /// No description provided for @reportThreatening.
  ///
  /// In en, this message translates to:
  /// **'This user is threatening me'**
  String get reportThreatening;

  /// No description provided for @reportInsulting.
  ///
  /// In en, this message translates to:
  /// **'This user is insulting me'**
  String get reportInsulting;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportSpam;

  /// No description provided for @reportFraud.
  ///
  /// In en, this message translates to:
  /// **'Fraud'**
  String get reportFraud;

  /// No description provided for @reportPossibleScam.
  ///
  /// In en, this message translates to:
  /// **'Possible scam'**
  String get reportPossibleScam;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportOther;

  /// No description provided for @failedToSubmitReport.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit report.'**
  String get failedToSubmitReport;

  /// No description provided for @reportThisAd.
  ///
  /// In en, this message translates to:
  /// **'Report this Ad'**
  String get reportThisAd;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get submitReport;

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @openInGoogleMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Google Maps'**
  String get openInGoogleMaps;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @selectChatToView.
  ///
  /// In en, this message translates to:
  /// **'Select a chat to view\nconversation'**
  String get selectChatToView;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @chatTimeNow.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get chatTimeNow;

  /// No description provided for @chatTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n}m'**
  String chatTimeMinutes(int n);

  /// No description provided for @chatTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{n}h'**
  String chatTimeHours(int n);

  /// No description provided for @chatTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{n}d'**
  String chatTimeDays(int n);

  /// No description provided for @chatsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} chats'**
  String chatsCount(int count);

  /// No description provided for @noConversationsYet.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get noConversationsYet;

  /// No description provided for @locationPermissionDeniedOrDisabled.
  ///
  /// In en, this message translates to:
  /// **'Location permission denied or services disabled.'**
  String get locationPermissionDeniedOrDisabled;

  /// No description provided for @shareLocation.
  ///
  /// In en, this message translates to:
  /// **'Share Location'**
  String get shareLocation;

  /// No description provided for @bestChance.
  ///
  /// In en, this message translates to:
  /// **'Best Chance'**
  String get bestChance;

  /// No description provided for @fairOffer.
  ///
  /// In en, this message translates to:
  /// **'Fair Offer'**
  String get fairOffer;

  /// No description provided for @lowOffer.
  ///
  /// In en, this message translates to:
  /// **'Low Offer'**
  String get lowOffer;

  /// No description provided for @makeAnOffer.
  ///
  /// In en, this message translates to:
  /// **'Make an Offer'**
  String get makeAnOffer;

  /// No description provided for @advertisement.
  ///
  /// In en, this message translates to:
  /// **'Advertisement'**
  String get advertisement;

  /// No description provided for @contactForPrice.
  ///
  /// In en, this message translates to:
  /// **'Contact for Price'**
  String get contactForPrice;

  /// No description provided for @viewAd.
  ///
  /// In en, this message translates to:
  /// **'View Ad'**
  String get viewAd;

  /// No description provided for @tabActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get tabActive;

  /// No description provided for @tabPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tabPending;

  /// No description provided for @tabRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tabRejected;

  /// No description provided for @tabInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get tabInactive;

  /// No description provided for @tabAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Analytics'**
  String get tabAnalytics;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get statusActive;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'PENDING'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'REJECTED'**
  String get statusRejected;

  /// No description provided for @statusInactive.
  ///
  /// In en, this message translates to:
  /// **'INACTIVE'**
  String get statusInactive;

  /// No description provided for @statusPaused.
  ///
  /// In en, this message translates to:
  /// **'PAUSED'**
  String get statusPaused;

  /// No description provided for @statusSold.
  ///
  /// In en, this message translates to:
  /// **'SOLD'**
  String get statusSold;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'DRAFT'**
  String get statusDraft;

  /// No description provided for @dayMon.
  ///
  /// In en, this message translates to:
  /// **'Mon'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In en, this message translates to:
  /// **'Tue'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In en, this message translates to:
  /// **'Wed'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In en, this message translates to:
  /// **'Thu'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In en, this message translates to:
  /// **'Fri'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In en, this message translates to:
  /// **'Sat'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In en, this message translates to:
  /// **'Sun'**
  String get daySun;

  /// No description provided for @noLocations.
  ///
  /// In en, this message translates to:
  /// **'No locations'**
  String get noLocations;

  /// No description provided for @noLocationShort.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get noLocationShort;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @adNotFound.
  ///
  /// In en, this message translates to:
  /// **'Ad not found'**
  String get adNotFound;

  /// No description provided for @failedToFetchAds.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch ads'**
  String get failedToFetchAds;

  /// No description provided for @failedToDeleteAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete ad'**
  String get failedToDeleteAd;

  /// No description provided for @failedToMarkSold.
  ///
  /// In en, this message translates to:
  /// **'Failed to mark ad as sold'**
  String get failedToMarkSold;

  /// No description provided for @adUpdatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ad updated successfully'**
  String get adUpdatedSuccess;

  /// No description provided for @failedToFetchAdDetails.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch ad details.'**
  String get failedToFetchAdDetails;

  /// No description provided for @adMarkedSold.
  ///
  /// In en, this message translates to:
  /// **'Ad marked as sold'**
  String get adMarkedSold;

  /// No description provided for @adPaused.
  ///
  /// In en, this message translates to:
  /// **'Ad paused'**
  String get adPaused;

  /// No description provided for @failedToPauseAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to pause ad'**
  String get failedToPauseAd;

  /// No description provided for @adReactivated.
  ///
  /// In en, this message translates to:
  /// **'Ad reactivated'**
  String get adReactivated;

  /// No description provided for @failedToReactivateAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to reactivate ad'**
  String get failedToReactivateAd;

  /// No description provided for @adDeleted.
  ///
  /// In en, this message translates to:
  /// **'Ad deleted'**
  String get adDeleted;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @imageStillUploading.
  ///
  /// In en, this message translates to:
  /// **'Please wait, image is still uploading...'**
  String get imageStillUploading;

  /// No description provided for @uploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Upload failed: {error}'**
  String uploadFailed(String error);

  /// No description provided for @noUploadUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not get an upload URL for the thumbnail.'**
  String get noUploadUrl;

  /// No description provided for @thumbnailSignMissing.
  ///
  /// In en, this message translates to:
  /// **'Thumbnail sign response is missing url/key.'**
  String get thumbnailSignMissing;

  /// No description provided for @sectionThumbnail.
  ///
  /// In en, this message translates to:
  /// **'THUMBNAIL'**
  String get sectionThumbnail;

  /// No description provided for @failedToLoadAdWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to load ad: {message}'**
  String failedToLoadAdWithMessage(String message);

  /// No description provided for @sectionTitle.
  ///
  /// In en, this message translates to:
  /// **'TITLE'**
  String get sectionTitle;

  /// No description provided for @enterTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Title'**
  String get enterTitle;

  /// No description provided for @sectionPrice.
  ///
  /// In en, this message translates to:
  /// **'PRICE'**
  String get sectionPrice;

  /// No description provided for @enterPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter Price'**
  String get enterPrice;

  /// No description provided for @sectionCondition.
  ///
  /// In en, this message translates to:
  /// **'CONDITION'**
  String get sectionCondition;

  /// No description provided for @sectionCategory.
  ///
  /// In en, this message translates to:
  /// **'CATEGORY'**
  String get sectionCategory;

  /// No description provided for @enterCategory.
  ///
  /// In en, this message translates to:
  /// **'Enter Category'**
  String get enterCategory;

  /// No description provided for @sectionDescription.
  ///
  /// In en, this message translates to:
  /// **'DESCRIPTION'**
  String get sectionDescription;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter Description'**
  String get enterDescription;

  /// No description provided for @sectionLocation.
  ///
  /// In en, this message translates to:
  /// **'LOCATION'**
  String get sectionLocation;

  /// No description provided for @sectionDetails.
  ///
  /// In en, this message translates to:
  /// **'DETAILS'**
  String get sectionDetails;

  /// No description provided for @addNewField.
  ///
  /// In en, this message translates to:
  /// **'Add new field'**
  String get addNewField;

  /// No description provided for @update.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// No description provided for @enterField.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String enterField(String label);

  /// No description provided for @goodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good Morning'**
  String get goodMorning;

  /// No description provided for @goodAfternoonPlain.
  ///
  /// In en, this message translates to:
  /// **'Good Afternoon'**
  String get goodAfternoonPlain;

  /// No description provided for @goodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good Evening'**
  String get goodEvening;

  /// No description provided for @basicBoost.
  ///
  /// In en, this message translates to:
  /// **'Basic Boost'**
  String get basicBoost;

  /// No description provided for @standardBoost.
  ///
  /// In en, this message translates to:
  /// **'Standard Boost'**
  String get standardBoost;

  /// No description provided for @featuredListing.
  ///
  /// In en, this message translates to:
  /// **'Featured Listing'**
  String get featuredListing;

  /// No description provided for @spotlight.
  ///
  /// In en, this message translates to:
  /// **'Spotlight'**
  String get spotlight;

  /// No description provided for @boostDaysUsers.
  ///
  /// In en, this message translates to:
  /// **'{days} days · ~{users} users'**
  String boostDaysUsers(int days, String users);

  /// No description provided for @searchRankingBoost.
  ///
  /// In en, this message translates to:
  /// **'Search ranking boost'**
  String get searchRankingBoost;

  /// No description provided for @featuredBadge.
  ///
  /// In en, this message translates to:
  /// **'Featured badge'**
  String get featuredBadge;

  /// No description provided for @emailNotification.
  ///
  /// In en, this message translates to:
  /// **'Email notification'**
  String get emailNotification;

  /// No description provided for @everythingInBasic.
  ///
  /// In en, this message translates to:
  /// **'Everything in Basic'**
  String get everythingInBasic;

  /// No description provided for @homepageExposure.
  ///
  /// In en, this message translates to:
  /// **'Homepage exposure'**
  String get homepageExposure;

  /// No description provided for @priorityListing.
  ///
  /// In en, this message translates to:
  /// **'Priority Listing'**
  String get priorityListing;

  /// No description provided for @everythingInStandard.
  ///
  /// In en, this message translates to:
  /// **'Everything in Standard'**
  String get everythingInStandard;

  /// No description provided for @topSearch.
  ///
  /// In en, this message translates to:
  /// **'Top Search'**
  String get topSearch;

  /// No description provided for @categorySpotlight.
  ///
  /// In en, this message translates to:
  /// **'Category Spotlight'**
  String get categorySpotlight;

  /// No description provided for @everythingInFeatured.
  ///
  /// In en, this message translates to:
  /// **'Everything in Featured'**
  String get everythingInFeatured;

  /// No description provided for @extraListingsToPost.
  ///
  /// In en, this message translates to:
  /// **'10 extra listing to post'**
  String get extraListingsToPost;

  /// No description provided for @dedicatedSupport.
  ///
  /// In en, this message translates to:
  /// **'Dedicated Support'**
  String get dedicatedSupport;

  /// No description provided for @chooseYourPackage.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Package'**
  String get chooseYourPackage;

  /// No description provided for @boostFor.
  ///
  /// In en, this message translates to:
  /// **'Boost for {price}'**
  String boostFor(String price);

  /// No description provided for @mostPopular.
  ///
  /// In en, this message translates to:
  /// **'MOST POPULAR'**
  String get mostPopular;

  /// No description provided for @policyViolation.
  ///
  /// In en, this message translates to:
  /// **'Policy Violation'**
  String get policyViolation;

  /// No description provided for @fixIssuesResubmit.
  ///
  /// In en, this message translates to:
  /// **'Fix the issues and resubmit.'**
  String get fixIssuesResubmit;

  /// No description provided for @adResubmitted.
  ///
  /// In en, this message translates to:
  /// **'Ad resubmitted successfully!'**
  String get adResubmitted;

  /// No description provided for @failedToResubmitAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to resubmit ad: {error}'**
  String failedToResubmitAd(String error);

  /// No description provided for @withdrawAd.
  ///
  /// In en, this message translates to:
  /// **'Withdraw Ad'**
  String get withdrawAd;

  /// No description provided for @withdrawAdConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to withdraw from\nthis Ad?'**
  String get withdrawAdConfirm;

  /// No description provided for @adWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Ad withdrawn successfully!'**
  String get adWithdrawn;

  /// No description provided for @failedToWithdrawAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to withdraw ad: {error}'**
  String failedToWithdrawAd(String error);

  /// No description provided for @failedToReactivateAdError.
  ///
  /// In en, this message translates to:
  /// **'Failed to reactivate ad: {error}'**
  String failedToReactivateAdError(String error);

  /// No description provided for @adDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Ad duplicated successfully!'**
  String get adDuplicated;

  /// No description provided for @failedToDuplicateAd.
  ///
  /// In en, this message translates to:
  /// **'Failed to duplicate ad'**
  String get failedToDuplicateAd;

  /// No description provided for @errorDuplicatingAd.
  ///
  /// In en, this message translates to:
  /// **'Error duplicating ad: {error}'**
  String errorDuplicatingAd(String error);

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteAdConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this\nAd?'**
  String get deleteAdConfirm;

  /// No description provided for @adDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ad deleted successfully!'**
  String get adDeletedSuccess;

  /// No description provided for @failedToDeleteAdError.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete ad: {error}'**
  String failedToDeleteAdError(String error);

  /// No description provided for @resubmit.
  ///
  /// In en, this message translates to:
  /// **'Resubmit'**
  String get resubmit;

  /// No description provided for @withdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get withdraw;

  /// No description provided for @noAdsYet.
  ///
  /// In en, this message translates to:
  /// **'No Ads Yet'**
  String get noAdsYet;

  /// No description provided for @startSellingToday.
  ///
  /// In en, this message translates to:
  /// **'Start selling today! Post your first listing\nand reach thousands of buyers.'**
  String get startSellingToday;

  /// No description provided for @myAdsCount.
  ///
  /// In en, this message translates to:
  /// **'My Ads ({count})'**
  String myAdsCount(int count);

  /// No description provided for @adsReviewedNotice.
  ///
  /// In en, this message translates to:
  /// **'Ads are reviewed within 2–6 hours. You\'ll get a notification when approved.'**
  String get adsReviewedNotice;

  /// No description provided for @fixIssuesArchiveNotice.
  ///
  /// In en, this message translates to:
  /// **'Fix the issues below and resubmit. Ads not resubmitted within 30 days will be archived.'**
  String get fixIssuesArchiveNotice;

  /// No description provided for @prohibitedItemFirearms.
  ///
  /// In en, this message translates to:
  /// **'Prohibited item — firearms accessories not allowed'**
  String get prohibitedItemFirearms;

  /// No description provided for @viewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'View this week'**
  String get viewThisWeek;

  /// No description provided for @fieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get fieldPrice;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @exampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. {example}'**
  String exampleHint(String example);

  /// No description provided for @fieldRam.
  ///
  /// In en, this message translates to:
  /// **'RAM'**
  String get fieldRam;

  /// No description provided for @fieldColor.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get fieldColor;

  /// No description provided for @fieldBatteryHealth.
  ///
  /// In en, this message translates to:
  /// **'Battery Health'**
  String get fieldBatteryHealth;

  /// No description provided for @fieldSimType.
  ///
  /// In en, this message translates to:
  /// **'SIM Type'**
  String get fieldSimType;

  /// No description provided for @fieldWarranty.
  ///
  /// In en, this message translates to:
  /// **'Warranty'**
  String get fieldWarranty;

  /// No description provided for @fieldPtaStatus.
  ///
  /// In en, this message translates to:
  /// **'PTA Status'**
  String get fieldPtaStatus;

  /// No description provided for @fieldAccessoriesIncluded.
  ///
  /// In en, this message translates to:
  /// **'Accessories Included'**
  String get fieldAccessoriesIncluded;

  /// No description provided for @fieldFuelType.
  ///
  /// In en, this message translates to:
  /// **'Fuel Type'**
  String get fieldFuelType;

  /// No description provided for @fieldTransmission.
  ///
  /// In en, this message translates to:
  /// **'Transmission'**
  String get fieldTransmission;

  /// No description provided for @fieldMileage.
  ///
  /// In en, this message translates to:
  /// **'Mileage / KM'**
  String get fieldMileage;

  /// No description provided for @fieldRegistrationCity.
  ///
  /// In en, this message translates to:
  /// **'Registration City'**
  String get fieldRegistrationCity;

  /// No description provided for @fieldAssembly.
  ///
  /// In en, this message translates to:
  /// **'Assembly'**
  String get fieldAssembly;

  /// No description provided for @fieldEngineCapacity.
  ///
  /// In en, this message translates to:
  /// **'Engine Capacity (cc)'**
  String get fieldEngineCapacity;

  /// No description provided for @fieldScreenSize.
  ///
  /// In en, this message translates to:
  /// **'Screen Size'**
  String get fieldScreenSize;

  /// No description provided for @fieldGraphicsCard.
  ///
  /// In en, this message translates to:
  /// **'Graphics Card'**
  String get fieldGraphicsCard;

  /// No description provided for @fieldMaterial.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get fieldMaterial;

  /// No description provided for @fieldConditionNote.
  ///
  /// In en, this message translates to:
  /// **'Condition Note'**
  String get fieldConditionNote;

  /// No description provided for @fieldIncludedAccessories.
  ///
  /// In en, this message translates to:
  /// **'Included Accessories'**
  String get fieldIncludedAccessories;

  /// No description provided for @fieldScreenCondition.
  ///
  /// In en, this message translates to:
  /// **'Screen Condition'**
  String get fieldScreenCondition;

  /// No description provided for @fieldBodyCondition.
  ///
  /// In en, this message translates to:
  /// **'Body Condition'**
  String get fieldBodyCondition;

  /// No description provided for @fieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// No description provided for @colorBlack.
  ///
  /// In en, this message translates to:
  /// **'Black'**
  String get colorBlack;

  /// No description provided for @colorWhite.
  ///
  /// In en, this message translates to:
  /// **'White'**
  String get colorWhite;

  /// No description provided for @colorSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get colorSilver;

  /// No description provided for @colorGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get colorGrey;

  /// No description provided for @colorSpaceGray.
  ///
  /// In en, this message translates to:
  /// **'Space Gray'**
  String get colorSpaceGray;

  /// No description provided for @colorGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get colorGold;

  /// No description provided for @colorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get colorBlue;

  /// No description provided for @colorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get colorGreen;

  /// No description provided for @colorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get colorPurple;

  /// No description provided for @colorRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get colorRed;

  /// No description provided for @colorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get colorBrown;

  /// No description provided for @valueBelow80.
  ///
  /// In en, this message translates to:
  /// **'Below 80%'**
  String get valueBelow80;

  /// No description provided for @valuePhysicalSim.
  ///
  /// In en, this message translates to:
  /// **'Physical SIM'**
  String get valuePhysicalSim;

  /// No description provided for @valueDualSim.
  ///
  /// In en, this message translates to:
  /// **'Dual SIM'**
  String get valueDualSim;

  /// No description provided for @valueEsimPhysicalSim.
  ///
  /// In en, this message translates to:
  /// **'eSIM + Physical SIM'**
  String get valueEsimPhysicalSim;

  /// No description provided for @valueDualEsim.
  ///
  /// In en, this message translates to:
  /// **'Dual eSIM'**
  String get valueDualEsim;

  /// No description provided for @valueUnderBrandWarranty.
  ///
  /// In en, this message translates to:
  /// **'Under Brand Warranty'**
  String get valueUnderBrandWarranty;

  /// No description provided for @valueBrandWarranty.
  ///
  /// In en, this message translates to:
  /// **'Brand Warranty'**
  String get valueBrandWarranty;

  /// No description provided for @valueShopWarranty.
  ///
  /// In en, this message translates to:
  /// **'Shop Warranty'**
  String get valueShopWarranty;

  /// No description provided for @valueExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get valueExpired;

  /// No description provided for @valueNoWarranty.
  ///
  /// In en, this message translates to:
  /// **'No Warranty'**
  String get valueNoWarranty;

  /// No description provided for @valueApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get valueApproved;

  /// No description provided for @valueCpidApproved.
  ///
  /// In en, this message translates to:
  /// **'CPID Approved'**
  String get valueCpidApproved;

  /// No description provided for @valueBoxCharger.
  ///
  /// In en, this message translates to:
  /// **'Box & Charger'**
  String get valueBoxCharger;

  /// No description provided for @valueBoxOnly.
  ///
  /// In en, this message translates to:
  /// **'Box Only'**
  String get valueBoxOnly;

  /// No description provided for @valueChargerOnly.
  ///
  /// In en, this message translates to:
  /// **'Charger Only'**
  String get valueChargerOnly;

  /// No description provided for @valuePhoneOnly.
  ///
  /// In en, this message translates to:
  /// **'Phone Only'**
  String get valuePhoneOnly;

  /// No description provided for @valueOlder.
  ///
  /// In en, this message translates to:
  /// **'Older'**
  String get valueOlder;

  /// No description provided for @valuePetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get valuePetrol;

  /// No description provided for @valueDiesel.
  ///
  /// In en, this message translates to:
  /// **'Diesel'**
  String get valueDiesel;

  /// No description provided for @valueHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid'**
  String get valueHybrid;

  /// No description provided for @valueElectric.
  ///
  /// In en, this message translates to:
  /// **'Electric'**
  String get valueElectric;

  /// No description provided for @valueAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get valueAutomatic;

  /// No description provided for @valueManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get valueManual;

  /// No description provided for @cityLahore.
  ///
  /// In en, this message translates to:
  /// **'Lahore'**
  String get cityLahore;

  /// No description provided for @cityKarachi.
  ///
  /// In en, this message translates to:
  /// **'Karachi'**
  String get cityKarachi;

  /// No description provided for @cityIslamabad.
  ///
  /// In en, this message translates to:
  /// **'Islamabad'**
  String get cityIslamabad;

  /// No description provided for @cityRawalpindi.
  ///
  /// In en, this message translates to:
  /// **'Rawalpindi'**
  String get cityRawalpindi;

  /// No description provided for @valueUnregistered.
  ///
  /// In en, this message translates to:
  /// **'Un-registered'**
  String get valueUnregistered;

  /// No description provided for @valueLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get valueLocal;

  /// No description provided for @valueImported.
  ///
  /// In en, this message translates to:
  /// **'Imported'**
  String get valueImported;

  /// No description provided for @valueIntegrated.
  ///
  /// In en, this message translates to:
  /// **'Integrated'**
  String get valueIntegrated;

  /// No description provided for @valuePlastic.
  ///
  /// In en, this message translates to:
  /// **'Plastic'**
  String get valuePlastic;

  /// No description provided for @valueMetal.
  ///
  /// In en, this message translates to:
  /// **'Metal'**
  String get valueMetal;

  /// No description provided for @valueAluminum.
  ///
  /// In en, this message translates to:
  /// **'Aluminum'**
  String get valueAluminum;

  /// No description provided for @valueLeather.
  ///
  /// In en, this message translates to:
  /// **'Leather'**
  String get valueLeather;

  /// No description provided for @valueGlass.
  ///
  /// In en, this message translates to:
  /// **'Glass'**
  String get valueGlass;

  /// No description provided for @valueFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric'**
  String get valueFabric;

  /// No description provided for @valueWood.
  ///
  /// In en, this message translates to:
  /// **'Wood'**
  String get valueWood;

  /// No description provided for @valueLikeNewScratchless.
  ///
  /// In en, this message translates to:
  /// **'Like New / Scratchless'**
  String get valueLikeNewScratchless;

  /// No description provided for @valueMinorScratches.
  ///
  /// In en, this message translates to:
  /// **'Minor Scratches'**
  String get valueMinorScratches;

  /// No description provided for @valueNormalUsage.
  ///
  /// In en, this message translates to:
  /// **'Normal Usage Signs'**
  String get valueNormalUsage;

  /// No description provided for @valueBoxPacked.
  ///
  /// In en, this message translates to:
  /// **'Box Packed'**
  String get valueBoxPacked;

  /// No description provided for @valueCompleteBox.
  ///
  /// In en, this message translates to:
  /// **'Complete Box & Accessories'**
  String get valueCompleteBox;

  /// No description provided for @valueAccessoriesOnly.
  ///
  /// In en, this message translates to:
  /// **'Accessories Only'**
  String get valueAccessoriesOnly;

  /// No description provided for @valueDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Device/Item Only'**
  String get valueDeviceOnly;

  /// No description provided for @startingAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Starting analysis...'**
  String get startingAnalysis;

  /// No description provided for @progressStreamFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not connect to the progress stream.'**
  String get progressStreamFailed;

  /// No description provided for @finishingUp.
  ///
  /// In en, this message translates to:
  /// **'Finishing up...'**
  String get finishingUp;

  /// No description provided for @analyzing.
  ///
  /// In en, this message translates to:
  /// **'Analyzing...'**
  String get analyzing;

  /// No description provided for @failedToSaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Failed to save your changes'**
  String get failedToSaveChanges;

  /// No description provided for @videoProcessingFailed.
  ///
  /// In en, this message translates to:
  /// **'Video processing failed. Please re-record and try again.'**
  String get videoProcessingFailed;

  /// No description provided for @videoStillProcessing.
  ///
  /// In en, this message translates to:
  /// **'Video is still processing. Please try again shortly.'**
  String get videoStillProcessing;

  /// No description provided for @adPublishedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Ad published successfully'**
  String get adPublishedSuccess;

  /// No description provided for @failedToPublishListing.
  ///
  /// In en, this message translates to:
  /// **'Failed to publish the listing'**
  String get failedToPublishListing;

  /// No description provided for @uploadingAudioFrames.
  ///
  /// In en, this message translates to:
  /// **'Uploading audio & frames'**
  String get uploadingAudioFrames;

  /// No description provided for @processingCancelled.
  ///
  /// In en, this message translates to:
  /// **'Processing cancelled.'**
  String get processingCancelled;

  /// No description provided for @thumbnailStillUploading.
  ///
  /// In en, this message translates to:
  /// **'Still uploading the thumbnail — please wait a moment and try again.'**
  String get thumbnailStillUploading;

  /// No description provided for @previewListing.
  ///
  /// In en, this message translates to:
  /// **'Preview Listing'**
  String get previewListing;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publish;

  /// No description provided for @failedToAnalyzeVideo.
  ///
  /// In en, this message translates to:
  /// **'Failed to analyze video: {message}'**
  String failedToAnalyzeVideo(String message);

  /// No description provided for @analyzeVideo.
  ///
  /// In en, this message translates to:
  /// **'Analyze Video'**
  String get analyzeVideo;

  /// No description provided for @cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable or permission denied: {error}'**
  String cameraUnavailable(String error);

  /// No description provided for @galleryPermissionsDenied.
  ///
  /// In en, this message translates to:
  /// **'Gallery permissions denied. Please enable them in settings.'**
  String get galleryPermissionsDenied;

  /// No description provided for @pleaseAddThumbnail.
  ///
  /// In en, this message translates to:
  /// **'Please add a thumbnail'**
  String get pleaseAddThumbnail;

  /// No description provided for @notDetected.
  ///
  /// In en, this message translates to:
  /// **'Not Detected'**
  String get notDetected;

  /// No description provided for @suggestedPrice.
  ///
  /// In en, this message translates to:
  /// **'Suggested Price'**
  String get suggestedPrice;

  /// No description provided for @priceRs.
  ///
  /// In en, this message translates to:
  /// **'Rs {price}'**
  String priceRs(String price);

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Location not set'**
  String get locationNotSet;

  /// No description provided for @noDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get noDescriptionAvailable;

  /// No description provided for @noPhotosAvailable.
  ///
  /// In en, this message translates to:
  /// **'No photos available'**
  String get noPhotosAvailable;

  /// No description provided for @adPublishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your ad has been published'**
  String get adPublishedTitle;

  /// No description provided for @adPublishedBody.
  ///
  /// In en, this message translates to:
  /// **'Your listing is now live and visible\nto buyers across the app.'**
  String get adPublishedBody;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backToHome;

  /// No description provided for @aiExtractingDetails.
  ///
  /// In en, this message translates to:
  /// **'AI is extracting details'**
  String get aiExtractingDetails;

  /// No description provided for @extractionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Extraction completed'**
  String get extractionCompleted;

  /// No description provided for @secondsRemaining.
  ///
  /// In en, this message translates to:
  /// **'About {seconds} seconds remaining'**
  String secondsRemaining(int seconds);

  /// No description provided for @couldNotLoadVideo.
  ///
  /// In en, this message translates to:
  /// **'Could not load video'**
  String get couldNotLoadVideo;

  /// No description provided for @selectCity.
  ///
  /// In en, this message translates to:
  /// **'Select City'**
  String get selectCity;

  /// No description provided for @searchCityHint.
  ///
  /// In en, this message translates to:
  /// **'Search city...'**
  String get searchCityHint;

  /// No description provided for @regionNotSupported.
  ///
  /// In en, this message translates to:
  /// **'Region not supported'**
  String get regionNotSupported;

  /// No description provided for @uploadingMedia.
  ///
  /// In en, this message translates to:
  /// **'Uploading media…'**
  String get uploadingMedia;

  /// No description provided for @retryUpload.
  ///
  /// In en, this message translates to:
  /// **'Retry upload'**
  String get retryUpload;

  /// No description provided for @discardAdConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to discard this new ad you are creating?'**
  String get discardAdConfirm;

  /// No description provided for @loseEverythingAdded.
  ///
  /// In en, this message translates to:
  /// **'You\'ll lose everything you\'ve added to this ad so far.'**
  String get loseEverythingAdded;

  /// No description provided for @loseEverythingAddedBreak.
  ///
  /// In en, this message translates to:
  /// **'You\'ll lose everything you\'ve added to this\nad so far.'**
  String get loseEverythingAddedBreak;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @working.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get working;

  /// No description provided for @leaveAdCreation.
  ///
  /// In en, this message translates to:
  /// **'Leave ad creation?'**
  String get leaveAdCreation;

  /// No description provided for @invalidImageFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid file format. Only image files are supported.'**
  String get invalidImageFormat;

  /// No description provided for @unknownValue.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknownValue;

  /// No description provided for @noDescription.
  ///
  /// In en, this message translates to:
  /// **'No Description'**
  String get noDescription;

  /// No description provided for @thumbnailImageSection.
  ///
  /// In en, this message translates to:
  /// **'THUMBNAIL IMAGE'**
  String get thumbnailImageSection;

  /// No description provided for @addThumbnailImage.
  ///
  /// In en, this message translates to:
  /// **'Add Thumbnail Image'**
  String get addThumbnailImage;

  /// No description provided for @addDetailField.
  ///
  /// In en, this message translates to:
  /// **'Add Detail Field'**
  String get addDetailField;

  /// No description provided for @selectField.
  ///
  /// In en, this message translates to:
  /// **'Select Field'**
  String get selectField;

  /// No description provided for @customField.
  ///
  /// In en, this message translates to:
  /// **'+ Custom Field...'**
  String get customField;

  /// No description provided for @fieldNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Battery Health, Color'**
  String get fieldNameHint;

  /// No description provided for @enterFieldName.
  ///
  /// In en, this message translates to:
  /// **'Please enter field name'**
  String get enterFieldName;

  /// No description provided for @chooseFromSuggested.
  ///
  /// In en, this message translates to:
  /// **'Choose from suggested'**
  String get chooseFromSuggested;

  /// No description provided for @valueLabel.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get valueLabel;

  /// No description provided for @selectOption.
  ///
  /// In en, this message translates to:
  /// **'Select option'**
  String get selectOption;

  /// No description provided for @customValue.
  ///
  /// In en, this message translates to:
  /// **'+ Custom Value...'**
  String get customValue;

  /// No description provided for @enterCustomValue.
  ///
  /// In en, this message translates to:
  /// **'Enter custom value'**
  String get enterCustomValue;

  /// No description provided for @enterValuePlease.
  ///
  /// In en, this message translates to:
  /// **'Please enter value'**
  String get enterValuePlease;

  /// No description provided for @valueHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Value'**
  String get valueHint;

  /// No description provided for @selectOrEnterFieldName.
  ///
  /// In en, this message translates to:
  /// **'Please select or enter a field name'**
  String get selectOrEnterFieldName;

  /// No description provided for @selectOrEnterValue.
  ///
  /// In en, this message translates to:
  /// **'Please select or enter a value'**
  String get selectOrEnterValue;

  /// No description provided for @editFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {field}'**
  String editFieldTitle(String field);

  /// No description provided for @enterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get enterValue;

  /// No description provided for @createListing.
  ///
  /// In en, this message translates to:
  /// **'Create Listing'**
  String get createListing;

  /// No description provided for @preparingSecureUpload.
  ///
  /// In en, this message translates to:
  /// **'Preparing secure upload'**
  String get preparingSecureUpload;

  /// No description provided for @reviewDetails.
  ///
  /// In en, this message translates to:
  /// **'Review Details'**
  String get reviewDetails;

  /// No description provided for @dragDropVideo.
  ///
  /// In en, this message translates to:
  /// **'Drag & drop your video here'**
  String get dragDropVideo;

  /// No description provided for @addVideoPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Add one video up to 60 seconds and up to 10 photos—\nyou can select multiple files at once'**
  String get addVideoPhotosHint;

  /// No description provided for @browseFiles.
  ///
  /// In en, this message translates to:
  /// **'Browse files'**
  String get browseFiles;

  /// No description provided for @recordWithWebcam.
  ///
  /// In en, this message translates to:
  /// **'Record with webcam'**
  String get recordWithWebcam;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderPreferNotToSay.
  ///
  /// In en, this message translates to:
  /// **'Prefer not to say'**
  String get genderPreferNotToSay;

  /// No description provided for @selectGender.
  ///
  /// In en, this message translates to:
  /// **'Select Gender'**
  String get selectGender;

  /// No description provided for @failedToLoadProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile data'**
  String get failedToLoadProfile;

  /// No description provided for @failedToFetchMoreListings.
  ///
  /// In en, this message translates to:
  /// **'Failed to fetch more listings'**
  String get failedToFetchMoreListings;

  /// No description provided for @failedToLoadPublicProfile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load public profile data'**
  String get failedToLoadPublicProfile;

  /// No description provided for @setAsDefaultAddress.
  ///
  /// In en, this message translates to:
  /// **'Set as default address'**
  String get setAsDefaultAddress;

  /// No description provided for @failedToSaveAddress.
  ///
  /// In en, this message translates to:
  /// **'Failed to save address'**
  String get failedToSaveAddress;

  /// No description provided for @failedToUpdateAddress.
  ///
  /// In en, this message translates to:
  /// **'Failed to update address'**
  String get failedToUpdateAddress;

  /// No description provided for @noListingsFound.
  ///
  /// In en, this message translates to:
  /// **'No listings found'**
  String get noListingsFound;

  /// No description provided for @anErrorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get anErrorOccurred;

  /// No description provided for @inviteShareText.
  ///
  /// In en, this message translates to:
  /// **'Check out Sell It app! Invite your friends to buy and sell.\n\nOpen in app:\n{link}'**
  String inviteShareText(String link);

  /// No description provided for @buyMoreAdsPrice.
  ///
  /// In en, this message translates to:
  /// **'Buy 10 More Ads - Rs 1000'**
  String get buyMoreAdsPrice;

  /// No description provided for @goToSettingsBtn.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get goToSettingsBtn;

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get paymentFailed;

  /// No description provided for @paymentFailedBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t process your payment. No charge was made — please try again or use a different method.'**
  String get paymentFailedBody;

  /// No description provided for @errorCode.
  ///
  /// In en, this message translates to:
  /// **'Error code'**
  String get errorCode;

  /// No description provided for @retryPayment.
  ///
  /// In en, this message translates to:
  /// **'Retry Payment'**
  String get retryPayment;

  /// No description provided for @adLimitIncreased.
  ///
  /// In en, this message translates to:
  /// **'Ad limit increased!'**
  String get adLimitIncreased;

  /// No description provided for @adLimitIncreasedBody.
  ///
  /// In en, this message translates to:
  /// **'Your payment was successful and 10 ads have been added to your account.'**
  String get adLimitIncreasedBody;

  /// No description provided for @createAd.
  ///
  /// In en, this message translates to:
  /// **'Create Ad'**
  String get createAd;

  /// No description provided for @shareItemText.
  ///
  /// In en, this message translates to:
  /// **'Check out this item on Cell-It: {title} for {price}\n{link}'**
  String shareItemText(String title, String price, String link);

  /// No description provided for @couldNotLoadVideoFeed.
  ///
  /// In en, this message translates to:
  /// **'Could not load video feed'**
  String get couldNotLoadVideoFeed;

  /// No description provided for @videoFeed.
  ///
  /// In en, this message translates to:
  /// **'Video Feed'**
  String get videoFeed;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @noVideoAdsFound.
  ///
  /// In en, this message translates to:
  /// **'No Video Ads Found'**
  String get noVideoAdsFound;

  /// No description provided for @noVideoAdsBody.
  ///
  /// In en, this message translates to:
  /// **'There are currently no ads with video demonstrations available.'**
  String get noVideoAdsBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @deleteAddressBlockConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to block this\naddress?'**
  String get deleteAddressBlockConfirm;

  /// No description provided for @resultsHeader.
  ///
  /// In en, this message translates to:
  /// **'RESULTS'**
  String get resultsHeader;

  /// No description provided for @detectedBrooklyn.
  ///
  /// In en, this message translates to:
  /// **'Detected: Brooklyn, New York'**
  String get detectedBrooklyn;

  /// No description provided for @pleaseSelectRating.
  ///
  /// In en, this message translates to:
  /// **'Please select a rating'**
  String get pleaseSelectRating;

  /// No description provided for @confirmLogout.
  ///
  /// In en, this message translates to:
  /// **'Confirm Logout'**
  String get confirmLogout;

  /// No description provided for @aboutToLogout.
  ///
  /// In en, this message translates to:
  /// **'You\'re about to log out of your\naccount'**
  String get aboutToLogout;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @recommendedSave20.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED · SAVE 20%'**
  String get recommendedSave20;

  /// No description provided for @payViaWebsite.
  ///
  /// In en, this message translates to:
  /// **'Pay via website'**
  String get payViaWebsite;

  /// No description provided for @payViaWebsiteBody.
  ///
  /// In en, this message translates to:
  /// **'Complete your payment on our secure web page — no extra charges.'**
  String get payViaWebsiteBody;

  /// No description provided for @noExtraFees.
  ///
  /// In en, this message translates to:
  /// **'No extra fees'**
  String get noExtraFees;

  /// No description provided for @openPaymentPage.
  ///
  /// In en, this message translates to:
  /// **'Open Payment Page'**
  String get openPaymentPage;

  /// No description provided for @opensInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Opens in your browser · SSL encrypted'**
  String get opensInBrowser;

  /// No description provided for @payInApp.
  ///
  /// In en, this message translates to:
  /// **'Pay In-App'**
  String get payInApp;

  /// No description provided for @googleFee.
  ///
  /// In en, this message translates to:
  /// **'+20% GOOGLE FEE'**
  String get googleFee;

  /// No description provided for @appleFee.
  ///
  /// In en, this message translates to:
  /// **'+20% APPLE FEE'**
  String get appleFee;

  /// No description provided for @googleFeeNote.
  ///
  /// In en, this message translates to:
  /// **'Google requires a 20% fee on all in-app purchases - this is added to your total'**
  String get googleFeeNote;

  /// No description provided for @appleFeeNote.
  ///
  /// In en, this message translates to:
  /// **'Apple requires a 20% fee on all in-app purchases - this is added to your total'**
  String get appleFeeNote;

  /// No description provided for @basePrice.
  ///
  /// In en, this message translates to:
  /// **'Base Price'**
  String get basePrice;

  /// No description provided for @googleServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Google service fee (20%)'**
  String get googleServiceFee;

  /// No description provided for @appleServiceFee.
  ///
  /// In en, this message translates to:
  /// **'Apple service fee (20%)'**
  String get appleServiceFee;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payAmount(String amount);

  /// No description provided for @processedByGoogle.
  ///
  /// In en, this message translates to:
  /// **'Processed securely by Google Play'**
  String get processedByGoogle;

  /// No description provided for @processedByApple.
  ///
  /// In en, this message translates to:
  /// **'Processed securely by Apple'**
  String get processedByApple;

  /// No description provided for @reportSubmittedNoDot.
  ///
  /// In en, this message translates to:
  /// **'Report submitted successfully'**
  String get reportSubmittedNoDot;

  /// No description provided for @failedToSubmitReportNoDot.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit report'**
  String get failedToSubmitReportNoDot;

  /// No description provided for @profileSeeOthersView.
  ///
  /// In en, this message translates to:
  /// **'See how others view your profile'**
  String get profileSeeOthersView;

  /// No description provided for @videoFeedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watch video ads in full-screen feed'**
  String get videoFeedSubtitle;

  /// No description provided for @adsLeftTitle.
  ///
  /// In en, this message translates to:
  /// **'Ads Left'**
  String get adsLeftTitle;

  /// No description provided for @feedbackSubtitleShort.
  ///
  /// In en, this message translates to:
  /// **'Take a moment to let us know how we\'re doing'**
  String get feedbackSubtitleShort;

  /// No description provided for @helpSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help center and legal terms'**
  String get helpSupportSubtitle;

  /// No description provided for @userEmailPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'user@example.com'**
  String get userEmailPlaceholder;

  /// No description provided for @chatbot.
  ///
  /// In en, this message translates to:
  /// **'Chatbot'**
  String get chatbot;

  /// No description provided for @contactForm.
  ///
  /// In en, this message translates to:
  /// **'Contact Form'**
  String get contactForm;

  /// No description provided for @chatbotWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome, how may i help you?'**
  String get chatbotWelcome;

  /// No description provided for @chatbotSampleUser.
  ///
  /// In en, this message translates to:
  /// **'Hello, I\'m facing a problem in iPhone 17 Pro, I was wondering how much time would it take to fix'**
  String get chatbotSampleUser;

  /// No description provided for @chatbotSampleReply.
  ///
  /// In en, this message translates to:
  /// **'Can you share more info about it?'**
  String get chatbotSampleReply;

  /// No description provided for @writeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Write your message'**
  String get writeYourMessage;

  /// No description provided for @enterAddressDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter your address and contact details'**
  String get enterAddressDetails;

  /// No description provided for @enterNameHomeOffice.
  ///
  /// In en, this message translates to:
  /// **'Enter your name (e.g. Home, Office)'**
  String get enterNameHomeOffice;

  /// No description provided for @enterStreetAddress.
  ///
  /// In en, this message translates to:
  /// **'Enter street / building address'**
  String get enterStreetAddress;

  /// No description provided for @cityAreaSpaced.
  ///
  /// In en, this message translates to:
  /// **'City / Area'**
  String get cityAreaSpaced;

  /// No description provided for @selectCityAreaSpaced.
  ///
  /// In en, this message translates to:
  /// **'Select city / area'**
  String get selectCityAreaSpaced;

  /// No description provided for @saveAddress.
  ///
  /// In en, this message translates to:
  /// **'Save Address'**
  String get saveAddress;

  /// No description provided for @noAddressesMatch.
  ///
  /// In en, this message translates to:
  /// **'No addresses match \"{query}\"'**
  String noAddressesMatch(String query);

  /// No description provided for @noAddressesFoundShort.
  ///
  /// In en, this message translates to:
  /// **'No addresses found'**
  String get noAddressesFoundShort;

  /// No description provided for @setNewSecurePassword.
  ///
  /// In en, this message translates to:
  /// **'Set a new secure password for your account'**
  String get setNewSecurePassword;

  /// No description provided for @savePassword.
  ///
  /// In en, this message translates to:
  /// **'Save Password'**
  String get savePassword;

  /// No description provided for @updateAddressDetails.
  ///
  /// In en, this message translates to:
  /// **'Update your address details'**
  String get updateAddressDetails;

  /// No description provided for @updateAddress.
  ///
  /// In en, this message translates to:
  /// **'Update Address'**
  String get updateAddress;

  /// No description provided for @pleaseEnterFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter full name'**
  String get pleaseEnterFullName;

  /// No description provided for @appleConnectSubtitleSellIt.
  ///
  /// In en, this message translates to:
  /// **'Connect your Sell It account to your apple account for simplicity and ease'**
  String get appleConnectSubtitleSellIt;

  /// No description provided for @noResultsForQuery.
  ///
  /// In en, this message translates to:
  /// **'No results found for \"{query}\"'**
  String noResultsForQuery(String query);

  /// No description provided for @enterYourFeedback.
  ///
  /// In en, this message translates to:
  /// **'Please enter your feedback'**
  String get enterYourFeedback;

  /// No description provided for @feedbackThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your feedback has been submitted.'**
  String get feedbackThanks;

  /// No description provided for @failedToSubmitFeedback.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit feedback: {error}'**
  String failedToSubmitFeedback(String error);

  /// No description provided for @feedbackSubtitleTablet.
  ///
  /// In en, this message translates to:
  /// **'Your opinion matters. Share your feedback to help us improve'**
  String get feedbackSubtitleTablet;

  /// No description provided for @takeActionSecurity.
  ///
  /// In en, this message translates to:
  /// **'Take action on account security and privacy'**
  String get takeActionSecurity;

  /// No description provided for @changeAccountPassword.
  ///
  /// In en, this message translates to:
  /// **'Change your account password'**
  String get changeAccountPassword;

  /// No description provided for @deleteAccountPermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently'**
  String get deleteAccountPermanently;

  /// No description provided for @deleteAccountUndone.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account?\nThis action cannot be undone.'**
  String get deleteAccountUndone;

  /// No description provided for @notificationsSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications Settings'**
  String get notificationsSettingsTitle;

  /// No description provided for @manageNotifications.
  ///
  /// In en, this message translates to:
  /// **'Manage what notifications you receive'**
  String get manageNotifications;

  /// No description provided for @profileNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Profile not available'**
  String get profileNotAvailable;

  /// No description provided for @faq1Question.
  ///
  /// In en, this message translates to:
  /// **'How fast can I start selling on the platform?'**
  String get faq1Question;

  /// No description provided for @faq1Answer.
  ///
  /// In en, this message translates to:
  /// **'Most sellers can set up their profile and list their first products within an hour. Custom setups or verification may take a little longer.'**
  String get faq1Answer;

  /// No description provided for @faq2Question.
  ///
  /// In en, this message translates to:
  /// **'What support do I get as a seller?'**
  String get faq2Question;

  /// No description provided for @faq2Answer.
  ///
  /// In en, this message translates to:
  /// **'We offer 24/7 dedicated support via chat and email for all sellers, along with a comprehensive knowledge base.'**
  String get faq2Answer;

  /// No description provided for @faq3Question.
  ///
  /// In en, this message translates to:
  /// **'Can I track my sales and customer activity?'**
  String get faq3Question;

  /// No description provided for @faq3Answer.
  ///
  /// In en, this message translates to:
  /// **'Yes, you have access to a complete dashboard with analytics covering sales, views, and customer interactions.'**
  String get faq3Answer;

  /// No description provided for @faq4Question.
  ///
  /// In en, this message translates to:
  /// **'What happens if my ad is not approved?'**
  String get faq4Question;

  /// No description provided for @faq4Answer.
  ///
  /// In en, this message translates to:
  /// **'You will receive detailed feedback on what needs to be changed. Once updated, you can resubmit for review.'**
  String get faq4Answer;

  /// No description provided for @faq5Question.
  ///
  /// In en, this message translates to:
  /// **'Do you support secure payments and delivery?'**
  String get faq5Question;

  /// No description provided for @faq5Answer.
  ///
  /// In en, this message translates to:
  /// **'Yes, we use industry-standard encryption for payments and automatically handle delivery and escrow securely.'**
  String get faq5Answer;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'We respect your privacy and are committed to protecting your personal data. This privacy policy explains how we look after your personal data when you visit our application and tell you about your privacy rights and how the law protects you.\n\n1. Information We Collect\nWe may collect, use, store and transfer different kinds of personal data including Identity Data, Contact Data, Financial Data, and Transaction Data.\n\n2. How We Use Your Data\nWe only use your personal data when the law allows us to, such as to perform the contract with you, comply with legal obligations, or pursue our legitimate interests.'**
  String get privacyPolicyBody;

  /// No description provided for @termsOfUseBody.
  ///
  /// In en, this message translates to:
  /// **'By accessing or using Sell It, you agree to be bound by these terms. If you disagree with any part of the terms, you may not access the service.\n\n1. Use License\nPermission is granted to temporarily use the materials for personal, non-commercial transitory viewing only.\n\n2. User Responsibilities\nYou are responsible for safeguarding your account details and for all activities that occur under your account.'**
  String get termsOfUseBody;

  /// No description provided for @disclaimerBody.
  ///
  /// In en, this message translates to:
  /// **'The information provided by Sell It is for general guidance and marketplace interaction only. While we endeavor to keep the platform secure and verified, all transactions and agreements between buyers and sellers are conducted at their own discretion.\n\nSell It does not guarantee the quality, safety, or legality of items advertised.'**
  String get disclaimerBody;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsOfUse.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get termsOfUse;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimer;

  /// No description provided for @lastUpdatedJan2026.
  ///
  /// In en, this message translates to:
  /// **'Last updated: January 2026'**
  String get lastUpdatedJan2026;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Attachment must be under 5MB.'**
  String get attachmentTooLarge;

  /// No description provided for @fillSubjectMessageBoth.
  ///
  /// In en, this message translates to:
  /// **'Please fill in both subject and message.'**
  String get fillSubjectMessageBoth;

  /// No description provided for @requestTimedOutTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please try again.'**
  String get requestTimedOutTryAgain;

  /// No description provided for @supportRequestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Support request submitted successfully!'**
  String get supportRequestSubmitted;

  /// No description provided for @failedToSubmitSupport.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit support request. Please try again.'**
  String get failedToSubmitSupport;

  /// No description provided for @noFaqMatchQuery.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find any articles matching \"{query}\". Try a different term or get in touch with us.'**
  String noFaqMatchQuery(String query);

  /// No description provided for @searchResultsCount.
  ///
  /// In en, this message translates to:
  /// **'Search Results ({count})'**
  String searchResultsCount(int count);

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// No description provided for @searchTopicsOrFaqs.
  ///
  /// In en, this message translates to:
  /// **'Search topics or FAQs...'**
  String get searchTopicsOrFaqs;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @helpFaq1Question.
  ///
  /// In en, this message translates to:
  /// **'How fast can I start selling on the platform?'**
  String get helpFaq1Question;

  /// No description provided for @helpFaq1Answer.
  ///
  /// In en, this message translates to:
  /// **'Most sellers can set up their AI marketplace profile and list their first products within an hour. Larger AI tools or custom integrations may take a couple of days depending on setup complexity and verification requirements.'**
  String get helpFaq1Answer;

  /// No description provided for @helpFaq2Question.
  ///
  /// In en, this message translates to:
  /// **'What support do I get as a seller?'**
  String get helpFaq2Question;

  /// No description provided for @helpFaq2Answer.
  ///
  /// In en, this message translates to:
  /// **'We offer 24/7 dedicated support via chat and email for all sellers, along with a comprehensive knowledge base.'**
  String get helpFaq2Answer;

  /// No description provided for @helpFaq3Question.
  ///
  /// In en, this message translates to:
  /// **'Can I track my sales and customer activity?'**
  String get helpFaq3Question;

  /// No description provided for @helpFaq3Answer.
  ///
  /// In en, this message translates to:
  /// **'Yes, you have access to a complete dashboard with analytics covering sales, views, and customer interactions.'**
  String get helpFaq3Answer;

  /// No description provided for @helpFaq4Question.
  ///
  /// In en, this message translates to:
  /// **'What happens if my AI product is not approved?'**
  String get helpFaq4Question;

  /// No description provided for @helpFaq4Answer.
  ///
  /// In en, this message translates to:
  /// **'You will receive detailed feedback on what needs to be changed. Once updated, you can resubmit for review.'**
  String get helpFaq4Answer;

  /// No description provided for @helpFaq5Question.
  ///
  /// In en, this message translates to:
  /// **'What types of AI products can I sell?'**
  String get helpFaq5Question;

  /// No description provided for @helpFaq5Answer.
  ///
  /// In en, this message translates to:
  /// **'You can sell AI models, prompts, datasets, custom APIs, and AI-powered plugins or software.'**
  String get helpFaq5Answer;

  /// No description provided for @helpFaq6Question.
  ///
  /// In en, this message translates to:
  /// **'Do you support secure payments and digital delivery?'**
  String get helpFaq6Question;

  /// No description provided for @helpFaq6Answer.
  ///
  /// In en, this message translates to:
  /// **'Yes, we use industry-standard encryption for payments and automatically handle digital delivery securely.'**
  String get helpFaq6Answer;

  /// No description provided for @signUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUpTitle;

  /// No description provided for @continueWithGoogleCap.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogleCap;

  /// No description provided for @noMessagesStartChatting.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Start chatting!'**
  String get noMessagesStartChatting;

  /// No description provided for @chatBotTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat Bot'**
  String get chatBotTitle;

  /// No description provided for @promptListItem.
  ///
  /// In en, this message translates to:
  /// **'How do I list an item?'**
  String get promptListItem;

  /// No description provided for @promptFees.
  ///
  /// In en, this message translates to:
  /// **'What are the fees?'**
  String get promptFees;

  /// No description provided for @onlyJpgPng.
  ///
  /// In en, this message translates to:
  /// **'Only JPG and PNG formats are allowed.'**
  String get onlyJpgPng;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get somethingWentWrong;

  /// No description provided for @selectImageSource.
  ///
  /// In en, this message translates to:
  /// **'Select Image Source'**
  String get selectImageSource;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @todayHeader.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get todayHeader;

  /// No description provided for @yesterdayHeader.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterdayHeader;

  /// No description provided for @earlierHeader.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get earlierHeader;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @notificationsShowUpHere.
  ///
  /// In en, this message translates to:
  /// **'When you get notifications, they\'ll show up here'**
  String get notificationsShowUpHere;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @reasonMisleadingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Misleading or inaccurate photos'**
  String get reasonMisleadingPhotos;

  /// No description provided for @reasonWrongPrice.
  ///
  /// In en, this message translates to:
  /// **'Wrong price listed'**
  String get reasonWrongPrice;

  /// No description provided for @reasonAlreadySold.
  ///
  /// In en, this message translates to:
  /// **'Item already sold'**
  String get reasonAlreadySold;

  /// No description provided for @reasonSpamDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Spam or duplicate listing'**
  String get reasonSpamDuplicate;

  /// No description provided for @reasonProhibited.
  ///
  /// In en, this message translates to:
  /// **'Prohibited or illegal item'**
  String get reasonProhibited;

  /// No description provided for @pleaseEnterMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a message.'**
  String get pleaseEnterMessage;

  /// No description provided for @unsupportedDeepLink.
  ///
  /// In en, this message translates to:
  /// **'Unsupported deep link action: {action}'**
  String unsupportedDeepLink(String action);

  /// No description provided for @serverReturnedNoUrl.
  ///
  /// In en, this message translates to:
  /// **'Server returned no URL.'**
  String get serverReturnedNoUrl;

  /// No description provided for @noAudioTrack.
  ///
  /// In en, this message translates to:
  /// **'This video has no audio track.'**
  String get noAudioTrack;

  /// No description provided for @audioExtractFailed.
  ///
  /// In en, this message translates to:
  /// **'The audio track could not be extracted.'**
  String get audioExtractFailed;

  /// No description provided for @noFramesCaptured.
  ///
  /// In en, this message translates to:
  /// **'No frames could be captured from this video.'**
  String get noFramesCaptured;

  /// No description provided for @uploadingMediaPercent.
  ///
  /// In en, this message translates to:
  /// **'Uploading media files ({percent}%)'**
  String uploadingMediaPercent(int percent);

  /// No description provided for @uploadFailedFor.
  ///
  /// In en, this message translates to:
  /// **'Upload failed for {label} ({code})'**
  String uploadFailedFor(String label, String code);

  /// No description provided for @videoCouldNotBeProcessed.
  ///
  /// In en, this message translates to:
  /// **'The video could not be processed.'**
  String get videoCouldNotBeProcessed;

  /// No description provided for @videoNotFound.
  ///
  /// In en, this message translates to:
  /// **'The selected video could not be found.'**
  String get videoNotFound;

  /// No description provided for @fileNotVideo.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read as a video.'**
  String get fileNotVideo;

  /// No description provided for @noVideoTrack.
  ///
  /// In en, this message translates to:
  /// **'The selected file has no video track.'**
  String get noVideoTrack;

  /// No description provided for @videoDurationUnknown.
  ///
  /// In en, this message translates to:
  /// **'The duration of this video could not be determined.'**
  String get videoDurationUnknown;

  /// No description provided for @videoDimensionsUnknown.
  ///
  /// In en, this message translates to:
  /// **'The dimensions of this video could not be determined.'**
  String get videoDimensionsUnknown;

  /// No description provided for @stageReadingVideo.
  ///
  /// In en, this message translates to:
  /// **'Reading video'**
  String get stageReadingVideo;

  /// No description provided for @stageCompressingVideo.
  ///
  /// In en, this message translates to:
  /// **'Compressing video'**
  String get stageCompressingVideo;

  /// No description provided for @stageCapturingFrames.
  ///
  /// In en, this message translates to:
  /// **'Capturing frames'**
  String get stageCapturingFrames;

  /// No description provided for @stageExtractingAudio.
  ///
  /// In en, this message translates to:
  /// **'Extracting audio'**
  String get stageExtractingAudio;

  /// No description provided for @stageFinishingUp.
  ///
  /// In en, this message translates to:
  /// **'Finishing up'**
  String get stageFinishingUp;

  /// No description provided for @stageReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stageReady;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
