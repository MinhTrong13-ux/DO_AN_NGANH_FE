class ApiConstants {
  static const String baseUrl = 'http://192.168.1.113:8000';

  static const String login = '$baseUrl/o/token/';
  static const String registerFarmer = '$baseUrl/farmers/';
  static const String createField = '$baseUrl/fields/create/';
  static const String getProvinces = '$baseUrl/provinces/';
  static const String getCommunes = '$baseUrl/communes/';
  static const String getFields = '$baseUrl/fields/';
  static const String getCrops = '$baseUrl/cropseasons/';
  static const String getUserProfile = '$baseUrl/users/me/';
  static String getFarmerProfile(int id) => '$baseUrl/farmers/$id/';
  static String getCompanyProfile(int id) => '$baseUrl/companies/$id/';
  static String getStoreProfile(int id) => '$baseUrl/stores/$id/';
  static String createExpense = '$baseUrl/expenses/';
  static String generateTasks(int cropId) => '$baseUrl/cropseasons/$cropId/generate-tasks/';
  static String getRiceVarieties = '$baseUrl/ricevarieties/';
  static String createCrop = '$baseUrl/cropseasons/create/';
}