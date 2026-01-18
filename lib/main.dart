// main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: '
https://ivntxnuncbzfzysekqmm.supabase.co', // ← ضع رابط مشروعك
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml2bnR4bnVuY2J6Znp5c2VrcW1tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg2MzM2OTYsImV4cCI6MjA4NDIwOTY5Nn0.CkKbor2ilrUlHD-q_deLRym96amwhPXKW9iA30aHkW4', // ← ضع مفتاح anon
  );

  runApp(const ShoghlanaApp());
}

final supabase = Supabase.instance.client;

// ==================== التطبيق الرئيسي ====================
class ShoghlanaApp extends StatelessWidget {
  const ShoghlanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شغلانة - Shoghlana',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      supportedLocales: const [Locale('ar', 'EG')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        fontFamily: 'Cairo',
        primarySwatch: Colors.teal,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F5F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
          iconTheme: IconThemeData(color: Colors.black87),
          titleTextStyle: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Cairo',
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ==================== النماذج (Models) ====================
class UserProfile {
  final String id;
  final String? fullName;
  final String? avatarUrl;
  final String? bio;
  final String? jobTitle;
  final double balance;
  final bool isVerified;

  UserProfile({
    required this.id,
    this.fullName,
    this.avatarUrl,
    this.bio,
    this.jobTitle,
    this.balance = 0,
    this.isVerified = false,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        fullName: json['full_name'],
        avatarUrl: json['avatar_url'],
        bio: json['bio'],
        jobTitle: json['job_title'],
        balance: (json['balance'] ?? 0).toDouble(),
        isVerified: json['is_verified'] ?? false,
      );
}

class Category {
  final int id;
  final String name;
  final String? imageUrl;

  Category({required this.id, required this.name, this.imageUrl});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'],
        name: json['name'],
        imageUrl: json['image_url'],
      );
}

class ServiceModel {
  final int id;
  final String userId;
  final String title;
  final String? description;
  final List<String> tags;
  final List<String> images;
  final bool isRemote;
  final DateTime createdAt;
  final UserProfile? user;
  final List<ServicePackage> packages;

  ServiceModel({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.tags = const [],
    this.images = const [],
    this.isRemote = true,
    required this.createdAt,
    this.user,
    this.packages = const [],
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
        id: json['id'],
        userId: json['user_id'],
        title: json['title'],
        description: json['description'],
        tags: List<String>.from(json['tags'] ?? []),
        images: List<String>.from(json['images'] ?? []),
        isRemote: json['is_remote'] ?? true,
        createdAt: DateTime.parse(json['created_at']),
        user: json['profiles'] != null
            ? UserProfile.fromJson(json['profiles'])
            : null,
        packages: (json['service_packages'] as List?)
                ?.map((p) => ServicePackage.fromJson(p))
                .toList() ??
            [],
      );
}

class ServicePackage {
  final int? id;
  final String packageType;
  final String? description;
  final double price;
  final int deliveryDays;

  ServicePackage({
    this.id,
    required this.packageType,
    this.description,
    required this.price,
    required this.deliveryDays,
  });

  factory ServicePackage.fromJson(Map<String, dynamic> json) => ServicePackage(
        id: json['id'],
        packageType: json['package_type'],
        description: json['description'],
        price: (json['price'] ?? 0).toDouble(),
        deliveryDays: json['delivery_days'] ?? 1,
      );

  Map<String, dynamic> toJson() => {
        'package_type': packageType,
        'description': description,
        'price': price,
        'delivery_days': deliveryDays,
      };
}

class Project {
  final int id;
  final String userId;
  final String title;
  final String? description;
  final double? minBudget;
  final double? maxBudget;
  final String status;
  final bool isRemote;
  final List<String> tags;
  final DateTime createdAt;
  final UserProfile? user;
  final int offersCount;

