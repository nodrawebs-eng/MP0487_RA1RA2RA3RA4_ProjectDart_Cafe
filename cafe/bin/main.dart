import 'dart:io'; // Required to capture user keyboard input via stdin
import '../lib/src/constants.dart';
import '../lib/src/internal.dart';

void main() {
  // Initialize cafe data collections with coffee shop items and customers
  List<Product> products = [
    Product(
      id: AppConstants.defaultProduct1Id,
      name: AppConstants.defaultProduct1Name,
      price: AppConstants.defaultProduct1Price,
      stock: AppConstants.defaultProduct1Stock,
      category: AppConstants.defaultProduct1Category,
      dateAdded: DateTime(2024, 1, 15),
    ),
    Product(
      id: AppConstants.defaultProduct2Id,
      name: AppConstants.defaultProduct2Name,
      price: AppConstants.defaultProduct2Price,
      stock: AppConstants.defaultProduct2Stock,
      category: AppConstants.defaultProduct2Category,
      dateAdded: DateTime(2024, 2, 10),
    ),
    Product(
      id: AppConstants.defaultProduct3Id,
      name: AppConstants.defaultProduct3Name,
      price: AppConstants.defaultProduct3Price,
      stock: AppConstants.defaultProduct3Stock,
      category: AppConstants.defaultProduct3Category,
      dateAdded: DateTime(2024, 3, 5),
    ),
    Product(
      id: 104,
      name: 'Latte',
      price: 4.50,
      stock: 180,
      category: 'Coffee',
      dateAdded: DateTime(2024, 4, 1),
    ),
    Product(
      id: 105,
      name: 'Iced Tea',
      price: 3.25,
      stock: 220,
      category: 'Beverage',
      dateAdded: DateTime(2024, 4, 1),
    ),
    Product(
      id: 106,
      name: 'Blueberry Muffin',
      price: 4.99,
      stock: 85,
      category: 'Pastry',
      dateAdded: DateTime(2024, 4, 1),
    ),
    Product(
      id: 107,
      name: 'Chicken Sandwich',
      price: 8.99,
      stock: 60,
      category: 'Sandwich',
      dateAdded: DateTime(2024, 4, 1),
    ),
  ];

  List<Customer> customers = [
    Customer(
      id: 1001,
      name: 'Emma Williams',
      phone: '555-1234',
      email: 'emma.w@email.com',
      registeredDate: DateTime(2023, 6, 15),
      totalSpent: 125.50,
    ),
    Customer(
      id: 1002,
      name: 'Michael Chen',
      phone: '555-5678',
      email: 'mchen@email.com',
      registeredDate: DateTime(2023, 8, 20),
      totalSpent: 98.75,
    ),
    Customer(
      id: 1003,
      name: 'Lisa Martinez',
      phone: '555-9012',
      email: 'lisa.m@email.com',
      registeredDate: DateTime(2023, 9, 10),
      totalSpent: 72.30,
    ),
  ];

  List<Order> orders = [
    Order(
      id: 5001,
      customerId: 1001,
      productId: AppConstants.defaultProduct1Id,
      quantity: 1,
      totalPrice: AppConstants.defaultProduct1Price * 1,
      status: 'Completed',
      orderDate: DateTime(2024, 9, 10),
    ),
    Order(
      id: 5002,
      customerId: 1002,
      productId: AppConstants.defaultProduct2Id,
      quantity: 2,
      totalPrice: AppConstants.defaultProduct2Price * 2,
      status: 'Completed',
      orderDate: DateTime(2024, 10, 1),
    ),
    Order(
      id: 5003,
      customerId: 1003,
      productId: 104,
      quantity: 1,
      totalPrice: 4.50,
      status: 'Completed',
      orderDate: DateTime(2024, 10, 15),
    ),
  ];

  bool isRunning = true;
  int nextOrderId = 5004;
  int nextCustomerId = 1004;

  print(AppConstants.welcomeMessage);

  // Main menu loop
  while (isRunning) {
    print('\n${AppConstants.mainMenuTitle}');
    print(AppConstants.menuOption1);
    print(AppConstants.menuOption2);
    print(AppConstants.menuOption3);
    print(AppConstants.menuOption4);
    print(AppConstants.menuOption5);
    print(AppConstants.menuOption6);
    stdout.write(AppConstants.menuPrompt);

    String? input = stdin.readLineSync();

    switch (input) {
      case '1':
        manageProductsAndInventory(products);
        break;

      case '2':
        var result = createNewOrder(
          products,
          customers,
          orders,
          nextOrderId,
        );
        nextOrderId = result['nextOrderId']!;
        break;

      case '3':
        viewOrders(orders);
        break;

      case '4':
        manageCustomers(customers, nextCustomerId, orders);
        nextCustomerId++;
        break;

      case '5':
        viewSalesReport(orders, customers);
        break;

      case '6':
        print(AppConstants.sessionExitMessage);
        isRunning = false;
        break;

      default:
        print(AppConstants.invalidMenuChoiceError);
    }
  }
}

