class RoutePaths {
  RoutePaths._();
  static const home = '/home';
  static const books = '/books';
  static const addBook = '/books/add';
  static String bookDetails(String id) => '/books/$id';
  static String editBook(String id) => '/books/$id/edit';
  static const collections = '/collections';
  static String collectionBooks(String id) => '/collections/$id';
  static String readingSession(String bookId) => '/session/$bookId';
  static const journalNewEntry = '/journal/entry/new';
  static String journalEntry(String id) => '/journal/entry/$id';
  static const choose = '/choose';
  static const recommendationResult = '/choose/result';
  static const learn = '/learn';
  static const addLearningGoal = '/learn/add';
  static String learningGoalDetails(String id) => '/learn/$id';
  static String addResource(String goalId) => '/learn/$goalId/resource/add';
  static const journal = '/journal';
  static const aiChat = '/ai/chat';
  static const aiSettings = '/ai/settings';
  static const settings = '/settings';
}
