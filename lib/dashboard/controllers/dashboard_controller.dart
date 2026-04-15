import 'package:get/get.dart';

enum DashboardTab {
  overview,
  users,
  challenges,
  educationalVideos,
  stories,
  sdgGoals,
  quizQuestions,
  quizAnswers,
  surveyQuestions,
  userSurveys,
  notifications,
  aboutUs,
  welcomeBanner,
  supportMessages,
  userActions,
  appRating,
  surveyQuestions2,
  userSurveys2,
}

class DashboardController extends GetxController {
  var selectedTab = DashboardTab.overview.obs;
  var isSidebarCollapsed = false.obs;
  var uiLanguage = 'en'.obs;

  void changeTab(DashboardTab tab) {
    selectedTab.value = tab;
  }

  void toggleSidebar() {
    isSidebarCollapsed.value = !isSidebarCollapsed.value;
  }

  void setLanguage(String code) {
    uiLanguage.value = code == 'ar' ? 'ar' : 'en';
  }
}
