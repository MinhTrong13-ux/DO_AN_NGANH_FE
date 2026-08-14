class ApiConstants {
  static const String baseUrl = 'http://192.168.1.26:8000';

  // Field
  static const String getFields = '$baseUrl/fields/';
  static const String createField = '$baseUrl/fields/';
  static String getFieldDetail(int fieldId) => '$baseUrl/fields/$fieldId/';
  static String updateField(int fieldId) => '$baseUrl/fields/$fieldId/';
  static String deleteField(int fieldId) => '$baseUrl/fields/$fieldId/';

  // Crop Season
  static const String getCrops = '$baseUrl/cropseasons/';
  static const String createCrop = '$baseUrl/cropseasons/';
  static String updateCrop(int cropId) => '$baseUrl/cropseasons/$cropId/';
  static String deleteCrop(int cropId) => '$baseUrl/cropseasons/$cropId/';
  static String generateTasks(int cropId) => '$baseUrl/cropseasons/$cropId/generate-tasks/';

  //Daily Tasks
  static String getDailyTasks = '$baseUrl/dailytasks/';
  static String getTaskDetail(int taskId) => '$baseUrl/dailytasks/$taskId/';
  static String updateTask(int taskId) => '$baseUrl/dailytasks/$taskId/';

  static String createExpense = '$baseUrl/expenses/';
  static String getRiceVarieties = '$baseUrl/ricevarieties/';

  // Auth
  static const String login = '$baseUrl/o/token/';
  static const String registerFarmer = '$baseUrl/farmers/';

  // User
  static const String getProvinces = '$baseUrl/provinces/';
  static const String getCommunes = '$baseUrl/communes/';
  static const String getUserProfile = '$baseUrl/users/me/';
  static String getFarmerProfile(int id) => '$baseUrl/farmers/$id/';
  static String getCompanyProfile(int id) => '$baseUrl/companies/$id/';
  static String getStoreProfile(int id) => '$baseUrl/stores/$id/';
  static String changePassword = '$baseUrl/users/change-password/';
  static String getBanks = '$baseUrl/banks/';
}
