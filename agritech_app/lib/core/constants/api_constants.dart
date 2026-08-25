class ApiConstants {
  static const String baseUrl = 'http://192.168.1.116:8000';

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
  static String getRiceVarieties = '$baseUrl/ricevarieties/';

  //Daily Tasks
  static String getDailyTasks = '$baseUrl/dailytasks/';
  static String getTaskDetail(int taskId) => '$baseUrl/dailytasks/$taskId/';
  static String updateTask(int taskId) => '$baseUrl/dailytasks/$taskId/';


  // Auth
  static const String login = '$baseUrl/o/token/';

  // User
  static const String getProvinces = '$baseUrl/provinces/';
  static const String getCommunes = '$baseUrl/communes/';
  static const String getUserProfile = '$baseUrl/users/me/';
  static String getFarmerProfile(int id) => '$baseUrl/farmers/$id/';
  static String getCompanyProfile(int id) => '$baseUrl/companies/$id/';
  static String getStoreProfile(int id) => '$baseUrl/stores/$id/';
  static String changePassword = '$baseUrl/users/change-password/';
  static String getBanks = '$baseUrl/banks/';

  //Harvest
  static const String getHarvests = '$baseUrl/harvests/';
  static String getHarvestDetail(int harvestId) => '$baseUrl/harvests/$harvestId/';
  static String addHarvest = '$baseUrl/harvests/';
  static String deleteHarvest(int harvestId) => '$baseUrl/harvests/$harvestId/';
  static String updateHarvest(int harvestId) => '$baseUrl/harvests/$harvestId/';

  //Expense
  static const String getExpenses = '$baseUrl/expenses/';
  static String getExpenseDetail(int expenseId) => '$baseUrl/expenses/$expenseId/';
  static String deleteExpense(int expenseId) => '$baseUrl/expenses/$expenseId/';
  static String updateExpense(int expenseId) => '$baseUrl/expenses/$expenseId/';

  //Category
  static const String getCategories = '$baseUrl/categories/';
  static String getCategoryDetail(int categoryId) => '$baseUrl/categories/$categoryId/';
  static String deleteCategory(int categoryId) => '$baseUrl/categories/$categoryId/';
  static String updateCategory(int categoryId) => '$baseUrl/categories/$categoryId/';

  //Product
  static const String getProducts = '$baseUrl/products/';
  static String getProductDetail(int productId) => '$baseUrl/products/$productId/';
  static String deleteProduct(int productId) => '$baseUrl/products/$productId/';
  static String updateProduct(int productId) => '$baseUrl/products/$productId/';
  static String getMyProducts = '$baseUrl/products/my-products/';

  //cart
  static const String getCart = '$baseUrl/carts/';
  static String deleteCart(int cartId) => '$baseUrl/carts/$cartId/';
  static String updateCart(int cartId) => '$baseUrl/carts/$cartId/';
  static String deleteAllCart() => '$baseUrl/carts/';

  //Order
  static const String orders = '$baseUrl/orders/';
  static String deleteOrder(int orderId) => '$baseUrl/orders/$orderId/';
  static String getChecked = '$baseUrl/webhooks/banking/';
  static String getOderDetail(int orderId) => '$baseUrl/orders/$orderId/';
  static String cancelOrder(int orderId) => '$baseUrl/orders/$orderId/cancel/';
  static String returnOrder(int orderId) => '$baseUrl/orders/$orderId/return/';
  static String confirmOrder(int orderId) => '$baseUrl/orders/$orderId/confirm-payment/';
  static String changeStatus(int orderId) => '$baseUrl/orders/$orderId/change-status/';

  //Debt
  static const String debts = '$baseUrl/debts/';
  static String getDebtDetail(int debtId) => '$baseUrl/debts/$debtId/';
  static String getDebtTransactions(int debtId) => '$baseUrl/debts/$debtId/transactions/';
  static String getDebtSummary = '$baseUrl/debts/summary/';

  //Event
  static const String events = '$baseUrl/events/';
  static String getEventDetail(int eventId) => '$baseUrl/events/$eventId/participants/';
  static String deleteEvent(int eventId) => '$baseUrl/events/$eventId/';
  static String updateEvent(int eventId) => '$baseUrl/events/$eventId/';
  static String joinEvent(int eventId) => '$baseUrl/events/$eventId/join/';
  static String myEvents = '$baseUrl/events/my-events/';
  static String exportList(int eventId)=> '$baseUrl/events/$eventId/export-excel/';
  static String getEventDashboard = '$baseUrl/events/dashboard/';
}