  Project({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.minBudget,
    this.maxBudget,
    this.status = 'open',
    this.isRemote = true,
    this.tags = const [],
    required this.createdAt,
    this.user,
    this.offersCount = 0,
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'],
        userId: json['user_id'],
        title: json['title'],
        description: json['description'],
        minBudget: json['min_budget']?.toDouble(),
        maxBudget: json['max_budget']?.toDouble(),
        status: json['status'] ?? 'open',
        isRemote: json['is_remote'] ?? true,
        tags: List<String>.from(json['tags'] ?? []),
        createdAt: DateTime.parse(json['created_at']),
        user: json['profiles'] != null
            ? UserProfile.fromJson(json['profiles'])
            : null,
        offersCount: json['offers_count'] ?? 0,
      );
}

class OrderModel {
  final int id;
  final String title;
  final String clientName;
  final String? clientAvatar;
  final double price;
  final String status;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.title,
    required this.clientName,
    this.clientAvatar,
    required this.price,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'],
        title: json['title'] ?? json['services']?['title'] ?? 'طلب جديد',
        clientName: json['buyer']?['full_name'] ?? 'عميل',
        clientAvatar: json['buyer']?['avatar_url'],
        price: (json['price'] ?? 0).toDouble(),
        status: json['status'] ?? 'pending',
        createdAt: DateTime.parse(json['created_at']),
      );
}

// ==================== خدمات قاعدة البيانات ====================
class DatabaseService {
  // Profile
  Future<UserProfile?> getProfile(String userId) async {
    try {
      final response =
          await supabase.from('profiles').select().eq('id', userId).single();
      return UserProfile.fromJson(response);
    } catch (e) {
      return null;
    }
  }

  Future<void> updateProfile(String id, Map<String, dynamic> data) async {
    await supabase.from('profiles').update(data).eq('id', id);
  }

  // Categories
  Future<List<Category>> getCategories() async {
    final response = await supabase.from('categories').select().order('id');
    return (response as List).map((e) => Category.fromJson(e)).toList();
  }

  // Services
  Future<List<ServiceModel>> getServices({int limit = 10}) async {
    final response = await supabase
        .from('services')
        .select('*, profiles(*), service_packages(*)')
        .eq('is_active', true)
        .order('created_at', ascending: false)
        .limit(limit);
    return (response as List).map((e) => ServiceModel.fromJson(e)).toList();
  }

