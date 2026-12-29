
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const TruckManagerApp());
}

class TruckManagerApp extends StatelessWidget {
  const TruckManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Truck Manager Pro',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0B1220),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF10B981),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;
  bool loading = true;

  List<Map<String, dynamic>> trucks = [];
  List<Map<String, dynamic>> drivers = [];
  List<Map<String, dynamic>> trips = [];
  List<Map<String, dynamic>> expenses = [];
  List<Map<String, dynamic>> salaries = [];

  final green = const Color(0xFF10B981);
  final cardColor = const Color(0xFF172235);

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    List<Map<String, dynamic>> read(String key) {
      final value = prefs.getString(key);
      if (value == null) return [];
      return List<Map<String, dynamic>>.from(jsonDecode(value));
    }

    setState(() {
      trucks = read('trucks');
      drivers = read('drivers');
      trips = read('trips');
      expenses = read('expenses');
      salaries = read('salaries');
      loading = false;
    });
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('trucks', jsonEncode(trucks));
    await prefs.setString('drivers', jsonEncode(drivers));
    await prefs.setString('trips', jsonEncode(trips));
    await prefs.setString('expenses', jsonEncode(expenses));
    await prefs.setString('salaries', jsonEncode(salaries));
  }

  double get totalIncome => trips.fold(
      0, (sum, item) => sum + (double.tryParse('${item['income']}') ?? 0));

  double get totalExpenses => expenses.fold(
      0, (sum, item) => sum + (double.tryParse('${item['amount']}') ?? 0));

  double get profit => totalIncome - totalExpenses;

  void addRecord(String type) {
    final fields = <String, TextEditingController>{
      'name': TextEditingController(),
      'number': TextEditingController(),
      'model': TextEditingController(),
      'phone': TextEditingController(),
      'truck': TextEditingController(),
      'driver': TextEditingController(),
      'from': TextEditingController(),
      'to': TextEditingController(),
      'income': TextEditingController(),
      'amount': TextEditingController(),
      'description': TextEditingController(),
      'salary': TextEditingController(),
      'date': TextEditingController(
        '${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
      ),
    };

    List<String> requiredFields;

    switch (type) {
      case 'Truck':
        requiredFields = ['number', 'model'];
        break;
      case 'Driver':
        requiredFields = ['name', 'phone', 'truck', 'salary'];
        break;
      case 'Trip':
        requiredFields = ['truck', 'driver', 'from', 'to', 'income', 'date'];
        break;
      case 'Expense':
        requiredFields = ['description', 'amount', 'date'];
        break;
      default:
        requiredFields = ['name', 'amount', 'date'];
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        title: Text('Add $type'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: requiredFields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: fields[field],
                  decoration: InputDecoration(
                    labelText: field[0].toUpperCase() + field.substring(1),
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: [
                    'income',
                    'amount',
                    'salary'
                  ].contains(field)
                      ? TextInputType.number
                      : TextInputType.text,
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (requiredFields.any(
                  (field) => fields[field]!.text.trim().isEmpty)) {
                return;
              }

              final record = <String, dynamic>{};
              for (final field in requiredFields) {
                record[field] = fields[field]!.text.trim();
              }

              setState(() {
                switch (type) {
                  case 'Truck':
                    trucks.add(record);
                    break;
                  case 'Driver':
                    drivers.add(record);
                    break;
                  case 'Trip':
                    trips.add(record);
                    break;
                  case 'Expense':
                    expenses.add(record);
                    break;
                  case 'Salary':
                    salaries.add(record);
                    break;
                }
              });

              await saveData();
              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget metric(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: green, size: 25),
          const SizedBox(height: 12),
          Text(value,
              style:
                  const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(title, style: const TextStyle(color: Colors.white60)),
        ],
      ),
    );
  }

  Widget dashboard() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Welcome back',
            style: TextStyle(color: Colors.white60, fontSize: 14)),
        const SizedBox(height: 5),
        const Text('Fleet Overview',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.35,
          children: [
            metric('Total Trucks', '${trucks.length}', Icons.local_shipping),
            metric('Drivers', '${drivers.length}', Icons.people),
            metric('Trip Income', '₹${totalIncome.toStringAsFixed(0)}',
                Icons.currency_rupee),
            metric('Expenses', '₹${totalExpenses.toStringAsFixed(0)}',
                Icons.receipt_long),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF064E3B), Color(0xFF047857)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Estimated Profit / Loss',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              Text(
                '₹${profit.toStringAsFixed(2)}',
                style:
                    const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 5),
              const Text('Trip income minus recorded expenses'),
            ],
          ),
        ),
        const SizedBox(height: 22),
        const Text('Quick Actions',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            actionButton('Add Truck', Icons.add, () => addRecord('Truck')),
            actionButton('Add Driver', Icons.person_add,
                () => addRecord('Driver')),
            actionButton(
                'Add Trip', Icons.route, () => addRecord('Trip')),
            actionButton('Add Expense', Icons.receipt,
                () => addRecord('Expense')),
          ],
        ),
      ],
    );
  }

  Widget actionButton(String title, IconData icon, VoidCallback action) {
    return OutlinedButton.icon(
      onPressed: action,
      icon: Icon(icon, size: 18),
      label: Text(title),
    );
  }

  Widget recordList(
      String title, List<Map<String, dynamic>> records, String type) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Expanded(
                child: Text(title,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.bold)),
              ),
              FilledButton.icon(
                onPressed: () => addRecord(type),
                icon: const Icon(Icons.add),
                label: const Text('Add'),
              ),
            ],
          ),
        ),
        Expanded(
          child: records.isEmpty
              ? const Center(
                  child: Text('No records yet',
                      style: TextStyle(color: Colors.white54)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: records.length,
                  itemBuilder: (context, index) {
                    final item = records[index];
                    final details = item.entries
                        .map((e) =>
                            '${e.key.toUpperCase()}: ${e.value}')
                        .join('\n');

                    return Card(
                      color: cardColor,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: green.withValues(alpha: 0.15),
                          child: Icon(
                            type == 'Truck'
                                ? Icons.local_shipping
                                : type == 'Driver'
                                    ? Icons.person
                                    : type == 'Trip'
                                        ? Icons.route
                                        : Icons.receipt,
                            color: green,
                          ),
                        ),
                        title: Text(
                          item['name'] ??
                              item['number'] ??
                              item['description'] ??
                              item['from'] ??
                              'Record ${index + 1}',
                        ),
                        subtitle: Text(details),
                        isThreeLine: true,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.redAccent),
                          onPressed: () async {
                            setState(() => records.removeAt(index));
                            await saveData();
                          },
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget reportsPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Reports',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        const SizedBox(height: 20),
        metric('Total Income', '₹${totalIncome.toStringAsFixed(2)}',
            Icons.trending_up),
        const SizedBox(height: 12),
        metric('Total Expenses', '₹${totalExpenses.toStringAsFixed(2)}',
            Icons.trending_down),
        const SizedBox(height: 12),
        metric('Net Profit / Loss', '₹${profit.toStringAsFixed(2)}',
            Icons.analytics),
        const SizedBox(height: 12),
        metric('Total Trips', '${trips.length}', Icons.route),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      dashboard(),
      recordList('My Trucks', trucks, 'Truck'),
      recordList('Drivers', drivers, 'Driver'),
      recordList('Trips', trips, 'Trip'),
      recordList('Expenses', expenses, 'Expense'),
      reportsPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF101B2D),
        title: const Row(
          children: [
            Icon(Icons.local_shipping, color: Color(0xFF10B981)),
            SizedBox(width: 10),
            Text('TRUCK MANAGER PRO',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1)),
          ],
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.local_shipping_outlined), label: 'Trucks'),
          NavigationDestination(
              icon: Icon(Icons.people_outline), label: 'Drivers'),
          NavigationDestination(
              icon: Icon(Icons.route_outlined), label: 'Trips'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined), label: 'Expenses'),
          NavigationDestination(
              icon: Icon(Icons.analytics_outlined), label: 'Reports'),
        ],
      ),
    );
  }
}
