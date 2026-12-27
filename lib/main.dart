import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

// ---- থিম নোটিফায়ার ----
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier(ThemeMode.light);

Future<void> loadTheme() async {
  final prefs = await SharedPreferences.getInstance();
  final isDark = prefs.getBool('isDark') ?? false;
  appThemeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
}

Future<void> toggleTheme(bool isDark) async {
  appThemeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isDark', isDark);
}

// ---- ডিভাইস আইডি (Max 2 Admin Devices) ----
Future<String> getDeviceId() async {
  final prefs = await SharedPreferences.getInstance();
  String? id = prefs.getString('device_id');
  if (id == null) {
    final rand = Random();
    id = List.generate(16, (_) => rand.nextInt(10)).join();
    await prefs.setString('device_id', id);
  }
  return id;
}

Future<bool> canLoginOnThisDevice() async {
  try {
    final deviceId = await getDeviceId();
    final docRef = FirebaseFirestore.instance.collection('config').doc('admin_devices');
    final snap = await docRef.get();
    List<String> devices = [];
    if (snap.exists && snap.data() != null && snap.data()!['devices'] != null) {
      devices = List<String>.from((snap.data()!['devices'] as List).map((e) => e.toString()));
    }
    if (devices.contains(deviceId)) return true;
    if (devices.length >= 2) return false;
    devices.add(deviceId);
    await docRef.set({'devices': devices}, SetOptions(merge: true));
    return true;
  } catch (e) {
    return true;
  }
}

Future<void> removeThisDeviceFromAdmin() async {
  try {
    final deviceId = await getDeviceId();
    final docRef = FirebaseFirestore.instance.collection('config').doc('admin_devices');
    final snap = await docRef.get();
    if (snap.exists && snap.data() != null && snap.data()!['devices'] != null) {
      List<String> devices = List<String>.from((snap.data()!['devices'] as List).map((e) => e.toString()));
      devices.remove(deviceId);
      await docRef.set({'devices': devices}, SetOptions(merge: true));
    }
  } catch (_) {}
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await loadTheme();
  runApp(const PhoneDekboApp());
}

String formatPrice(dynamic price) {
  if (price == null) return '0';
  final num value = (price as num).toInt();
  String s = value.toString();
  if (s.length > 3) {
    return '${s.substring(0, s.length - 3)},${s.substring(s.length - 3)}';
  }
  return s;
}

// ---- Region Helper ----
String regionEmoji(String? region) {
  final r = (region ?? '').toLowerCase().trim();
  if (r == 'global') return '🌍';
  if (r == 'cn' || r == 'china') return '🇨🇳';
  if (r == 'ind' || r == 'india') return '🇮🇳';
  if (r == 'eu' || r == 'europe') return '🇪🇺';
  if (r == 'us' || r == 'usa') return '🇺🇸';
  if (r == 'uk') return '🇬🇧';
  if (r == 'jp' || r == 'japan') return '🇯🇵';
  if (r == 'kr' || r == 'korea') return '🇰🇷';
  return '🌐';
}

const List<String> availableRegions = ['Global', 'CN', 'IND', 'EU', 'US', 'UK', 'JP', 'KR', 'Other'];

