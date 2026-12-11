import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const PhoneKinboApp());
}

class PhoneKinboApp extends StatelessWidget {
  const PhoneKinboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phone Kinbo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFFF57C00),
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        useMaterial3: true,
      ),
      home: const AuthWrapper(),
    );
  }
}

// ১. লগইন চেক (Auth Wrapper)
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) {
          return const MainScreen(isAdmin: true); // লগইন থাকলে অ্যাডমিন প্যানেল দেখাবে
        }
        return const MainScreen(isAdmin: false); // লগইন না থাকলে ইউজার প্যানেল দেখাবে
      },
    );
  }
}

// ২. মেইন স্ক্রিন (ইউজার এবং অ্যাডমিনের জন্য আলাদা ট্যাব)
class MainScreen extends StatefulWidget {
  final bool isAdmin;
  const MainScreen({super.key, required this.isAdmin});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = widget.isAdmin
        ? [
            const HomePage(),
            const ComparePage(),
            const MobileAdminPage(),
            const ShopAdminPage(),
          ]
        : [
            const HomePage(),
            const ComparePage(),
          ];

    final List<BottomNavigationBarItem> navItems = widget.isAdmin
        ? const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.compare_arrows), label: 'Compare'),
            BottomNavigationBarItem(icon: Icon(Icons.phone_android), label: 'Mobiles'),
            BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Shops'),
          ]
        : const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.compare_arrows), label: 'Compare'),
          ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFFF57C00),
        unselectedItemColor: Colors.grey,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: navItems,
      ),
    );
  }
}

