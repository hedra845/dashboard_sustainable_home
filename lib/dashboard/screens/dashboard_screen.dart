import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'challenges_screen.dart';
import 'overview_screen.dart';
import 'stories_screen.dart';
import 'educational_videos_screen.dart';
import 'quiz_questions_screen.dart';
import 'survey_questions_screen.dart';
import 'notifications_screen.dart';
import 'generic_table_screen.dart';
import 'support_chats_screen.dart';
import '../controllers/dashboard_controller.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());

    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          Obx(() => _buildSidebar(controller)),

          // Main Content Area
          Expanded(
            child: Column(
              children: [
                _buildHeader(controller),
                Expanded(
                  child: Obx(
                    () =>
                        _buildContent(controller, controller.selectedTab.value),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(DashboardController controller) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: controller.isSidebarCollapsed.value ? 80 : 250,
      color: const Color(0xFF1E1E2D),
      child: Column(
        children: [
          const SizedBox(height: 20),
          _buildSidebarHeader(controller),
          const SizedBox(height: 30),
          Expanded(
            child: ListView(
              children: [
                _buildSidebarItem(
                  controller,
                  DashboardTab.overview,
                  'Overview',
                  FontAwesomeIcons.chartLine,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.users,
                  'App Users',
                  FontAwesomeIcons.users,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.challenges,
                  'Challenges',
                  FontAwesomeIcons.trophy,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.educationalVideos,
                  'Educational Videos',
                  FontAwesomeIcons.video,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.stories,
                  'Stories',
                  FontAwesomeIcons.bookOpen,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.sdgGoals,
                  'SDG Goals',
                  FontAwesomeIcons.globe,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.quizQuestions,
                  'Quiz Questions',
                  FontAwesomeIcons.question,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.quizAnswers,
                  'Quiz Answers',
                  FontAwesomeIcons.solidCircleCheck,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.surveyQuestions,
                  'Survey Questions',
                  FontAwesomeIcons.listCheck,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.userSurveys,
                  'User Surveys',
                  FontAwesomeIcons.clipboardList,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.notifications,
                  'Notifications',
                  FontAwesomeIcons.bell,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.welcomeBanner,
                  'Welcome Banner',
                  FontAwesomeIcons.image,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.supportMessages,
                  'Support',
                  FontAwesomeIcons.headset,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.aboutUs,
                  'About Us',
                  FontAwesomeIcons.circleInfo,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.userActions,
                  'User Actions',
                  FontAwesomeIcons.bolt,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.appRating,
                  'App Rating',
                  FontAwesomeIcons.star,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.surveyQuestions2,
                  'Survey Questions 2',
                  FontAwesomeIcons.listCheck,
                ),
                _buildSidebarItem(
                  controller,
                  DashboardTab.userSurveys2,
                  'User Surveys 2',
                  FontAwesomeIcons.clipboardList,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarHeader(DashboardController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment:
            controller.isSidebarCollapsed.value
                ? MainAxisAlignment.center
                : MainAxisAlignment.spaceBetween,
        children: [
          if (!controller.isSidebarCollapsed.value)
            Text(
              'SUSTAINABLE',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          IconButton(
            icon: Icon(
              controller.isSidebarCollapsed.value
                  ? Icons.menu
                  : Icons.menu_open,
              color: Colors.white70,
            ),
            onPressed: controller.toggleSidebar,
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    DashboardController controller,
    DashboardTab tab,
    String title,
    IconData icon,
  ) {
    final isSelected = controller.selectedTab.value == tab;
    return InkWell(
      onTap: () => controller.changeTab(tab),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color:
              isSelected
                  ? Colors.blue.withValues(alpha: 0.1)
                  : Colors.transparent,
          border:
              isSelected
                  ? const Border(left: BorderSide(color: Colors.blue, width: 4))
                  : null,
        ),
        child: Row(
          mainAxisAlignment:
              controller.isSidebarCollapsed.value
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.blue : Colors.white60,
              size: 20,
            ),
            if (!controller.isSidebarCollapsed.value) ...[
              const SizedBox(width: 16),
              Text(
                title,
                style: GoogleFonts.poppins(
                  color: isSelected ? Colors.blue : Colors.white70,
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(DashboardController controller) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Obx(
            () => Text(
              controller.selectedTab.value.name.capitalizeFirst!,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
          const Spacer(),
          Obx(() {
            final isEn = controller.uiLanguage.value == 'en';
            return Row(
              children: [
                InkWell(
                  onTap: () => controller.setLanguage('en'),
                  child: Text(
                    'EN',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: isEn ? Colors.black87 : Colors.black45,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(Icons.language, size: 20),
                const SizedBox(width: 8),
                InkWell(
                  onTap: () => controller.setLanguage('ar'),
                  child: Text(
                    'AR',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.bold,
                      color: !isEn ? Colors.black87 : Colors.black45,
                    ),
                  ),
                ),
              ],
            );
          }),
          const SizedBox(width: 24),
          const CircleAvatar(
            backgroundColor: Colors.blue,
            child: Icon(Icons.person, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(DashboardController controller, DashboardTab tab) {
    switch (tab) {
      case DashboardTab.overview:
        return const OverviewScreen();
      case DashboardTab.users:
        return const GenericTableScreen(
          tableName: 'profiles',
          title: 'App Users',
        );
      case DashboardTab.challenges:
        return const ChallengesScreen();
      case DashboardTab.educationalVideos:
        return const EducationalVideosScreen();
      case DashboardTab.stories:
        return const StoriesScreen();
      case DashboardTab.sdgGoals:
        final isAr = controller.uiLanguage.value == 'ar';
        return GenericTableScreen(
          key: ValueKey('sdg_goals_${controller.uiLanguage.value}'),
          tableName: 'sdg_goals',
          title: 'SDG Goals',
          explicitColumns: [
            'id',
            isAr ? 'title_ar' : 'title_en',
            isAr ? 'subtitle_ar' : 'subtitle_en',
            'image_url',
            'created_at',
          ],
        );
      case DashboardTab.quizQuestions:
        return const QuizQuestionsScreen();
      case DashboardTab.quizAnswers:
        final isAr = controller.uiLanguage.value == 'ar';
        return GenericTableScreen(
          key: ValueKey('quiz_answers_${controller.uiLanguage.value}'),
          tableName: 'quiz_answers',
          title: 'Quiz Answers',
          readOnly: true,
          customSelect: '*, quiz_questions(question_ar, question_en)',
          explicitColumns: [
            'id',
            'user_id',
            isAr ? 'quiz_questions.question_ar' : 'quiz_questions.question_en',
            'selected_option_index',
            'is_correct',
            'created_at',
          ],
        );
      case DashboardTab.surveyQuestions:
        return const SurveyQuestionsScreen();
      case DashboardTab.userSurveys:
        return const GenericTableScreen(
          tableName: 'user_surveys',
          title: 'User Surveys',
          readOnly: true,
          explicitColumns: ['id', 'user_id', 'answers', 'created_at'],
        );
      case DashboardTab.notifications:
        return const NotificationsScreen();
      case DashboardTab.welcomeBanner:
        return const GenericTableScreen(
          tableName: 'welcome_banner',
          title: 'Welcome Banner',
        );
      case DashboardTab.supportMessages:
        return const SupportChatsScreen();
      case DashboardTab.aboutUs:
        return const GenericTableScreen(
          tableName: 'about_us',
          title: 'About Us',
        );
      case DashboardTab.userActions:
        return const GenericTableScreen(
          tableName: 'user_actions',
          title: 'User Actions',
          readOnly: true,
          explicitColumns: [
            'id',
            'user_id',
            'action_type',
            'co2_delta_kg',
            'waste_delta_kg',
            'meta',
            'created_at',
          ],
        );
      case DashboardTab.appRating:
        return const GenericTableScreen(
          tableName: 'app_evaluations',
          title: 'App Rating',
        );
      case DashboardTab.surveyQuestions2:
        return const GenericTableScreen(
          tableName: 'survey_questions2',
          title: 'Survey Questions 2',
        );
      case DashboardTab.userSurveys2:
        return const GenericTableScreen(
          tableName: 'user_surveys2',
          title: 'User Surveys 2',
          readOnly: true,
          explicitColumns: ['id', 'user_id', 'answers', 'created_at'],
        );
    }
  }
}