  Future<List<ServiceModel>> getUserServices(String userId) async {
    final response = await supabase
        .from('services')
        .select('*, service_packages(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (response as List).map((e) => ServiceModel.fromJson(e)).toList();
  }

  Future<int> createService({
    required String userId,
    required String title,
    required String description,
    required int categoryId,
    required List<String> tags,
    required bool isRemote,
    required String paymentMethod,
    required List<ServicePackage> packages,
  }) async {
    final serviceResponse = await supabase.from('services').insert({
      'user_id': userId,
      'title': title,
      'description': description,
      'category_id': categoryId,
      'tags': tags,
      'is_remote': isRemote,
      'payment_method': paymentMethod,
    }).select().single();

    final serviceId = serviceResponse['id'];

    for (var pkg in packages) {
      if (pkg.price > 0) {
        await supabase.from('service_packages').insert({
          'service_id': serviceId,
          ...pkg.toJson(),
        });
      }
    }

    return serviceId;
  }

  // Projects
  Future<List<Project>> getProjects({String? filter, int limit = 20}) async {
    var query = supabase
        .from('projects')
        .select('*, profiles(*)')
        .eq('status', 'open');

    if (filter == 'remote') {
      query = query.eq('is_remote', true);
    } else if (filter == 'onsite') {
      query = query.eq('is_remote', false);
    }

    final response =
        await query.order('created_at', ascending: false).limit(limit);
    return (response as List).map((e) => Project.fromJson(e)).toList();
  }

  Future<void> submitOffer({
    required int projectId,
    required String userId,
    required double price,
    required int deliveryDays,
    required String message,
  }) async {
    await supabase.from('project_offers').insert({
      'project_id': projectId,
      'user_id': userId,
      'price': price,
      'delivery_days': deliveryDays,
      'message': message,
    });
  }

  // Orders
  Future<List<OrderModel>> getUserOrders(String userId,
      {required bool asSeller}) async {
    final field = asSeller ? 'seller_id' : 'buyer_id';
    final response = await supabase
        .from('orders')
        .select('*, services(*), buyer:profiles!buyer_id(*)')
        .eq(field, userId)
        .order('created_at', ascending: false);
    return (response as List).map((e) => OrderModel.fromJson(e)).toList();
  }

  Future<void> updateOrderStatus(int orderId, String status) async {
    await supabase.from('orders').update({'status': status}).eq('id', orderId);
  }
}

// ==================== شاشة البداية ====================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final session = supabase.auth.currentSession;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            session != null ? const MainNavigation() : const LoginScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF00BFA5), Color(0xFF00897B)],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work_rounded, size: 100, color: Colors.white),
              SizedBox(height: 20),
              Text(
                "شغلانة",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "منصة الخدمات المصغرة",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              SizedBox(height: 50),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== شاشة تسجيل الدخول ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  Future<void> _login() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _showError('الرجاء ملء جميع الحقول');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      }
    } catch (e) {
      _showError('خطأ في تسجيل الدخول');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 60),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF00BFA5).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.work_rounded,
                  size: 60,
                  color: Color(0xFF00BFA5),
                ),
              ),
              const SizedBox(height: 30),
              const Text(
                "مرحباً بعودتك!",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                "سجل دخولك للمتابعة",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: "البريد الإلكتروني",
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: "كلمة المرور",
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00BFA5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "تسجيل الدخول",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("ليس لديك حساب؟"),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text(
                      "سجل الآن",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== شاشة التسجيل ====================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    if (_nameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {
      _showError('الرجاء ملء جميع الحقول');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        data: {'full_name': _nameController.text.trim()},
      );
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainNavigation()),
        );
      }
    } catch (e) {
      _showError('خطأ في التسجيل');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("إنشاء حساب جديد")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "الاسم الكامل",
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "البريد الإلكتروني",
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "كلمة المرور",
                prefixIcon: const Icon(Icons.lock_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _register,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFA5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "إنشاء الحساب",
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== التنقل الرئيسي ====================
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    MyTasksScreen(),
    AddServiceScreen(),
    ProjectsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_rounded, "الرئيسية"),
                _navItem(1, Icons.assignment_rounded, "مهماتي"),
                _buildCenterButton(),
                _navItem(3, Icons.search_rounded, "المشاريع"),
                _navItem(4, Icons.more_horiz, "المزيد"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF00BFA5) : Colors.grey,
            size: 26,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? const Color(0xFF00BFA5) : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterButton() {
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = 2),
      child: Container(
        width: 56,
        height: 56,
        transform: Matrix4.translationValues(0, -15, 0),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.orange,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}

// ==================== الشاشة الرئيسية ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = DatabaseService();
  UserProfile? _profile;
  List<Category> _categories = [];
  List<ServiceModel> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId != null) {
        _profile = await _db.getProfile(userId);
      }
      _categories = await _db.getCategories();
      _services = await _db.getServices();
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildHeader(),
                    _buildBanner(),
                    _buildSection("خدمات مميزة", _buildServicesSection()),
                    _buildSection("فئات الخدمات", _buildCategoriesSection()),
                    _buildSection("مقدمو الخدمات", _buildProvidersSection()),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00BFA5), Color(0xFF00897B)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "الرصيد المتاح",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  Text(
                    "EGP ${_profile?.balance.toStringAsFixed(0) ?? '0'}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  _headerIcon(Icons.notifications_outlined),
                  const SizedBox(width: 12),
                  _headerIcon(Icons.search),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white, size: 22),
    );
  }

  Widget _buildBanner() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF00897B), Color(0xFF00695C)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "تحديثات جديدة لأمان واحترافية أكبر",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF00897B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("اعرف المزيد"),
                ),
              ],
            ),
          ),
          const Icon(Icons.security, size: 60, color: Colors.white24),
        ],
      ),
    );
  }

  Widget _buildSection(String title, Widget content) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "المزيد",
                style: TextStyle(
                  color: Color(0xFF00BFA5),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        content,
      ],
    );
  }

  Widget _buildServicesSection() {
    if (_services.isEmpty) {
      return Container(
        height: 150,
        alignment: Alignment.center,
        child: const Text("لا توجد خدمات", style: TextStyle(color: Colors.grey)),
      );
    }

    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _services.length,
        itemBuilder: (context, i) {
          final service = _services[i];
          return Container(
            width: 280,
            margin: const EdgeInsets.only(left: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(
                        service.user?.avatarUrl ??
                            'https://i.pravatar.cc/100?u=${service.userId}',
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.user?.fullName ?? 'مستخدم',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            service.user?.jobTitle ?? '',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  service.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const Spacer(),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Colors.grey,
                    ),
                    Text(
                      service.isRemote ? " عن بعد" : " حضوري",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoriesSection() {
    final defaultCategories = [
      {'name': 'تسويق', 'color': Colors.blue},
      {'name': 'إستشارات', 'color': Colors.orange},
      {'name': 'دعم الأعمال', 'color': Colors.purple},
    ];

    return SizedBox(
      height: 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.isEmpty ? defaultCategories.length : _categories.length,
        itemBuilder: (context, i) {
          final name = _categories.isEmpty
              ? defaultCategories[i]['name'] as String
              : _categories[i].name;
          return Container(
            width: 110,
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              image: DecorationImage(
                image: NetworkImage(
                  _categories.isNotEmpty && _categories[i].imageUrl != null
                      ? _categories[i].imageUrl!
                      : 'https://picsum.photos/seed/$name/200',
                ),
                fit: BoxFit.cover,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
              alignment: Alignment.bottomCenter,
              padding: const EdgeInsets.all(10),
              child: Text(
                name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProvidersSection() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 5,
        itemBuilder: (context, i) {
          return Container(
            width: 160,
            margin: const EdgeInsets.only(left: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              children: [
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(12)),
                    image: DecorationImage(
                      image: NetworkImage('https://picsum.photos/seed/bg$i/300'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -25),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: CircleAvatar(
                      radius: 25,
                      backgroundImage: NetworkImage(
                        'https://i.pravatar.cc/100?u=$i',
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -15),
                  child: Column(
                    children: [
                      Text(
                        ['أحمد محمد', 'سارة علي', 'محمد خالد', 'نور أحمد', 'علي حسن'][i],
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Text(
                        "مصمم جرافيك",
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ==================== شاشة مهماتي ====================
class MyTasksScreen extends StatefulWidget {
  const MyTasksScreen({super.key});

  @override
  State<MyTasksScreen> createState() => _MyTasksScreenState();
}

class _MyTasksScreenState extends State<MyTasksScreen> {
  final _db = DatabaseService();
  bool _showTasks = true;
  List<OrderModel> _orders = [];
  List<ServiceModel> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId != null) {
        _orders = await _db.getUserOrders(userId, asSeller: true);
        _services = await _db.getUserServices(userId);
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _buildHeader(),
          _buildTabs(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _showTasks
                    ? _buildTasksList()
                    : _buildServicesList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00BFA5), Color(0xFF00897B)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "مهماتي",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _showTasks = true),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: _showTasks ? const Color(0xFF00BFA5) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "المهام",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _showTasks ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _showTasks = false),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !_showTasks ? const Color(0xFF00BFA5) : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  "الخدمات",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: !_showTasks ? Colors.white : Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTasksList() {
    // بيانات تجريبية للعرض
    final demoOrders = [
      {
        'name': 'أحمد المصري',
        'title': 'طلب خدمة "تصميم شعار احترافي للشركات"',
        'price': 1500,
        'status': 'قيد المراجعة',
        'avatar': 'https://i.pravatar.cc/100?u=1',
      },
      {
        'name': 'سارة علي',
        'title': 'طلب خدمة "تصوير فيديوهات يوتيوب"',
        'price': 900,
        'status': 'قيد التنفيذ',
        'avatar': 'https://i.pravatar.cc/100?u=2',
      },
    ];

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _orders.isEmpty ? demoOrders.length : _orders.length,
      itemBuilder: (context, i) {
        if (_orders.isEmpty) {
          final order = demoOrders[i];
          return _buildOrderCard(
            name: order['name'] as String,
            title: order['title'] as String,
            price: order['price'] as int,
            status: order['status'] as String,
            avatar: order['avatar'] as String,
          );
        }
        final order = _orders[i];
        return _buildOrderCard(
          name: order.clientName,
          title: order.title,
          price: order.price.toInt(),
          status: order.status,
          avatar: order.clientAvatar,
        );
      },
    );
  }

  Widget _buildOrderCard({
    required String name,
    required String title,
    required int price,
    required String status,
    String? avatar,
  }) {
    final statusColor = status == 'قيد المراجعة' || status == 'pending'
        ? Colors.orange
        : Colors.blue;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status == 'pending' ? 'قيد المراجعة' : status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: NetworkImage(
                  avatar ?? 'https://i.pravatar.cc/100',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      title,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Text(
                "EGP $price",
                style: const TextStyle(
                  color: Color(0xFF00BFA5),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00BFA5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "قبول",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text("رفض"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServicesList() {
    if (_services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_outline, size: 80, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              "ليس لديك خدمات نشطة",
              style: TextStyle(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
              ),
              child: const Text(
                "أضف خدمة جديدة",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _services.length,
      itemBuilder: (context, i) {
        final service = _services[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(service.title),
            subtitle: Text(
              service.packages.isNotEmpty
                  ? "EGP ${service.packages.first.price}"
                  : "",
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }
}

// ==================== شاشة إضافة خدمة ====================
class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _db = DatabaseService();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagController = TextEditingController();

  List<String> _tags = [];
  bool _isRemote = true;
  String _paymentMethod = 'meen';
  String _selectedPackage = 'basic';
  bool _hasSpecialConditions = false;
  bool _isLoading = false;
  int? _selectedCategory;
  List<Category> _categories = [];

  // باقات الخدمة
  final Map<String, Map<String, dynamic>> _packages = {
    'basic': {'desc': '', 'price': '', 'days': ''},
    'medium': {'desc': '', 'price': '', 'days': ''},
    'advanced': {'desc': '', 'price': '', 'days': ''},
  };

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    _categories = await _db.getCategories();
    if (mounted) setState(() {});
  }

  Future<void> _submitService() async {
    if (_titleController.text.isEmpty) {
      _showError('الرجاء إدخال عنوان الخدمة');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) throw Exception('غير مسجل');

      final packages = <ServicePackage>[];
      _packages.forEach((type, data) {
        if (data['price'].toString().isNotEmpty) {
          packages.add(ServicePackage(
            packageType: type,
            description: data['desc'],
            price: double.tryParse(data['price']) ?? 0,
            deliveryDays: int.tryParse(data['days']) ?? 1,
          ));
        }
      });

      await _db.createService(
        userId: userId,
        title: _titleController.text,
        description: _descController.text,
        categoryId: _selectedCategory ?? 1,
        tags: _tags,
        isRemote: _isRemote,
        paymentMethod: _paymentMethod,
        packages: packages,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم نشر الخدمة بنجاح!'),
            backgroundColor: Colors.green,
          ),
        );
        // إعادة تعيين الحقول
        _titleController.clear();
        _descController.clear();
        setState(() {
          _tags = [];
          _packages.forEach((key, value) {
            value['desc'] = '';
            value['price'] = '';
            value['days'] = '';
          });
        });
      }
    } catch (e) {
      _showError('خطأ في نشر الخدمة');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: const Text("أضف خدمتك"),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // رفع صورة
            _buildUploadSection(),
            const SizedBox(height: 20),

            // عنوان الخدمة
            _buildInputField(
              label: "عنوان الخدمة",
              hint: "مثال: تصميم شعار احترافي للشركات",
              controller: _titleController,
            ),
            const SizedBox(height: 16),

            // تفاصيل الخدمة
            _buildInputField(
              label: "تفاصيل الخدمة",
              hint: "صف خدمتك بدقة واذكر ما ستقدمه للعميل...",
              controller: _descController,
              maxLines: 4,
            ),
            const SizedBox(height: 16),

            // التصنيف
            _buildCategorySelector(),
            const SizedBox(height: 16),

            // الكلمات الدلالية
            _buildTagsSection(),
            const SizedBox(height: 16),

            // الخدمة متوفرة عن بعد
            _buildSwitchOption(
              "الخدمة متوفرة عن بعد",
              _isRemote,
              (val) => setState(() => _isRemote = val),
            ),
            const SizedBox(height: 16),

            // طرق الدفع
            _buildPaymentMethods(),
            const SizedBox(height: 16),

            // شروط خاصة
            _buildSwitchOption(
              "لديك شروط خاصة",
              _hasSpecialConditions,
              (val) => setState(() => _hasSpecialConditions = val),
            ),
            const SizedBox(height: 20),

            // الباقات
            _buildPackagesSection(),
            const SizedBox(height: 30),

            // زر النشر
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BFA5),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            "نشر الخدمة",
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadSection() {
    return Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF00BFA5),
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_upload_outlined,
            size: 50,
            color: const Color(0xFF00BFA5).withOpacity(0.7),
          ),
          const SizedBox(height: 8),
          const Text(
            "ارفع صورة أو فيديو",
            style: TextStyle(
              color: Color(0xFF00BFA5),
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text(
            "اضغط لاختيار ملف",
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade200),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "التصنيف الخاص بالخدمات",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: _selectedCategory,
              hint: const Text("الأقسام"),
              items: _categories.map((cat) {
                return DropdownMenuItem(
                  value: cat.id,
                  child: Text(cat.name),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "الكلمات الدلالية",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _tagController,
                decoration: InputDecoration(
                  hintText: "أضف كلمات مفتاحية",
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                if (_tagController.text.isNotEmpty) {
                  setState(() {
                    _tags.add(_tagController.text);
                    _tagController.clear();
                  });
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BFA5),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                "إضافة",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        if (_tags.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              return Chip(
                label: Text(tag),
                deleteIcon: const Icon(Icons.close, size: 18),
                onDeleted: () => setState(() => _tags.remove(tag)),
                backgroundColor: const Color(0xFF00BFA5).withOpacity(0.1),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _buildSwitchOption(String label, bool value, Function(bool) onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF00BFA5),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethods() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "طرق الدفع",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _paymentChip("مين", "meen"),
            const SizedBox(width: 8),
            _paymentChip("كاش", "cash"),
            const SizedBox(width: 8),
            _paymentChip("محفظة مطلوب", "wallet"),
          ],
        ),
      ],
    );
  }

  Widget _paymentChip(String label, String value) {
    final isSelected = _paymentMethod == value;
    return GestureDetector(
      onTap: () => setState(() => _paymentMethod = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00BFA5) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF00BFA5) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildPackagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "أضف باقاتك",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        // تبويبات الباقات
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _packageTab("الاساسية", "basic"),
              _packageTab("المتوسطة", "medium"),
              _packageTab("المتقدمة", "advanced"),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // نموذج الباقة المحددة
        _buildPackageForm(),
      ],
    );
  }

  Widget _packageTab(String label, String type) {
    final isSelected = _selectedPackage == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedPackage = type),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFE8F5E9) : Colors.white,
          border: Border(
            right: BorderSide(
              color: isSelected ? const Color(0xFF00BFA5) : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? const Color(0xFF00BFA5) : Colors.grey,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildPackageForm() {
    final pkg = _packages[_selectedPackage]!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF00BFA5).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "تفاصيل الباقة",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            onChanged: (val) => pkg['desc'] = val,
            decoration: InputDecoration(
              hintText: "يجب ان لا يقل عن 10 حرف",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("سعر الباقة"),
                    const SizedBox(height: 4),
                    TextField(
                      onChanged: (val) => pkg['price'] = val,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "EGP",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("مدة التسليم (أيام)"),
                    const SizedBox(height: 4),
                    TextField(
                      onChanged: (val) => pkg['days'] = val,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: "أيام",
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== شاشة المشاريع ====================
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final _db = DatabaseService();
  List<Project> _projects = [];
  bool _isLoading = true;
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() => _isLoading = true);
    try {
      _projects = await _db.getProjects(
        filter: _selectedFilter == 'all' ? null : _selectedFilter,
      );
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Column(
        children: [
          _buildHeader(),
          _buildFilters(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildProjectsList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 20),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00BFA5), Color(0xFF00897B)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "المشاريع المتاحة",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.search, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _filterChip("شخصياً & عن بعد", "all"),
          const SizedBox(width: 8),
          _filterChip("+50 كم", "50km"),
          const SizedBox(width: 8),
          _filterChip("كل الأسعار", "prices"),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = value);
        _loadProjects();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00BFA5) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF00BFA5) : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildProjectsList() {
    // بيانات تجريبية
    final demoProjects = [
      {
        'title': 'محتاج ناس في مجال المبيعات',
        'user': 'محمد أحمد',
        'date': '04 سبتمبر 2025',
        'price': 2000,
        'offers': 7,
        'tags': ['مبيعات', 'تسويق'],
        'isRemote': true,
      },
      {
        'title': 'فويس اوفر اقل من دقيقة لفيديو اعلاني',
        'user': 'سارة محمد',
        'date': '02 سبتمبر 2025',
        'price': 400,
        'offers': 9,
        'tags': ['تسويق صوتي'],
        'isRemote': true,
      },
    ];

    final projects = _projects.isEmpty ? demoProjects : null;

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _projects.isEmpty ? demoProjects.length : _projects.length,
      itemBuilder: (context, i) {
        if (projects != null) {
          final p = projects[i];
          return _buildProjectCard(
            title: p['title'] as String,
            userName: p['user'] as String,
            date: p['date'] as String,
            price: p['price'] as int,
            offers: p['offers'] as int,
            tags: p['tags'] as List<String>,
            isRemote: p['isRemote'] as bool,
          );
        }
        final project = _projects[i];
        return _buildProjectCard(
          title: project.title,
          userName: project.user?.fullName ?? 'مستخدم',
          date: _formatDate(project.createdAt),
          price: project.maxBudget?.toInt() ?? 0,
          offers: project.offersCount,
          tags: project.tags,
          isRemote: project.isRemote,
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  Widget _buildProjectCard({
    required String title,
    required String userName,
    required String date,
    required int price,
    required int offers,
    required List<String> tags,
    required bool isRemote,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey,
                child: Icon(Icons.person, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Row(
                      children: [
                        Icon(
                          isRemote ? Icons.wifi : Icons.location_on,
                          size: 14,
                          color: Colors.grey,
                        ),
                        Text(
                          isRemote ? " عن بعد" : " حضوري",
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          date,
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tag,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              );
            }).toList(),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.people_outline, size: 18, color: Colors.teal),
                  const SizedBox(width: 4),
                  Text(
                    "$offers عروض",
                    style: const TextStyle(color: Colors.teal),
                  ),
                ],
              ),
              Text(
                "EGP ${price.toString().replaceAllMapped(
                      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                      (Match m) => '${m[1]},',
                    )}",
                style: const TextStyle(
                  color: Color(0xFF00BFA5),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ==================== شاشة الملف الشخصي ====================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _db = DatabaseService();
  UserProfile? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId != null) {
        _profile = await _db.getProfile(userId);
      }
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),
                  _buildAddServiceButton(),
                  _buildBalanceCard(),
                  _buildMenuSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF00BFA5), Color(0xFF00897B)],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundImage: NetworkImage(
              _profile?.avatarUrl ?? 'https://i.pravatar.cc/150?u=profile',
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "أهلاً, ${_profile?.fullName ?? 'Mohamed'}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "مرحباً بعودتك!",
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddServiceButton() {
    return Container(
      margin: const EdgeInsets.all(16),
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "+ أضف خدمة جديدة",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF00BFA5),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.account_balance_wallet_outlined),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "الرصيد المتاح",
                style: TextStyle(color: Colors.grey),
              ),
              Text(
                "EGP ${_profile?.balance.toStringAsFixed(0) ?? '0'}",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _menuItem(Icons.person_outline, "ملفك الشخصي"),
          _divider(),
          _menuItem(Icons.settings_outlined, "حسابك"),
          _divider(),
          _menuItem(Icons.dashboard_outlined, "لوحة التحكم"),
          _divider(),
          _menuItem(Icons.verified_user_outlined, "توثيق الحساب"),
          const SizedBox(height: 16),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                "الدفع",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          _menuItem(Icons.receipt_long_outlined, "كشف حساب"),
          _divider(),
          _menuItem(Icons.payment_outlined, "طرق الدفع"),
          const SizedBox(height: 16),
          _menuItem(
            Icons.logout,
            "تسجيل الخروج",
            color: Colors.red,
            onTap: _logout,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _menuItem(
    IconData icon,
    String title, {
    Color color = Colors.black87,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.w500, color: color),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
    );
  }

  Widget _divider() {
    return Divider(height: 1, indent: 70, color: Colors.grey.shade200);
  }
}