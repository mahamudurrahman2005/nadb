import 'dart:io';

/// Abstract class representing a menu item
abstract class MenuItem {
  final String name;

  MenuItem({required this.name});

  /// Calculates the total price of the item
  double calculatePrice();

  /// Displays the details of the item
  void displayDetails();
}

/// Child class for a standard coffee
class StandardCoffee extends MenuItem {
  final double basePrice;

  StandardCoffee({required super.name, required this.basePrice});

  @override
  double calculatePrice() {
    return basePrice;
  }

  @override
  void displayDetails() {
    print("Item: $name | Price: \$${calculatePrice().toStringAsFixed(2)}");
  }
}

/// Child class for a custom coffee with toppings
class CustomCoffee extends MenuItem {
  final double basePrice;
  final Set<String> toppings;
  static const double toppingPrice = 0.50;

  CustomCoffee({
    required super.name,
    required this.basePrice,
    required this.toppings,
  });

  @override
  double calculatePrice() {
    return basePrice + (toppings.length * toppingPrice);
  }

  @override
  void displayDetails() {
    String toppingsStr = toppings.isEmpty ? "No toppings" : toppings.join(", ");
    print(
      "Item: $name (Custom) | Toppings: $toppingsStr | Price: \$${calculatePrice().toStringAsFixed(2)}",
    );
  }
}

/// Manager class to handle orders and revenue
class OrderManager {
  final List<MenuItem> _cart = [];
  double _totalRevenue = 0.0;

  /// Getter for the cart
  List<MenuItem> get cart => List.unmodifiable(_cart);

  /// Getter for total revenue
  double get totalRevenue => _totalRevenue;

  /// Adds an item to the cart
  void addToCart(MenuItem item) {
    _cart.add(item);
    print("${item.name} added to cart.");
  }

  /// Processes checkout and updates revenue
  void checkout() {
    if (_cart.isEmpty) {
      print("\nYour cart is empty. Nothing to checkout.");
      return;
    }

    print("\n--- Final Receipt ---");
    // Sort by price descending for better presentation (Critical Thinking Part 3)
    _cart.sort((a, b) => b.calculatePrice().compareTo(a.calculatePrice()));

    double orderTotal = 0.0;
    for (var item in _cart) {
      item.displayDetails();
      orderTotal += item.calculatePrice();
    }

    _totalRevenue += orderTotal;

    print("-" * 30);
    print("Total Amount: \$${orderTotal.toStringAsFixed(2)}");
    print("Thank you for your order!\n");

    _cart.clear();
  }
}

void main() {
  final orderManager = OrderManager();
  final Map<String, double> menu = {
    'Espresso': 2.50,
    'Latte': 3.50,
    'Cappuccino': 4.00,
    'Americano': 3.00,
  };

  print("Welcome to DartBrew Coffee CLI!");

  bool running = true;
  while (running) {
    print("\n--- Main Menu ---");
    print("1. Order Standard Coffee");
    print("2. Order Custom Coffee");
    print("3. View Cart & Checkout");
    print("4. Exit");
    stdout.write("Select an option: ");

    String? input = stdin.readLineSync();
    int? choice = int.tryParse(input ?? "");

    switch (choice) {
      case 1:
        _handleStandardOrder(orderManager, menu);
        break;
      case 2:
        _handleCustomOrder(orderManager, menu);
        break;
      case 3:
        orderManager.checkout();
        break;
      case 4:
        print(
          "Exiting... Total Revenue Today: \$${orderManager.totalRevenue.toStringAsFixed(2)}",
        );
        running = false;
        break;
      default:
        print("Invalid option. Please enter a number between 1 and 4.");
    }
  }
}

void _handleStandardOrder(OrderManager manager, Map<String, double> menu) {
  print("\n--- Standard Coffee Menu ---");
  List<String> keys = menu.keys.toList();
  for (int i = 0; i < keys.length; i++) {
    print("${i + 1}. ${keys[i]} - \$${menu[keys[i]]!.toStringAsFixed(2)}");
  }

  stdout.write("Select a coffee: ");
  String? input = stdin.readLineSync();
  int? choice = int.tryParse(input ?? "");

  if (choice != null && choice > 0 && choice <= keys.length) {
    String name = keys[choice - 1];
    manager.addToCart(StandardCoffee(name: name, basePrice: menu[name]!));
  } else {
    print("Invalid selection.");
  }
}

void _handleCustomOrder(OrderManager manager, Map<String, double> menu) {
  print("\n--- Custom Coffee Menu ---");
  List<String> keys = menu.keys.toList();
  for (int i = 0; i < keys.length; i++) {
    print("${i + 1}. ${keys[i]} - \$${menu[keys[i]]!.toStringAsFixed(2)}");
  }

  stdout.write("Select a base coffee: ");
  String? input = stdin.readLineSync();
  int? choice = int.tryParse(input ?? "");

  if (choice != null && choice > 0 && choice <= keys.length) {
    String name = keys[choice - 1];
    double basePrice = menu[name]!;
    Set<String> toppings = {};

    bool addingToppings = true;
    while (addingToppings) {
      print(
        "\nAvailable Toppings (\$0.50 each): Vanilla, Caramel, Hazelnut, Whipped Cream",
      );
      stdout.write("Enter a topping (or 'done' to finish): ");
      String? toppingInput = stdin.readLineSync()?.trim();

      if (toppingInput == null || toppingInput.toLowerCase() == 'done') {
        addingToppings = false;
      } else if (toppingInput.isNotEmpty) {
        bool added = toppings.add(toppingInput);
        if (added) {
          print("$toppingInput added.");
        } else {
          print("$toppingInput is already added!");
        }
      }
    }

    manager.addToCart(
      CustomCoffee(name: name, basePrice: basePrice, toppings: toppings),
    );
  } else {
    print("Invalid selection.");
  }
}