// ---- Variants Helper ----
List<Map<String, dynamic>> getVariants(Map<String, dynamic> data) {
  if (data['variants'] != null && data['variants'] is List && (data['variants'] as List).isNotEmpty) {
    return (data['variants'] as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
  return [];
}

double getMinPrice(Map<String, dynamic> data) {
  final variants = getVariants(data);
  if (variants.isNotEmpty) {
    final prices = variants.map((v) => (v['price'] ?? 0) as num).toList();
    return prices.reduce((a, b) => a < b ? a : b).toDouble();
  }
  return (data['price'] ?? 0) as double;
}

double getMaxPrice(Map<String, dynamic> data) {
  final variants = getVariants(data);
  if (variants.isNotEmpty) {
    final prices = variants.map((v) => (v['price'] ?? 0) as num).toList();
    return prices.reduce((a, b) => a > b ? a : b).toDouble();
  }
  return (data['price'] ?? 0) as double;
}

// ---- আইকন ম্যাপ ----
final Map<String, IconData> availableIcons = {
  'info_outline': Icons.info_outline,
  'memory': Icons.memory,
  'sd_storage': Icons.sd_storage,
  'smartphone': Icons.smartphone,
  'camera_alt': Icons.camera_alt,
  'battery_full': Icons.battery_full,
  'system_update_alt': Icons.system_update_alt,
  'fingerprint': Icons.fingerprint,
  'android': Icons.android,
  'bolt': Icons.bolt,
  'volume_up': Icons.volume_up,
  'sim_card': Icons.sim_card,
  'sd_card': Icons.sd_card,
  'storage': Icons.storage,
  'signal_cellular_alt': Icons.signal_cellular_alt,
  'scale': Icons.scale,
  'shield': Icons.shield,
  'refresh': Icons.refresh,
  'high_quality': Icons.high_quality,
  'nfc': Icons.nfc,
  'water_drop': Icons.water_drop,
  'wifi': Icons.wifi,
  'bluetooth': Icons.bluetooth,
  'gps_fixed': Icons.gps_fixed,
  'usb': Icons.usb,
  'speaker': Icons.speaker,
  'headphones': Icons.headphones,
  'mic': Icons.mic,
  'screen_rotation': Icons.screen_rotation,
  'brightness_high': Icons.brightness_high,
  'color_lens': Icons.color_lens,
  'build': Icons.build,
  'verified': Icons.verified,
  'star': Icons.star,
  'local_offer': Icons.local_offer,
  'access_time': Icons.access_time,
  'calendar_today': Icons.calendar_today,
  'language': Icons.language,
  'security': Icons.security,
  'lock': Icons.lock,
};

IconData _getIconByName(String? iconName, String fallbackTitle) {
  if (iconName != null && availableIcons.containsKey(iconName)) {
    return availableIcons[iconName]!;
  }
  return _getIconForSpec(fallbackTitle);
}

IconData _getIconForSpec(String title) {
  final t = title.toLowerCase();
  if (t.contains('chipset')) return Icons.memory;
  if (t.contains('ram')) return Icons.sd_storage;
  if (t.contains('display') || t.contains('screen')) return Icons.smartphone;
  if (t.contains('camera')) return Icons.camera_alt;
  if (t.contains('battery')) return Icons.battery_full;
  if (t.contains('update')) return Icons.system_update_alt;
  if (t.contains('fingerprint')) return Icons.fingerprint;
  if (t.contains('os') && !t.contains('update')) return Icons.android;
  if (t.contains('charger') || t.contains('charging')) return Icons.bolt;
  if (t.contains('speaker')) return Icons.volume_up;
  if (t.contains('sim')) return Icons.sim_card;
  if (t.contains('memory slot')) return Icons.sd_card;
  if (t.contains('ufs') || t.contains('storage')) return Icons.storage;
  if (t.contains('5g') || t.contains('network')) return Icons.signal_cellular_alt;
  if (t.contains('weight')) return Icons.scale;
  if (t.contains('protection')) return Icons.shield;
  if (t.contains('refresh')) return Icons.refresh;
  if (t.contains('resolution')) return Icons.high_quality;
  return Icons.info_outline;
}

class PhoneDekboApp extends StatelessWidget {
  const PhoneDekboApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'Phone Dekbo',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            primaryColor: const Color(0xFFFF6B00),
            scaffoldBackgroundColor: const Color(0xFFFAF6F2),
            useMaterial3: true,
            brightness: Brightness.light,
            cardColor: Colors.white,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFFF6B00),
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            primaryColor: const Color(0xFFFF6B00),
            scaffoldBackgroundColor: const Color(0xFF121212),
            useMaterial3: true,
            brightness: Brightness.dark,
            cardColor: const Color(0xFF1E1E1E),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFFF6B00),
              brightness: Brightness.dark,
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}

// ---------------- Splash Screen ----------------
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );
    _controller.forward();
    Future.delayed(const Duration(milliseconds: 1200), () {
      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const AuthWrapper()));
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFF6B00),
      body: Center(
        child: ScaleTransition(
          scale: _scale,
          child: FadeTransition(
            opacity: _opacity,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 8)),
                    ],
                  ),
                  child: const Icon(Icons.phone_android, size: 60, color: Color(0xFFFF6B00)),
                ),
                const SizedBox(height: 20),
                const Text('Phone Dekbo', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                const SizedBox(height: 8),
                Text('Find your next phone', style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Auth Wrapper ----------------
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final ok = await canLoginOnThisDevice();
      if (!ok) {
        await FirebaseAuth.instance.signOut();
      }
    }
    if (mounted) {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        return MainScreen(isAdmin: snapshot.hasData);
      },
    );
  }
}

// ---------------- Main Screen ----------------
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
            const ShopsPage(),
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
            BottomNavigationBarItem(icon: Icon(Icons.store), label: 'Shops'),
          ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(begin: const Offset(0.05, 0), end: Offset.zero).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(key: ValueKey(_currentIndex), child: pages[_currentIndex]),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1E1E1E) : Colors.white,
        selectedItemColor: const Color(0xFFFF6B00),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _currentIndex = index),
        items: navItems,
      ),
    );
  }
}

