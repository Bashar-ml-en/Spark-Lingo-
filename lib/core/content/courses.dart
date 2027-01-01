/// The courses in this app, as target-learner language. The same list as the
/// files in assets/content (test/app/chosen_course_test.dart).
const shippedCourses = ['tr-en'];

String learnedLanguage(String courseId) => courseId.split('-').first;
String spokenLanguage(String courseId) => courseId.split('-').last;

/// What the speakers of each launch language call it: a learner finds their
/// own language even when the interface is in another.
const nativeLanguageNames = {
  'en': 'English',
  'es': 'Español',
  'pt': 'Português',
  'fr': 'Français',
  'it': 'Italiano',
  'de': 'Deutsch',
  'id': 'Bahasa Indonesia',
  'nl': 'Nederlands',
  'tr': 'Türkçe',
  'sv': 'Svenska',
  'ru': 'Русский',
};