// ---------------- হোম পেজ ----------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  String _selectedBrand = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Phone Kinbo',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return IconButton(
                  icon: const Icon(Icons.logout, color: Colors.red),
                  onPressed: () => FirebaseAuth.instance.signOut(),
                );
              }
              return IconButton(
                icon: const Icon(Icons.admin_panel_settings, color: Colors.black),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminLoginPage()));
                },
              );
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ব্যানার
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFFFA726), Color(0xFFF57C00)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Find your next phone', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  SizedBox(height: 8),
                  Text('Search, explore and compare smartphones.', style: TextStyle(color: Colors.white70, fontSize: 14)),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // সার্চ বার
            TextField(
              decoration: InputDecoration(
                hintText: 'Search phone or brand...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 20),

            // ব্র্যান্ড ফিল্টার
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildBrandChip('All'),
                  _buildBrandChip('Xiaomi'),
                  _buildBrandChip('Samsung'),
                  _buildBrandChip('iQOO'),
                  _buildBrandChip('realme'),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text('Popular phones', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            // ফায়ারবেস থেকে ফোন লিস্ট
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('mobiles').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('কোনো ফোন পাওয়া যায়নি।'));
                }

                var mobiles = snapshot.data!.docs;
                mobiles = mobiles.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final name = (data['name'] ?? '').toString().toLowerCase();
                  final brand = (data['brand'] ?? '').toString().toLowerCase();
                  bool matchesSearch = name.contains(_searchQuery) || brand.contains(_searchQuery);
                  bool matchesBrand = _selectedBrand == 'All' || brand == _selectedBrand.toLowerCase();
                  return matchesSearch && matchesBrand;
                }).toList();

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: mobiles.length,
                  itemBuilder: (context, index) {
                    final data = mobiles[index].data() as Map<String, dynamic>;
                    return _buildPhoneCard(data);
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandChip(String brand) {
    bool isSelected = _selectedBrand == brand;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(brand),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedBrand = brand;
          });
        },
        selectedColor: const Color(0xFFFFE0B2),
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? const Color(0xFFF57C00) : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildPhoneCard(Map<String, dynamic> data) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Container(
              width: 80,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.phone_android, size: 40, color: Color(0xFFF57C00)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data['name'] ?? 'Unknown Phone', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(data['brand'] ?? 'Unknown Brand', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Text('${data['chipset'] ?? ''} • ${data['ram'] ?? ''} GB RAM', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                  const SizedBox(height: 8),
                  Text('৳ ${data['price'] ?? '0'}', style: const TextStyle(color: Color(0xFFF57C00), fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.compare_arrows, color: Color(0xFFF57C00)),
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- কম্পেয়ার পেজ ----------------
class ComparePage extends StatelessWidget {
  const ComparePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Compare phones', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(child: _buildPhoneSelector('Phone 1', 'Redmi Note 15 Pro 5G')),
                const SizedBox(width: 10),
                Expanded(child: _buildPhoneSelector('Phone 2', 'Samsung Galaxy A56 5G')),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(20)),
              child: const Column(
                children: [
                  Icon(Icons.emoji_events, size: 40, color: Color(0xFFF57C00)),
                  SizedBox(height: 10),
                  Text('Higher overall score', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Redmi Note 15 Pro 5G', style: TextStyle(color: Color(0xFFF57C00), fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('Demo score: 78/100', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _buildSpecRow('Brand', 'Xiaomi', 'Samsung'),
            _buildSpecRow('Chipset', 'Dimensity 7400', 'Exynos 1580'),
            _buildSpecRow('Display', '6.7-inch AMOLED', '6.7-inch Super AMOLED'),
            _buildSpecRow('Camera', '200MP main', '50MP main'),
            _buildSpecRow('Battery', '6000mAh', '5000mAh'),
            _buildSpecRow('RAM', '8 GB', '8 GB'),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneSelector(String label, String phoneName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(phoneName, overflow: TextOverflow.ellipsis)),
              const Icon(Icons.arrow_drop_down),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSpecRow(String title, String value1, String value2) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(child: Text(value1, style: const TextStyle(fontWeight: FontWeight.bold))),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
          Expanded(child: Text(value2, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}

// ---------------- ৩. অ্যাডমিন লগইন পেজ ----------------
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();

  void login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('লগইন ব্যর্থ: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Admin Gmail')),
            const SizedBox(height: 10),
            TextField(controller: _passController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF57C00), foregroundColor: Colors.white),
              onPressed: login, 
              child: const Text('Login')
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- ৪. মোবাইল অ্যাডমিন প্যানেল ----------------
class MobileAdminPage extends StatelessWidget {
  const MobileAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Mobiles')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('mobiles').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final mobiles = snapshot.data!.docs;
          return ListView.builder(
            itemCount: mobiles.length,
            itemBuilder: (context, index) {
              final data = mobiles[index].data() as Map<String, dynamic>;
              return ListTile(
                title: Text(data['name'] ?? 'No Name'),
                subtitle: Text('৳ ${data['price']} | ${data['brand']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showMobileDialog(context, mobiles[index].id, data),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => FirebaseFirestore.instance.collection('mobiles').doc(mobiles[index].id).delete(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF57C00),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showMobileDialog(context, null, {}),
      ),
    );
  }

  void _showMobileDialog(BuildContext context, String? docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);
    final brandController = TextEditingController(text: data['brand']);
    final priceController = TextEditingController(text: data['price']?.toString());
    final chipsetController = TextEditingController(text: data['chipset']);
    final ramController = TextEditingController(text: data['ram']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docId == null ? 'Add Mobile' : 'Edit Mobile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Mobile Name')),
              TextField(controller: brandController, decoration: const InputDecoration(labelText: 'Brand (e.g. Xiaomi)')),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
              TextField(controller: chipsetController, decoration: const InputDecoration(labelText: 'Chipset')),
              TextField(controller: ramController, decoration: const InputDecoration(labelText: 'RAM (GB)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newData = {
                'name': nameController.text,
                'brand': brandController.text,
                'price': double.tryParse(priceController.text) ?? 0,
                'chipset': chipsetController.text,
                'ram': ramController.text,
              };
              if (docId == null) {
                await FirebaseFirestore.instance.collection('mobiles').add(newData);
              } else {
                await FirebaseFirestore.instance.collection('mobiles').doc(docId).update(newData);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ---------------- ৫. দোকান অ্যাডমিন প্যানেল ----------------
class ShopAdminPage extends StatelessWidget {
  const ShopAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Shops')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('shops').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final shops = snapshot.data!.docs;
          return ListView.builder(
            itemCount: shops.length,
            itemBuilder: (context, index) {
              final data = shops[index].data() as Map<String, dynamic>;
              return ListTile(
                title: Text(data['shopName'] ?? 'No Shop Name'),
                subtitle: Text(data['address'] ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => _showShopDialog(context, shops[index].id, data),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => FirebaseFirestore.instance.collection('shops').doc(shops[index].id).delete(),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFF57C00),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showShopDialog(context, null, {}),
      ),
    );
  }

  void _showShopDialog(BuildContext context, String? docId, Map<String, dynamic> data) {
    final shopController = TextEditingController(text: data['shopName']);
    final addressController = TextEditingController(text: data['address']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docId == null ? 'Add Shop' : 'Edit Shop'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: shopController, decoration: const InputDecoration(labelText: 'Shop Name')),
            TextField(controller: addressController, decoration: const InputDecoration(labelText: 'Address')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final newData = {
                'shopName': shopController.text,
                'address': addressController.text,
              };
              if (docId == null) {
                await FirebaseFirestore.instance.collection('shops').add(newData);
              } else {
                await FirebaseFirestore.instance.collection('shops').doc(docId).update(newData);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