// ---------------- Home Page ----------------
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _searchQuery = '';
  String _selectedBrand = 'All';
  String _selectedBudget = 'All';

  final List<Map<String, dynamic>> _budgets = [
    {'label': '5k-15k', 'min': 5000, 'max': 15000},
    {'label': '15k-25k', 'min': 15000, 'max': 25000},
    {'label': '25k-35k', 'min': 25000, 'max': 35000},
    {'label': '35k-45k', 'min': 35000, 'max': 45000},
    {'label': '45k-55k', 'min': 45000, 'max': 55000},
    {'label': '55k-65k', 'min': 55000, 'max': 65000},
    {'label': '65k-75k', 'min': 65000, 'max': 75000},
    {'label': '75k-85k', 'min': 75000, 'max': 85000},
    {'label': '85k-100k', 'min': 85000, 'max': 100000},
    {'label': '100k+', 'min': 100000, 'max': 999999999},
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFFAF6F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B00),
        elevation: 0,
        title: const Text('Phone Dekbo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white)),
        actions: [
          AnimatedRotation(
            turns: isDark ? 1 : 0,
            duration: const Duration(milliseconds: 400),
            child: IconButton(
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode, color: Colors.white),
              onPressed: () => toggleTheme(!isDark),
            ),
          ),
          StreamBuilder<User?>(
            stream: FirebaseAuth.instance.authStateChanges(),
            builder: (context, snapshot) {
              if (snapshot.hasData) {
                return IconButton(
                  icon: const Icon(Icons.logout, color: Colors.white),
                  onPressed: () async {
                    await removeThisDeviceFromAdmin();
                    await FirebaseAuth.instance.signOut();
                  },
                );
              }
              return IconButton(
                icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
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
            TextField(
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Search phone or brand...',
                hintStyle: TextStyle(color: isDark ? Colors.grey : Colors.grey.shade600),
                prefixIcon: Icon(Icons.search, color: isDark ? Colors.grey : Colors.black54),
                filled: true,
                fillColor: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFF3E8),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              ),
              onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _budgets.length + 1,
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: const Color(0xFFFF6B00), borderRadius: BorderRadius.circular(22)),
                        child: const Text('Budget', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                      ),
                    );
                  }
                  final b = _budgets[index - 1];
                  final label = b['label'] as String;
                  final isSelected = _selectedBudget == label;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedBudget = isSelected ? 'All' : label),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFFF6B00) : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFE8D6)),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _buildBrandChip('All', isDark),
                  _buildBrandChip('Xiaomi', isDark),
                  _buildBrandChip('Redmi', isDark),
                  _buildBrandChip('POCO', isDark),
                  _buildBrandChip('Samsung', isDark),
                  _buildBrandChip('Apple', isDark),
                  _buildBrandChip('iQOO', isDark),
                  _buildBrandChip('realme', isDark),
                  _buildBrandChip('OPPO', isDark),
                  _buildBrandChip('OnePlus', isDark),
                  _buildBrandChip('Google Pixel', isDark),
                  _buildBrandChip('Motorola', isDark),
                  _buildBrandChip('Vivo', isDark),
                  _buildBrandChip('Infinix', isDark),
                  _buildBrandChip('Tecno', isDark),
                  _buildBrandChip('itel', isDark),
                  _buildBrandChip('Huawei', isDark),
                  _buildBrandChip('Honor', isDark),
                  _buildBrandChip('Nothing', isDark),
                  _buildBrandChip('Nokia', isDark),
                  _buildBrandChip('ASUS', isDark),
                  _buildBrandChip('ZTE', isDark),
                  _buildBrandChip('Nubia', isDark),
                  _buildBrandChip('Lenovo', isDark),
                  _buildBrandChip('Meizu', isDark),
                  _buildBrandChip('Walton', isDark),
                  _buildBrandChip('Symphony', isDark),
                ],
              ),
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(color: const Color(0xFFFF6B00), borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(width: 8),
                Text('Popular phones', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
              ],
            ),
            const SizedBox(height: 12),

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
                  final name = (data['name'] ?? '').toString().toLowerCase().trim();
                  final brand = (data['brand'] ?? '').toString().toLowerCase().trim();
                  bool matchesSearch = name.contains(_searchQuery) || brand.contains(_searchQuery);
                  bool matchesBrand = _selectedBrand == 'All' || brand == _selectedBrand.toLowerCase().trim();

                  bool matchesBudget = true;
                  if (_selectedBudget != 'All') {
                    final budget = _budgets.firstWhere((b) => b['label'] == _selectedBudget, orElse: () => {});
                    if (budget.isNotEmpty) {
                      final minP = getMinPrice(data);
                      final maxP = getMaxPrice(data);
                      matchesBudget = (minP >= budget['min'] && minP <= budget['max']) || (maxP >= budget['min'] && maxP <= budget['max']);
                    }
                  }

                  return matchesSearch && matchesBrand && matchesBudget;
                }).toList();

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: mobiles.length,
                  itemBuilder: (context, index) {
                    final data = mobiles[index].data() as Map<String, dynamic>;
                    return _AnimatedPhoneGridCard(
                      key: ValueKey('card_${data['name']}_$index'),
                      data: data,
                      isDark: isDark,
                      index: index,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PhoneDetailPage(data: data)),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBrandChip(String brand, bool isDark) {
    bool isSelected = _selectedBrand == brand;
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: GestureDetector(
        onTap: () => setState(() => _selectedBrand = brand),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF6B00) : (isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFE8D6)),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            brand,
            style: TextStyle(
              color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Animated Grid Card ----------------
class _AnimatedPhoneGridCard extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool isDark;
  final int index;
  final VoidCallback onTap;

  const _AnimatedPhoneGridCard({
    super.key,
    required this.data,
    required this.isDark,
    required this.index,
    required this.onTap,
  });

  @override
  State<_AnimatedPhoneGridCard> createState() => _AnimatedPhoneGridCardState();
}

class _AnimatedPhoneGridCardState extends State<_AnimatedPhoneGridCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _opacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    Future.delayed(Duration(milliseconds: widget.index * 80), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final isDark = widget.isDark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    String? firstImage;
    if (data['imageUrls'] != null && (data['imageUrls'] as List).isNotEmpty) {
      firstImage = (data['imageUrls'] as List).first.toString();
    } else if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
      firstImage = data['imageUrl'].toString();
    }
    final hasImage = firstImage != null && firstImage.isNotEmpty;

    final variants = getVariants(data);
    final minPrice = getMinPrice(data);
    final maxPrice = getMaxPrice(data);

    return SlideTransition(
      position: _slide,
      child: FadeTransition(
        opacity: _opacity,
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 2,
          shadowColor: const Color(0xFFFF6B00).withOpacity(0.15),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          color: cardColor,
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Hero(
                      tag: 'phone_image_${data['name']}',
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFF8F0),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: hasImage
                              ? Image.network(firstImage!, fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.phone_android, size: 50, color: Color(0xFFFF6B00)))
                              : const Icon(Icons.phone_android, size: 50, color: Color(0xFFFF6B00)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(data['name'] ?? 'Unknown Phone', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                  const SizedBox(height: 2),
                  Text(data['brand'] ?? 'Unknown Brand', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text('${data['chipset'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.black54)),
                  const SizedBox(height: 2),
                  Text(
                    variants.isNotEmpty ? '${variants.length} variants' : '${data['ram'] ?? ''} GB RAM',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: isDark ? Colors.grey.shade400 : Colors.black54),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: const Color(0xFFFF6B00), borderRadius: BorderRadius.circular(10)),
                    child: Text(
                      variants.isNotEmpty && minPrice != maxPrice
                          ? '৳ ${formatPrice(minPrice)} – ${formatPrice(maxPrice)}'
                          : '৳ ${formatPrice(minPrice)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- Compare Page ----------------
class ComparePage extends StatefulWidget {
  const ComparePage({super.key});

  @override
  State<ComparePage> createState() => _ComparePageState();
}

class _ComparePageState extends State<ComparePage> {
  String? _selectedPhone1;
  String? _selectedPhone2;

  List<String> _getImages(Map<String, dynamic> data) {
    List<String> images = [];
    if (data['imageUrls'] != null) {
      for (var url in (data['imageUrls'] as List)) {
        if (url != null && url.toString().isNotEmpty) images.add(url.toString());
      }
    }
    if (images.isEmpty && data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
      images.add(data['imageUrl'].toString());
    }
    return images;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFFAF6F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B00),
        elevation: 0,
        title: const Text('Compare phones', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('mobiles').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('কোনো ফোন পাওয়া যায়নি।'));

          final phones = snapshot.data!.docs.map((doc) => doc.data() as Map<String, dynamic>).toList();

          _selectedPhone1 ??= phones[0]['name'];
          _selectedPhone2 ??= phones.length > 1 ? phones[1]['name'] : phones[0]['name'];

          final phone1 = phones.firstWhere((p) => p['name'] == _selectedPhone1, orElse: () => phones[0]);
          final phone2 = phones.firstWhere((p) => p['name'] == _selectedPhone2, orElse: () => phones[0]);

          final images1 = _getImages(phone1);
          final images2 = _getImages(phone2);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: _buildPhoneSelector('Phone 1', phones, _selectedPhone1!, (value) => setState(() => _selectedPhone1 = value), isDark)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildPhoneSelector('Phone 2', phones, _selectedPhone2!, (value) => setState(() => _selectedPhone2 = value), isDark)),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildImageSlider(images1, isDark)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildImageSlider(images2, isDark)),
                  ],
                ),
                const SizedBox(height: 20),
                _buildSpecRow(Icons.business, 'Brand', phone1['brand'] ?? '-', phone2['brand'] ?? '-', cardColor, isDark),
                _buildSpecRow(Icons.attach_money, 'Price', '৳ ${formatPrice(getMinPrice(phone1))}', '৳ ${formatPrice(getMinPrice(phone2))}', cardColor, isDark),
                _buildSpecRow(Icons.memory, 'Chipset', phone1['chipset'] ?? '-', phone2['chipset'] ?? '-', cardColor, isDark),
                _buildSpecRow(Icons.smartphone, 'Display', phone1['display'] ?? '-', phone2['display'] ?? '-', cardColor, isDark),
                _buildSpecRow(Icons.camera_alt, 'Camera', phone1['camera'] ?? '-', phone2['camera'] ?? '-', cardColor, isDark),
                _buildSpecRow(Icons.battery_full, 'Battery', phone1['battery'] ?? '-', phone2['battery'] ?? '-', cardColor, isDark),
                _buildSpecRow(Icons.sd_storage, 'RAM', '${phone1['ram'] ?? '-'} GB', '${phone2['ram'] ?? '-'} GB', cardColor, isDark),
                ..._buildDynamicSpecRows(phone1, phone2, cardColor, isDark),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageSlider(List<String> images, bool isDark) {
    if (images.isEmpty) {
      return Container(
        height: 160,
        decoration: BoxDecoration(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.phone_android, size: 60, color: Color(0xFFFF6B00)),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: images.length,
            itemBuilder: (context, index) {
              return Container(
                width: 130,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFF8F0), borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.all(6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(images[index], fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.phone_android, size: 60, color: Color(0xFFFF6B00))),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Text('${images.length} images • Swipe to see all', style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  List<Widget> _buildDynamicSpecRows(Map<String, dynamic> phone1, Map<String, dynamic> phone2, Color cardColor, bool isDark) {
    final specs1 = phone1['specs'] as Map<String, dynamic>? ?? {};
    final specs2 = phone2['specs'] as Map<String, dynamic>? ?? {};

    final Map<String, String> keyDisplayMap = {};
    final Map<String, String?> iconMap = {};
    final Map<String, String> lowerToKey1 = {};
    final Map<String, String> lowerToKey2 = {};

    specs1.forEach((k, v) {
      final lower = k.toString().toLowerCase().trim();
      keyDisplayMap[lower] = k.toString();
      if (v is Map) {
        lowerToKey1[lower] = (v['value'] ?? '').toString();
        iconMap[lower] = v['icon']?.toString();
      } else {
        lowerToKey1[lower] = v.toString();
      }
    });
    specs2.forEach((k, v) {
      final lower = k.toString().toLowerCase().trim();
      keyDisplayMap.putIfAbsent(lower, () => k.toString());
      if (v is Map) {
        lowerToKey2[lower] = (v['value'] ?? '').toString();
        iconMap.putIfAbsent(lower, () => v['icon']?.toString());
      } else {
        lowerToKey2[lower] = v.toString();
      }
    });

    final allLowerKeys = keyDisplayMap.keys.toList()..sort();

    return allLowerKeys.map((lowerKey) {
      final title = keyDisplayMap[lowerKey]!;
      final v1 = lowerToKey1[lowerKey] ?? '-';
      final v2 = lowerToKey2[lowerKey] ?? '-';
      final icon = _getIconByName(iconMap[lowerKey], title);
      return _buildSpecRow(icon, title, v1, v2, cardColor, isDark);
    }).toList();
  }

  Widget _buildPhoneSelector(String label, List<Map<String, dynamic>> phones, String selectedValue, Function(String) onChanged, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isDark ? Colors.grey.shade800 : Colors.grey.shade300),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedValue,
              isExpanded: true,
              dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              items: phones.map((phone) => DropdownMenuItem<String>(value: phone['name'], child: Text(phone['name'] ?? ''))).toList(),
              onChanged: (value) { if (value != null) onChanged(value); },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSpecRow(IconData icon, String title, String value1, String value2, Color cardColor, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 16),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Expanded(child: Text(value1, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black))),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          Expanded(child: Text(value2, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black))),
        ],
      ),
    );
  }
}

// ---------------- Detail Page (Region Variants সহ) ----------------
class PhoneDetailPage extends StatefulWidget {
  final Map<String, dynamic> data;
  const PhoneDetailPage({super.key, required this.data});

  @override
  State<PhoneDetailPage> createState() => _PhoneDetailPageState();
}

class _PhoneDetailPageState extends State<PhoneDetailPage> {
  int _currentImageIndex = 0;
  int _selectedVariantIndex = 0;

  List<String> _getImages() {
    List<String> images = [];
    if (widget.data['imageUrls'] != null) {
      for (var url in (widget.data['imageUrls'] as List)) {
        if (url != null && url.toString().isNotEmpty) images.add(url.toString());
      }
    }
    if (images.isEmpty && widget.data['imageUrl'] != null && widget.data['imageUrl'].toString().isNotEmpty) {
      images.add(widget.data['imageUrl'].toString());
    }
    return images;
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final images = _getImages();
    final variants = getVariants(data);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;

    final Map<String, String> allSpecs = {};
    final Map<String, String?> allSpecIcons = {};

    void addIfValid(String key, dynamic value, {String? icon}) {
      if (value != null && value.toString().trim().isNotEmpty) {
        allSpecs[key] = value.toString();
        allSpecIcons[key] = icon;
      }
    }

    addIfValid('Chipset', data['chipset']);
    addIfValid('RAM', data['ram'] != null ? '${data['ram']} GB' : null);
    addIfValid('Display', data['display']);
    addIfValid('Camera', data['camera']);
    addIfValid('Battery', data['battery']);

    if (data['specs'] != null && data['specs'] is Map) {
      (data['specs'] as Map).forEach((key, value) {
        if (value is Map) {
          addIfValid(key.toString(), value['value'], icon: value['icon']?.toString());
        } else {
          addIfValid(key.toString(), value);
        }
      });
    }

    final displayPrice = variants.isNotEmpty
        ? (variants[_selectedVariantIndex]['price'] ?? 0)
        : data['price'];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFFAF6F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B00),
        elevation: 0,
        title: Text(data['name'] ?? 'Phone Details', style: const TextStyle(color: Colors.white)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            images.isNotEmpty
                ? Column(
                    children: [
                      SizedBox(
                        height: 260,
                        child: PageView.builder(
                          itemCount: images.length,
                          onPageChanged: (index) => setState(() => _currentImageIndex = index),
                          itemBuilder: (context, index) {
                            final imageWidget = Container(
                              decoration: BoxDecoration(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFF8F0), borderRadius: BorderRadius.circular(20)),
                              padding: const EdgeInsets.all(8),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(images[index], fit: BoxFit.contain, errorBuilder: (c, e, s) => const Icon(Icons.phone_android, size: 120, color: Color(0xFFFF6B00))),
                              ),
                            );
                            if (index == 0) {
                              return Hero(tag: 'phone_image_${data['name']}', child: imageWidget);
                            }
                            return imageWidget;
                          },
                        ),
                      ),
                      if (images.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(images.length, (index) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                width: _currentImageIndex == index ? 20 : 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: _currentImageIndex == index ? const Color(0xFFFF6B00) : Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              );
                            }),
                          ),
                        ),
                    ],
                  )
                : Container(
                    height: 200,
                    width: 200,
                    decoration: BoxDecoration(color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(20)),
                    child: const Icon(Icons.phone_android, size: 100, color: Color(0xFFFF6B00)),
                  ),
            const SizedBox(height: 20),
            Text(data['name'] ?? '', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 4),
            Text(data['brand'] ?? '', style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 12),
            Text('৳ ${formatPrice(displayPrice)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFFFF6B00))),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (data['status'] != null && data['status'].toString().isNotEmpty)
                  _quickInfoChip(Icons.verified, data['status'].toString(), data['status'].toString().toLowerCase() == 'official' ? Colors.green : Colors.orange),
                if (data['storage'] != null && data['storage'].toString().isNotEmpty)
                  _quickInfoChip(Icons.sd_storage, 'ROM: ${data['storage']}', const Color(0xFFFF6B00)),
                if (data['ram'] != null && data['ram'].toString().isNotEmpty)
                  _quickInfoChip(Icons.memory, 'RAM: ${data['ram']} GB', const Color(0xFFFF6B00)),
                if (data['release'] != null && data['release'].toString().isNotEmpty)
                  _quickInfoChip(Icons.calendar_today, data['release'].toString(), Colors.blueGrey),
                if (data['network'] != null && data['network'].toString().isNotEmpty)
                  _quickInfoChip(Icons.signal_cellular_alt, data['network'].toString(), Colors.deepPurple),
              ],
            ),

            // ---- Variants Section (Region সহ) ----
            if (variants.isNotEmpty) ...[
              const SizedBox(height: 20),
              Text('Available Variants', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
              const SizedBox(height: 10),
              ...List.generate(variants.length, (index) {
                final v = variants[index];
                final isSelected = _selectedVariantIndex == index;
                final region = (v['region'] ?? '').toString();
                final emoji = regionEmoji(region);
                return GestureDetector(
                  onTap: () => setState(() => _selectedVariantIndex = index),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFFF6B00).withOpacity(0.15) : cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? const Color(0xFFFF6B00) : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                region.isNotEmpty ? region : 'Standard',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isDark ? Colors.white : Colors.black,
                                ),
                              ),
                              Text(
                                '${v['ram']} GB RAM • ${v['storage']} GB',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.grey.shade400 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '৳ ${formatPrice(v['price'])}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: isSelected ? const Color(0xFFFF6B00) : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],

            const SizedBox(height: 20),
            Text('Specifications', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
            const SizedBox(height: 10),
            if (allSpecs.isEmpty)
              const Text('কোনো স্পেসিফিকেশন নেই।', style: TextStyle(color: Colors.grey))
            else
              ...allSpecs.entries.map((entry) {
                final icon = _getIconByName(allSpecIcons[entry.key], entry.key);
                return _specItem(icon, entry.key, entry.value, cardColor, isDark);
              }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _quickInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _specItem(IconData icon, String title, String value, Color cardColor, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFFF6B00)),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          const Spacer(),
          Expanded(
            child: Text(value, textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: isDark ? Colors.white : Colors.black)),
          ),
        ],
      ),
    );
  }
}