// ===== Menu Option Methods =====

/// Displays and manages cafe menu items and inventory
void manageProductsAndInventory(List<Product> products) {
  print('\n${AppConstants.productsTitle}');
  if (products.isEmpty) {
    print(AppConstants.noProductsMessage);
  } else {
    for (var product in products) {
      print(product);
    }
  }
  print(AppConstants.productsSeparator);

  stdout.write('\nAdd new menu item? (yes/no): ');
  String? addChoice = stdin.readLineSync();

  if (addChoice?.toLowerCase() == 'yes') {
    stdout.write(AppConstants.enterProductNamePrompt);
    String? name = stdin.readLineSync() ?? '';

    stdout.write(AppConstants.enterProductPricePrompt);
    String? priceInput = stdin.readLineSync();
    double? price = parseAmount(priceInput);

    stdout.write(AppConstants.enterProductQuantityPrompt);
    String? quantityInput = stdin.readLineSync();
    int? quantity = parseQuantity(quantityInput);

    stdout.write(AppConstants.enterProductCategoryPrompt);
    String? category = stdin.readLineSync() ?? 'Other';

    if (price != null && price > 0 && quantity != null && quantity > 0 && name.isNotEmpty) {
      int newId = (products.isEmpty ? 0 : products.map((p) => p.id).reduce((a, b) => a > b ? a : b)) + 1;
      Product newProduct = Product(
        id: newId,
        name: name,
        price: price,
        stock: quantity,
        category: category,
        dateAdded: DateTime.now(),
      );
      products.add(newProduct);
      print(
        '--> [Success] Menu item "${newProduct.name}" added with ID: ${newProduct.id}',
      );
    } else {
      print('--> [Error] Invalid input. Please enter valid menu item details.');
    }
  }
}

