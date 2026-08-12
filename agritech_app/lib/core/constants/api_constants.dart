class ApiConstants {
  static const String baseUrl = 'http://192.168.1.27:8000';
  //Field
  static String updateField(int fieldId) => '$baseUrl/fields/$fieldId/update/';
  static String getFieldDetail(int fieldId) => '$baseUrl/fields/$fieldId/';
  static const String getFields = '$baseUrl/fields/';
  static const String createField = '$baseUrl/fields/create/';
  static String deleteField(int fieldId) => '$baseUrl/fields/$fieldId/';

  //Crop
  static String createCrop = '$baseUrl/cropseasons/create/';
  static const String getCrops = '$baseUrl/cropseasons/';
  static String generateTasks(int cropId) => '$baseUrl/cropseasons/$cropId/generate-tasks/';
  static String deleteCrop(int cropId) => '$baseUrl/cropseasons/$cropId/';
  static String createExpense = '$baseUrl/expenses/';
  static String getRiceVarieties = '$baseUrl/ricevarieties/';
  static String updateCrop(int cropId) => '$baseUrl/cropseasons/$cropId/update/';

  //Auth
  static const String login = '$baseUrl/o/token/';
  static const String registerFarmer = '$baseUrl/farmers/';

  //User
  static const String getProvinces = '$baseUrl/provinces/';
  static const String getCommunes = '$baseUrl/communes/';
  static const String getUserProfile = '$baseUrl/users/me/';
  static String getFarmerProfile(int id) => '$baseUrl/farmers/$id/';
  static String getCompanyProfile(int id) => '$baseUrl/companies/$id/';
  static String getStoreProfile(int id) => '$baseUrl/stores/$id/';
  static String changePassword = '$baseUrl/users/change-password/';
  static String getBanks = '$baseUrl/banks/';

}