// ---------------- Admin Login ----------------
class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _loading = false;

  void login() async {
    setState(() => _loading = true);
    try {
      final allowed = await canLoginOnThisDevice();
      if (!allowed) {
        setState(() => _loading = false);
        if (mounted) {
          showDialog(
            context: context,
            builder: (c) => AlertDialog(
              title: const Text('Device Limit Reached'),
              content: const Text('এই অ্যাকাউন্ট ইতিমধ্যে ২টি ডিভাইসে লগইন করা আছে। নতুন ডিভাইসে লগইন করা যাবে না।'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c), child: const Text('OK')),
              ],
            ),
          );
        }
        return;
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('লগইন ব্যর্থ: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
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
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B00), foregroundColor: Colors.white),
              onPressed: _loading ? null : login,
              child: _loading ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Mobile Admin Page (Region Variants সহ) ----------------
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
                subtitle: Text('৳ ${formatPrice(getMinPrice(data))} | ${data['brand']}'),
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
        backgroundColor: const Color(0xFFFF6B00),
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _showMobileDialog(context, null, {}),
      ),
    );
  }

  void _showMobileDialog(BuildContext context, String? docId, Map<String, dynamic> data) {
    final nameController = TextEditingController(text: data['name']);
    final brandController = TextEditingController(text: data['brand']);
    final priceController = TextEditingController(text: formatPrice(data['price']));
    final chipsetController = TextEditingController(text: data['chipset']);
    final ramController = TextEditingController(text: data['ram']);
    final displayController = TextEditingController(text: data['display']);
    final cameraController = TextEditingController(text: data['camera']);
    final batteryController = TextEditingController(text: data['battery']);
    final statusController = TextEditingController(text: data['status'] ?? '');
    final storageController = TextEditingController(text: data['storage'] ?? '');
    final releaseController = TextEditingController(text: data['release'] ?? '');
    final networkController = TextEditingController(text: data['network'] ?? '');

    String initialImageUrls = '';
    if (data['imageUrls'] != null && (data['imageUrls'] as List).isNotEmpty) {
      initialImageUrls = (data['imageUrls'] as List).join(', ');
    } else if (data['imageUrl'] != null) {
      initialImageUrls = data['imageUrl'].toString();
    }
    final imageUrlsController = TextEditingController(text: initialImageUrls);

    Map<String, Map<String, String>> specsMap = {};
    if (data['specs'] != null && data['specs'] is Map) {
      (data['specs'] as Map).forEach((k, v) {
        if (v is Map) {
          specsMap[k.toString()] = {
            'value': (v['value'] ?? '').toString(),
            'icon': (v['icon'] ?? 'info_outline').toString(),
          };
        } else {
          specsMap[k.toString()] = {
            'value': v.toString(),
            'icon': 'info_outline',
          };
        }
      });
    }

    List<Map<String, dynamic>> variantsList = getVariants(data);

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          void addSpecField() {
            final keyCtrl = TextEditingController();
            final valCtrl = TextEditingController();
            String selectedIcon = 'info_outline';
            showDialog(
              context: context,
              builder: (c) => StatefulBuilder(
                builder: (c, setS) {
                  return AlertDialog(
                    title: const Text('Add Specification'),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(controller: keyCtrl, decoration: const InputDecoration(labelText: 'Field Name (e.g. NFC)')),
                          TextField(controller: valCtrl, decoration: const InputDecoration(labelText: 'Value (e.g. Yes)')),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: selectedIcon,
                            decoration: const InputDecoration(labelText: 'Icon'),
                            isExpanded: true,
                            items: availableIcons.keys.map((name) {
                              return DropdownMenuItem<String>(
                                value: name,
                                child: Row(
                                  children: [
                                    Icon(availableIcons[name], size: 20, color: const Color(0xFFFF6B00)),
                                    const SizedBox(width: 8),
                                    Text(name),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) setS(() => selectedIcon = v);
                            },
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                      ElevatedButton(
                        onPressed: () {
                          if (keyCtrl.text.trim().isNotEmpty && valCtrl.text.trim().isNotEmpty) {
                            setState(() {
                              specsMap[keyCtrl.text.trim()] = {
                                'value': valCtrl.text.trim(),
                                'icon': selectedIcon,
                              };
                            });
                          }
                          Navigator.pop(c);
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  );
                },
              ),
            );
          }

          void addVariant() {
            String selectedRegion = availableRegions[0];
            final ramCtrl = TextEditingController();
            final storageCtrl = TextEditingController();
            final priceCtrl = TextEditingController();
            showDialog(
              context: context,
              builder: (c) => StatefulBuilder(
                builder: (c, setS) {
                  return AlertDialog(
                    title: const Text('Add Variant'),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          DropdownButtonFormField<String>(
                            value: selectedRegion,
                            decoration: const InputDecoration(labelText: 'Region'),
                            isExpanded: true,
                            items: availableRegions.map((r) {
                              return DropdownMenuItem<String>(
                                value: r,
                                child: Text('${regionEmoji(r)} $r'),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null) setS(() => selectedRegion = v);
                            },
                          ),
                          TextField(controller: ramCtrl, decoration: const InputDecoration(labelText: 'RAM (e.g. 8)'), keyboardType: TextInputType.number),
                          TextField(controller: storageCtrl, decoration: const InputDecoration(labelText: 'Storage (e.g. 256)')),
                          TextField(controller: priceCtrl, decoration: const InputDecoration(labelText: 'Price'), keyboardType: TextInputType.number),
                        ],
                      ),
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                      ElevatedButton(
                        onPressed: () {
                          if (ramCtrl.text.trim().isNotEmpty && storageCtrl.text.trim().isNotEmpty && priceCtrl.text.trim().isNotEmpty) {
                            setState(() {
                              variantsList.add({
                                'region': selectedRegion,
                                'ram': ramCtrl.text.trim(),
                                'storage': storageCtrl.text.trim(),
                                'price': double.tryParse(priceCtrl.text.replaceAll(',', '')) ?? 0,
                              });
                            });
                          }
                          Navigator.pop(c);
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  );
                },
              ),
            );
          }

          return AlertDialog(
            title: Text(docId == null ? 'Add Mobile' : 'Edit Mobile'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Mobile Name')),
                  TextField(controller: brandController, decoration: const InputDecoration(labelText: 'Brand (e.g. Xiaomi)')),
                  TextField(
                    controller: priceController,
                    decoration: const InputDecoration(labelText: 'Base Price (if no variants)'),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  ),
                  TextField(controller: chipsetController, decoration: const InputDecoration(labelText: 'Chipset')),
                  TextField(controller: ramController, decoration: const InputDecoration(labelText: 'RAM (GB)')),
                  TextField(controller: displayController, decoration: const InputDecoration(labelText: 'Display')),
                  TextField(controller: cameraController, decoration: const InputDecoration(labelText: 'Camera')),
                  TextField(controller: batteryController, decoration: const InputDecoration(labelText: 'Battery')),
                  TextField(controller: statusController, decoration: const InputDecoration(labelText: 'Status (Official/Unofficial)')),
                  TextField(controller: storageController, decoration: const InputDecoration(labelText: 'Storage / ROM (e.g. 256GB / 512GB)')),
                  TextField(controller: releaseController, decoration: const InputDecoration(labelText: 'Release Date (e.g. Dec 2026)')),
                  TextField(controller: networkController, decoration: const InputDecoration(labelText: 'Network (e.g. 5G)')),
                  TextField(
                    controller: imageUrlsController,
                    decoration: const InputDecoration(labelText: 'Image URLs (comma separated)', hintText: 'link1, link2, link3'),
                    maxLines: 3,
                  ),

                  // ---- Variants ----
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Variants (Region/RAM/Storage/Price):', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        onPressed: addVariant,
                        icon: const Icon(Icons.add, size: 18, color: Color(0xFFFF6B00)),
                        label: const Text('Add', style: TextStyle(color: Color(0xFFFF6B00))),
                      ),
                    ],
                  ),
                  ...List.generate(variantsList.length, (i) {
                    final v = variantsList[i];
                    final reg = (v['region'] ?? '').toString();
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Text(regionEmoji(reg), style: const TextStyle(fontSize: 20)),
                      title: Text('${reg.isNotEmpty ? reg : 'Standard'} • ${v['ram']} GB • ${v['storage']} GB'),
                      subtitle: Text('৳ ${formatPrice(v['price'])}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            variantsList.removeAt(i);
                          });
                        },
                      ),
                    );
                  }).toList(),

                  // ---- Extra Specs ----
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Extra Specifications:', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextButton.icon(
                        onPressed: addSpecField,
                        icon: const Icon(Icons.add, size: 18, color: Color(0xFFFF6B00)),
                        label: const Text('Add', style: TextStyle(color: Color(0xFFFF6B00))),
                      ),
                    ],
                  ),
                  ...specsMap.entries.map((entry) {
                    final entryIcon = _getIconByName(entry.value['icon'], entry.key);
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(entryIcon, color: const Color(0xFFFF6B00), size: 20),
                      title: Text(entry.key),
                      subtitle: Text(entry.value['value'] ?? ''),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                            onPressed: () {
                              final editKeyCtrl = TextEditingController(text: entry.key);
                              final editValCtrl = TextEditingController(text: entry.value['value'] ?? '');
                              String editIcon = entry.value['icon'] ?? 'info_outline';
                              showDialog(
                                context: context,
                                builder: (c) => StatefulBuilder(
                                  builder: (c, setS) {
                                    return AlertDialog(
                                      title: const Text('Edit Specification'),
                                      content: SingleChildScrollView(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            TextField(controller: editKeyCtrl, decoration: const InputDecoration(labelText: 'Field Name')),
                                            TextField(controller: editValCtrl, decoration: const InputDecoration(labelText: 'Value')),
                                            const SizedBox(height: 12),
                                            DropdownButtonFormField<String>(
                                              value: editIcon,
                                              decoration: const InputDecoration(labelText: 'Icon'),
                                              isExpanded: true,
                                              items: availableIcons.keys.map((name) {
                                                return DropdownMenuItem<String>(
                                                  value: name,
                                                  child: Row(
                                                    children: [
                                                      Icon(availableIcons[name], size: 20, color: const Color(0xFFFF6B00)),
                                                      const SizedBox(width: 8),
                                                      Text(name),
                                                    ],
                                                  ),
                                                );
                                              }).toList(),
                                              onChanged: (v) {
                                                if (v != null) setS(() => editIcon = v);
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(c), child: const Text('Cancel')),
                                        ElevatedButton(
                                          onPressed: () {
                                            setState(() {
                                              specsMap.remove(entry.key);
                                              if (editKeyCtrl.text.trim().isNotEmpty && editValCtrl.text.trim().isNotEmpty) {
                                                specsMap[editKeyCtrl.text.trim()] = {
                                                  'value': editValCtrl.text.trim(),
                                                  'icon': editIcon,
                                                };
                                              }
                                            });
                                            Navigator.pop(c);
                                          },
                                          child: const Text('Save'),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                            onPressed: () {
                              setState(() {
                                specsMap.remove(entry.key);
                              });
                            },
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () async {
                  final urls = imageUrlsController.text
                      .split(',')
                      .map((e) => e.trim())
                      .where((e) => e.isNotEmpty)
                      .toList();

                  final newData = {
                    'name': nameController.text,
                    'brand': brandController.text,
                    'price': double.tryParse(priceController.text.replaceAll(',', '')) ?? 0,
                    'chipset': chipsetController.text,
                    'ram': ramController.text,
                    'display': displayController.text,
                    'camera': cameraController.text,
                    'battery': batteryController.text,
                    'status': statusController.text,
                    'storage': storageController.text,
                    'release': releaseController.text,
                    'network': networkController.text,
                    'imageUrls': urls,
                    'imageUrl': urls.isNotEmpty ? urls.first : '',
                    'specs': specsMap,
                    'variants': variantsList,
                  };
                  if (docId == null) {
                    await FirebaseFirestore.instance.collection('mobiles').add(newData);
                  } else {
                    await FirebaseFirestore.instance.collection('mobiles').doc(docId).update(newData);
                  }
                  Navigator.pop(dialogContext);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ---------------- Shops Page ----------------
class ShopsPage extends StatelessWidget {
  const ShopsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6B00),
        elevation: 0,
        title: const Text('Shops', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('shops').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('কোনো দোকান পাওয়া যায়নি।'));
          }
          final shops = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: shops.length,
            itemBuilder: (context, index) {
              final data = shops[index].data() as Map<String, dynamic>;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: const Icon(Icons.store, color: Color(0xFFFF6B00), size: 32),
                  title: Text(data['shopName'] ?? 'No Shop Name', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(data['address'] ?? ''),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ---------------- Shop Admin Page ----------------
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
        backgroundColor: const Color(0xFFFF6B00),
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