/// Creates a new order
Map<String, int> createNewOrder(
  List<Product> products,
  List<Customer> customers,
  List<Order> orders,
  int nextOrderId,
) {
  print('\n--- Create New Order ---');

  stdout.write(AppConstants.enterCustomerNamePrompt);
  String? customerName = stdin.readLineSync() ?? '';

  stdout.write(AppConstants.enterCustomerPhonePrompt);
  String? customerPhone = stdin.readLineSync() ?? '';

  // Check if customer exists
  Customer? existingCustomer = customers.firstWhere(
    (c) => c.phone == customerPhone,
    orElse: () => Customer(
      id: 0,
      name: '',
      phone: '',
      email: '',
      registeredDate: DateTime.now(),
    ),
  );

  if (existingCustomer.id == 0) {
    // Create new customer
    int customerId = (customers.isEmpty ? 0 : customers.map((c) => c.id).reduce((a, b) => a > b ? a : b)) + 1;
    existingCustomer = Customer(
      id: customerId,
      name: customerName,
      phone: customerPhone,
      email: '${customerName.replaceAll(' ', '.')}@email.com',
      registeredDate: DateTime.now(),
      totalSpent: 0.0,
    );
    customers.add(existingCustomer);
    print('--> [Success] New customer registered with ID: ${existingCustomer.id}');
  }

  // Display available menu items
  print('\nAvailable Menu Items:');
  for (var product in products) {
    print(product);
  }

  stdout.write(AppConstants.enterProductIdPrompt);
  String? productInput = stdin.readLineSync();
  int? productId = validateProductId(productInput, products);

  if (productId == null) {
    print(AppConstants.invalidProductIdError);
    return {
      'nextOrderId': nextOrderId,
    };
  }

  Product? selectedProduct = findProductById(products, productId);
  if (selectedProduct == null) {
    print(AppConstants.invalidProductIdError);
    return {
      'nextOrderId': nextOrderId,
    };
  }

  stdout.write(AppConstants.enterOrderQuantityPrompt);
  String? quantityInput = stdin.readLineSync();
  int? orderQuantity = parseQuantity(quantityInput);

  if (orderQuantity == null || orderQuantity <= 0) {
    print('--> [Error] Invalid quantity. Please enter a positive number.');
    return {
      'nextOrderId': nextOrderId,
    };
  }

  if (!hassufficientStock(selectedProduct, orderQuantity)) {
    print(AppConstants.insufficientStockError);
    print('--> Available stock: ${selectedProduct.stock}');
    return {
      'nextOrderId': nextOrderId,
    };
  }

  double totalPrice = selectedProduct.price * orderQuantity;

  // Create order
  Order newOrder = Order(
    id: nextOrderId,
    customerId: existingCustomer.id,
    productId: productId,
    quantity: orderQuantity,
    totalPrice: totalPrice,
    status: 'Ready',
    orderDate: DateTime.now(),
  );

  orders.add(newOrder);
  updateProductStock(selectedProduct, orderQuantity);
  existingCustomer.totalSpent += totalPrice;

  print(AppConstants.orderCreatedSuccess);
  print('Order Details:');
  print('  - Customer: ${existingCustomer.name}');
  print('  - Product: ${selectedProduct.name}');
  print('  - Quantity: $orderQuantity');
  print('  - Total: \$$totalPrice');

  return {
    'nextOrderId': nextOrderId + 1,
  };
}

/// Displays all orders
void viewOrders(List<Order> orders) {
  print('\n${AppConstants.ordersTitle}');
  if (orders.isEmpty) {
    print(AppConstants.noOrdersMessage);
  } else {
    for (var order in orders) {
      print(order);
    }
  }
  print(AppConstants.ordersSeparator);
}

/// Manages customers
void manageCustomers(List<Customer> customers, int nextCustomerId, List<Order> orders) {
  print('\n${AppConstants.customersTitle}');
  if (customers.isEmpty) {
    print(AppConstants.noCustomersMessage);
  } else {
    for (var customer in customers) {
      int orderCount = getCustomerOrderCount(orders, customer.id);
      print('$customer | Orders: $orderCount');
    }
  }
  print(AppConstants.customersSeparator);
}

/// Displays sales report with analytics
void viewSalesReport(List<Order> orders, List<Customer> customers) {
  print('\n${AppConstants.salesReportTitle}');
  print(AppConstants.productsSeparator);

  double totalRevenue = calculateTotalRevenue(orders);
  int totalOrders = orders.length;
  double avgOrderValue = calculateAverageOrderValue(orders);

  print('${AppConstants.totalRevenueLabel}\$$totalRevenue');
  print('${AppConstants.totalOrdersLabel}$totalOrders');
  print('${AppConstants.averageOrderValueLabel}\$$avgOrderValue');

  print('\n--- Top Customers ---');
  if (customers.isEmpty) {
    print('(No customers)');
  } else {
    for (var customer in customers) {
      print('${customer.name}: \$${customer.totalSpent}');
    }
  }

  print('\n--- Order Status Distribution ---');
  final statusMap = <String, int>{};
  for (var order in orders) {
    statusMap[order.status] = (statusMap[order.status] ?? 0) + 1;
  }

  statusMap.forEach((status, count) {
    print('  $status: $count orders');
  });

  print(AppConstants.productsSeparator);
}
