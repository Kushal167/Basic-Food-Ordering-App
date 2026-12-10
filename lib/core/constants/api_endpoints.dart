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

  //1
  // Calculates bill_split_id & grand_total before GenerateBill   [takes outlet_identifier + table_id, calculates tax& discount, creates bill_split_id ]
  static const String prepareBill = '/pos/bill/GetBillDetail/PrepareBill';

  //2
  // returns rounded payable grand total, sub_total, discount, vat_amount  [takes bill_split_id + outlet_identifier]
  static const String getSettlementAndPrintBillData =
      '/pos/bill/Billing/GetSettleAndPrintBillData';

  //3
  // Payment & Settlement (Clear the Tables)
  static const String generateBill = '/pos/bill/Billing/GenerateBill'; // when this call succeeds the isOccupied == false and tables are free
  static const String clearWithNc = '/pos/transaction/POSOrdering/ClearNC';
}
