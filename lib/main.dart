import 'package:flutter/material.dart';

void main() => runApp(const PhoneKinboApp());

class PhoneKinboApp extends StatelessWidget {
  const PhoneKinboApp({super.key});

  @override
  Widget build(BuildContext context) {
    const orange = Color(0xFFFF7A00);
    return MaterialApp(
      title: 'Phone Kinbo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: orange),
        scaffoldBackgroundColor: const Color(0xFFF7F7F9),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F7F9),
          foregroundColor: Color(0xFF171717),
          centerTitle: false,
        ),
      ),
      home: const MainScreen(),
    );
  }
}

class Phone {
  final String name, brand, chipset, display, camera, battery, price;
  final int ram, storage, batteryMah, score;
  const Phone({
    required this.name, required this.brand, required this.chipset,
    required this.display, required this.camera, required this.battery,
    required this.price, required this.ram, required this.storage,
    required this.batteryMah, required this.score,
  });
}

const phones = <Phone>[
  Phone(name: 'Redmi Note 15 Pro 5G', brand: 'Xiaomi', chipset: 'Dimensity 7400',
    display: '6.7-inch AMOLED, 120Hz', camera: '200MP main', battery: '6000mAh',
    price: '৳ 35,000', ram: 8, storage: 256, batteryMah: 6000, score: 78),
  Phone(name: 'Samsung Galaxy A56 5G', brand: 'Samsung', chipset: 'Exynos 1580',
    display: '6.7-inch Super AMOLED, 120Hz', camera: '50MP main', battery: '5000mAh',
    price: '৳ 42,000', ram: 8, storage: 256, batteryMah: 5000, score: 75),
  Phone(name: 'iQOO Z10 5G', brand: 'iQOO', chipset: 'Snapdragon 7s Gen 3',
    display: '6.77-inch AMOLED, 120Hz', camera: '50MP main', battery: '7300mAh',
    price: '৳ 30,000', ram: 8, storage: 256, batteryMah: 7300, score: 81),
  Phone(name: 'Realme 14 Pro 5G', brand: 'realme', chipset: 'Dimensity 7300',
    display: '6.7-inch OLED, 120Hz', camera: '50MP main', battery: '6000mAh',
    price: '৳ 32,000', ram: 8, storage: 256, batteryMah: 6000, score: 73),
  Phone(name: 'Google Pixel 8', brand: 'Google', chipset: 'Tensor G3',
    display: '6.2-inch OLED, 120Hz', camera: '50MP main', battery: '4575mAh',
    price: '৳ 45,000', ram: 8, storage: 128, batteryMah: 4575, score: 80),
];

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  String query = '';
  String brand = 'All';
  int first = 0;
  int second = 1;

  List<Phone> get filtered => phones.where((p) {
    final q = query.toLowerCase();
    return (p.name.toLowerCase().contains(q) || p.brand.toLowerCase().contains(q))
        && (brand == 'All' || p.brand == brand);
  }).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [
          Icon(Icons.smartphone, color: Color(0xFFFF7A00), size: 28),
          SizedBox(width: 8),
          Text('Phone Kinbo', style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
        actions: [
          IconButton(onPressed: () => setState(() => tab = 1),
            icon: const Icon(Icons.compare_arrows_rounded)),
          const SizedBox(width: 8),
        ],
      ),
      body: tab == 0 ? homePage() : comparePage(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.compare_arrows), label: 'Compare'),
        ],
      ),
    );
  }

  Widget homePage() {
    final list = filtered;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFF8A00), Color(0xFFFFB347)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Find your next phone', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
            SizedBox(height: 6),
            Text('Search, explore and compare smartphones.', style: TextStyle(color: Colors.white)),
          ]),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: InputDecoration(
            hintText: 'Search phone or brand...',
            prefixIcon: const Icon(Icons.search),
            filled: true, fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
          ),
          onChanged: (v) => setState(() => query = v),
        ),
        const SizedBox(height: 12),
        SizedBox(height: 42, child: ListView(
          scrollDirection: Axis.horizontal,
          children: ['All', 'Xiaomi', 'Samsung', 'iQOO', 'realme', 'Google'].map((b) =>
            Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
              label: Text(b), selected: brand == b,
              onSelected: (_) => setState(() => brand = b),
            )),
          ).toList(),
        )),
        const SizedBox(height: 8),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Popular phones', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          Text('${list.length} phones', style: TextStyle(color: Colors.grey.shade600)),
        ]),
        const SizedBox(height: 8),
        if (list.isEmpty) const Padding(
          padding: EdgeInsets.all(30), child: Center(child: Text('No phones found. Try another search.')),
        ),
        ...list.map(phoneCard),
      ],
    );
  }

  Widget phoneCard(Phone p) {
    return Card(
      color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 76, height: 92,
            decoration: BoxDecoration(color: const Color(0xFFFFF1E3), borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.smartphone_rounded, size: 48, color: Color(0xFFFF7A00)),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text(p.brand, style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 6),
            Text(p.chipset, style: const TextStyle(fontSize: 13)),
            Text('${p.ram}GB RAM • ${p.storage}GB storage', style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 5),
            Text(p.price, style: const TextStyle(color: Color(0xFFE66A00), fontWeight: FontWeight.bold)),
          ])),
          IconButton(
            tooltip: 'Compare this phone',
            onPressed: () {
              final index = phones.indexOf(p);
              setState(() { first = index; second = (index + 1) % phones.length; tab = 1; });
            },
            icon: const Icon(Icons.compare_arrows, color: Color(0xFFFF7A00)),
          ),
        ]),
      ),
    );
  }

  Widget comparePage() {
    final a = phones[first], b = phones[second];
    final winner = a.score >= b.score ? a : b;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Compare phones', style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: phoneDropdown('Phone 1', first, (v) => setState(() { first = v!; if (first == second) second = (first + 1) % phones.length; }))),
          const SizedBox(width: 10),
          Expanded(child: phoneDropdown('Phone 2', second, (v) => setState(() { second = v!; if (first == second) first = (second + 1) % phones.length; }))),
        ]),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: const Color(0xFFFFF1E3), borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            const Icon(Icons.emoji_events, color: Color(0xFFE66A00), size: 32),
            const Text('Higher overall score', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(winner.name, style: const TextStyle(fontSize: 18, color: Color(0xFFE66A00), fontWeight: FontWeight.w800)),
            Text('Demo score: ${winner.score}/100', style: TextStyle(color: Colors.grey.shade700)),
          ]),
        ),
        const SizedBox(height: 16),
        comparisonRow('Brand', a.brand, b.brand),
        comparisonRow('Chipset', a.chipset, b.chipset),
        comparisonRow('Display', a.display, b.display),
        comparisonRow('Camera', a.camera, b.camera),
        comparisonRow('Battery', a.battery, b.battery),
        comparisonRow('RAM', '${a.ram} GB', '${b.ram} GB'),
        comparisonRow('Storage', '${a.storage} GB', '${b.storage} GB'),
        comparisonRow('Price', a.price, b.price),
        const SizedBox(height: 12),
        Text('Note: Sample specifications and prices are illustrative. Verify current Bangladesh variants and prices before buying.',
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
      ],
    );
  }

  Widget phoneDropdown(String label, int value, ValueChanged<int?> onChanged) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      DropdownButtonFormField<int>(
        value: value, isExpanded: true,
        decoration: InputDecoration(filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
        items: List.generate(phones.length, (i) => DropdownMenuItem(
          value: i, child: Text(phones[i].name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
        )),
        onChanged: onChanged,
      ),
    ]);
  }

  Widget comparisonRow(String title, String left, String right) {
    return Card(
      color: Colors.white, elevation: 0,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(children: [
          Expanded(child: Text(left, style: const TextStyle(fontWeight: FontWeight.w600))),
          SizedBox(width: 82, child: Text(title, textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12))),
          Expanded(child: Text(right, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
        ]),
      ),
    );
  }
}
