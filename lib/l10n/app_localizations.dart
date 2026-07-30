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
  /// **'Check out Cell IT app! Invite your friends to buy and sell.'**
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
  /// **' profile on Cell It! '**
  String get shareProfileSuffix;

  /// No description provided for @shareProfileFallback.
  ///
  /// In en, this message translates to:
  /// **'Check out this profile on Cell It! https://cellit.app'**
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
