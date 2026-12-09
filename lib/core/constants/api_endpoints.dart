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

  // Base metadata needed before placing an order (order_type_id, terminal_id)
  static const String getOrderingBaseData =
      '/pos/transaction/GetPOSOrderingDetails/GetOrderingBaseData';

  // Calculates bill_split_id & grand_total before GenerateBill
  static const String prepareBill = '/pos/bill/GetBillDetail/PrepareBill';

  // Payment & Settlement (Clear the Tables)
  static const String generateBill = '/pos/bill/Billing/GenerateBill';
  static const String clearWithNc = '/pos/transaction/POSOrdering/ClearNC';
}
