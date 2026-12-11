import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(const ChotuMartApp());

class ChotuMartApp extends StatelessWidget {
  const ChotuMartApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Chotu Mart',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xFF168447), useMaterial3: true),
    home: const RoleHome(),
  );
}

class Product {
  Product(this.name, this.price, this.emoji);
  final String name;
  final int price;
  final String emoji;
}

class RoleHome extends StatefulWidget {
  const RoleHome({super.key});
  @override
  State<RoleHome> createState() => _RoleHomeState();
}

class _RoleHomeState extends State<RoleHome> {
  String role = 'Customer';
  String whatsappNumber = ''; // Add shop WhatsApp number with country code, digits only.
  final products = <Product>[
    Product('Fresh Tomatoes', 30, '🍅'),
    Product('Potatoes 1 kg', 35, '🥔'),
    Product('Onions 1 kg', 40, '🧅'),
    Product('Milk 500 ml', 32, '🥛'),
    Product('Rice 1 kg', 65, '🍚'),
    Product('Bananas', 50, '🍌'),
  ];
  final cart = <Product>[];
  final orders = <String>['Demo order #CM1001 — Awaiting assignment'];

  int get total => cart.fold(0, (sum, p) => sum + p.price);

  Future<void> sendWhatsAppOrder() async {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add products to your cart first.')));
      return;
    }
    final lines = cart.map((p) => '• ${p.name} — ₹${p.price}').join('\n');
    final message = 'Hello Chotu Mart! I want to order:\n$lines\nTotal: ₹$total\nPlease confirm availability and delivery.';
    final uri = Uri.parse('https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}');
    if (whatsappNumber.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Set the shop WhatsApp number in lib/main.dart first.')));
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🛒 Chotu Mart'), actions: [
        Padding(padding: const EdgeInsets.only(right: 12), child: DropdownButton<String>(
          value: role, underline: const SizedBox(), items: const ['Customer','Admin','Delivery'].map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
          onChanged: (v) => setState(() => role = v!),
        )),
      ]),
      body: role == 'Customer' ? customerView() : role == 'Admin' ? adminView() : deliveryView(),
    );
  }

  Widget customerView() => Column(children: [
    Container(width: double.infinity, padding: const EdgeInsets.all(16), color: Colors.green.shade50,
      child: const Text('Fresh groceries • Easy ordering • Local delivery', style: TextStyle(fontWeight: FontWeight.w600))),
    Expanded(child: ListView.builder(itemCount: products.length, itemBuilder: (_, i) {
      final p = products[i];
      return ListTile(leading: Text(p.emoji, style: const TextStyle(fontSize: 28)), title: Text(p.name),
        subtitle: Text('₹${p.price}'), trailing: FilledButton(onPressed: () => setState(() => cart.add(p)), child: const Text('Add')));
    })),
    Card(margin: const EdgeInsets.all(12), child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Cart: ${cart.length} items  •  Total: ₹$total', style: const TextStyle(fontWeight: FontWeight.bold)),
      Row(children: [TextButton(onPressed: () => setState(cart.clear), child: const Text('Clear cart')), const Spacer(), FilledButton.icon(onPressed: sendWhatsAppOrder, icon: const Icon(Icons.chat), label: const Text('Order on WhatsApp'))]),
    ]))),
  ]);

  Widget adminView() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Admin dashboard', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Prototype view — add secure Firebase admin sign-in before real deployment.'),
    const SizedBox(height: 16),
    Card(child: ListTile(leading: const Icon(Icons.inventory_2), title: const Text('Products'), subtitle: Text('${products.length} sample products'))),
    Card(child: ListTile(leading: const Icon(Icons.receipt_long), title: const Text('Orders'), subtitle: Text('${orders.length} demo order(s)'))),
    ...orders.map((o) => Card(child: ListTile(title: Text(o), trailing: const Icon(Icons.more_horiz)))),
    FilledButton.icon(onPressed: () => setState(() => orders.add('Demo order #CM${1001 + orders.length} — New')), icon: const Icon(Icons.add), label: const Text('Add demo order')),
  ]);

  Widget deliveryView() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('Delivery partner', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('Assigned deliveries will appear here after backend integration.'),
    ...orders.map((o) => Card(child: ListTile(leading: const Icon(Icons.delivery_dining), title: Text(o), subtitle: const Text('Demo assignment')))),
    FilledButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Connect Firebase to update live delivery status.'))), child: const Text('Update delivery status')),
  ]);
}
