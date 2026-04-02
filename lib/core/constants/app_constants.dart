class AppConstants {
  AppConstants._();

  //static const String baseUrl = 'http://192.168.0.63:8000/api';
  static const String baseUrl = 'https://bridgekwt.com/api';
  //static const String baseUrl = 'https://bridgelms.razinsoft.com/api';

  // Settings
  static const String systemSetting = '$baseUrl/system-setting';

  // Auth
  static const String loginUrl = '$baseUrl/login';
  static const String registrationUrl = '$baseUrl/register';
  static const String sendOTPUrl = '$baseUrl/send-otp';
  static const String verifyOTPUrl = '$baseUrl/validate-otp';
  static const String logOutUrl = '$baseUrl/logout';
  static const String updateProfile = '$baseUrl/profile/update';
  static const String checkUser = '$baseUrl/check-user';
  static const String socialLogin = '$baseUrl/social-login';
  static const String deleteAccount = '$baseUrl/profile/delete';

  //forgot password
  static const String resetPassword = '$baseUrl/reset-password';
  static const String validateResetPassword  = '$baseUrl/reset-password/validate';
  static const String updatePassword = '$baseUrl/update-password';

  // Academic info
  static const String academicInfoList = '$baseUrl/academic/list';
  static const String academicInfoStore = '$baseUrl/academic/store';

  static const String studentProgress = '$baseUrl/student/progress';

  // plan info
  static const String planList = '$baseUrl/plan/list';
  static const String purchasePlan = '$baseUrl/payment/initialize';

  // Teacher info
  static const String teacherList = '$baseUrl/instructor/list';
  static const String teacherDetails = '$baseUrl/instructor/show';
  static const String teacherRating = '$baseUrl/review';

  // subject info
  static const String subjectList = '$baseUrl/course/list';
  static const String semesterList = '$baseUrl/semester/list';

  // chapter and exam
  static const String chapterAndExamList = '$baseUrl/chapter/list';
  static const String startExam = '$baseUrl/exam/start';
  static const String submitExam = '$baseUrl/exam/submit';
  static const String startQuiz = '$baseUrl/quiz/start';
  static const String submitQuiz = '$baseUrl/quiz/submit';

  // manage profile
  static const String countryList = '$baseUrl/country/list';
  static const String cityList = '$baseUrl/state/list';
  static const String areaList = '$baseUrl/city/list';
  // address
  static const String addressStore = '$baseUrl/address/store';
  static const String addressList = '$baseUrl/address/list';
  static const String addressUpdate = '$baseUrl/address/update';
  static const String addressDelete = '$baseUrl/address/delete';

  static const String faqList = '$baseUrl/faq/list';
  static const String support = '$baseUrl/ticket/store';

  // Notification
  static const String notificationList = '$baseUrl/notification/list';
  static const String readNotification = '$baseUrl/notification/status/update';

  // Home
  static const String home = '$baseUrl/home/list';

  static const String subjectBasedTeacher = '$baseUrl/course/instructor';

  static const String lessonView = '$baseUrl/lesson/view';

  static const String downloadCertificate = '$baseUrl/certificate/download';
  static const String downloadCourseCertificate =
      '$baseUrl/certificate/course/download';

  static const String myCourses = '$baseUrl/enrolled-courses';

  // Shop
  static const String categoryList = '$baseUrl/category/list';
  static const String productList = '$baseUrl/product/list';
  static const String orderStore = '$baseUrl/order/store';
  static const String orderList = '$baseUrl/order/list';

  // Message
  static const String messageList = '$baseUrl/message/list';
  static const String sendMessage = '$baseUrl/message/store';
  static const String childList = '$baseUrl/child-list';

  // privacy policy
  static const String privacyPolicy = '$baseUrl/page/privacy-policy';
  static const String termsConditon = '$baseUrl/page/terms-and-conditions';

  // IAP verification
  static const String verifyPurchase = '$baseUrl/verify-purchase';

  //apply coupon
  static const String applyCoupon = '$baseUrl/coupon/validate';

  // Hive boxes
  static const String appSettingsBox = 'appSettings';
  static const String authBox = 'authBox';
  static const String cartBox = 'cartBox';
  
  // Hive keys
  static const String authToken = 'authToken';
  static const String userData = 'userData';
  static const String academinInfoData = 'academinInfoData';
  static const String hasViewedOnboarding = 'hasViewedOnboarding';
  static const String hasOTPVerified = 'hasOTPVerified';
  static const String hasChoosePlan = 'hasChoosePlan';
  static const String hasSubscription = 'hasSubscription';
  static const String hasParentLoggedIn = 'hasParentLoggedIn';
  static const String appLocal = 'appLocal';
  static const String isDarkTheme = 'isDarkTheme';
  static const String isChatEnabled = 'isChatEnabled';
}
