class ApiEndpoints {
  // Auth
  static const String login = "/app/setup/Users/login";

  // GET Outlet and Outlet identifier (only those that are open and clocked in are returned)
  static const String takeOrderOutletList =
      "/pos/transaction/Dashboard/TakeOrderOutletList";

  // tables & rooms list
  static const String listTableOrRoom =
      "/pos/transaction/GetPOSOrderingDetails/ListTableOrRoom";

  // Menu Items (when a table is selected)
  // for app
  static const String getTouchOrderMenuItems =
      "/pos/transaction/GetPOSOrderingDetails/GetTouchOrderMenuItems";

  // Existing orders details of the tables
  static const String getOrderDetails =
      "/pos/transaction/GetPOSOrderingDetails/GetOrderDetails";

  // Placing Orders
  static const String orderItem = '/pos/transaction/POSOrdering/OrderItem';

  // Payment & Settlement (Clear the Tables)
  static const String generateBill = '/pos/bill/Billing/GenerateBill';
  static const String clearWithNc = '/pos/transaction/POSOrdering/ClearNC';
}
