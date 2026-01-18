// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ivntxnuncbzfzysekqmm.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Iml2bnR4bnVuY2J6Znp5c2VrcW1tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg2MzM2OTYsImV4cCI6MjA4NDIwOTY5Nn0.CkKbor2ilrUlHD-q_deLRym96amwhPXKW9iA30aHkW4',
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: const ShoghlanaApp(),
    ),
  );
}

final supabase = Supabase.instance.client;

// ==================== Constants ====================
class AppColors {
  static const primary = Color(0xFF00BFA5);
  static const primaryDark = Color(0xFF00897B);
  static const secondary = Color(0xFFFF9800);
  static const background = Color(0xFFF5F5F5);
  static const white = Colors.white;
  static const error = Colors.red;
  static const success = Colors.green;
}

// ==================== App State ====================
class AppState extends ChangeNotifier {
  UserProfile? _currentUser;
  List<Category> _categories = [];
  bool _isLoading = false;

  UserProfile? get currentUser => _currentUser;
  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _currentUser != null;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<void> loadCurrentUser() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId != null) {
      try {
        final response = await supabase
            .from('profiles')
            .select()
            .eq('id', userId)
            .single();
        _currentUser = UserProfile.fromJson(response);
        notifyListeners();
      } catch (e) {
        debugPrint('Error loading user: $e');
      }
    }
  }

  Future<void> loadCategories() async {
    try {
      final response = await supabase
          .from('categories')
          .select()
          .filter('parent_id', 'is', null)
          .eq('is_active', true)
          .order('sort_order');
      _categories = (response as List).map((e) => Category.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    }
  }

  void setCurrentUser(UserProfile? user) {
    _currentUser = user;
    notifyListeners();
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }
}

// ==================== Models ====================
class UserProfile {
  final String id;
  final String? fullName;
  final String? avatarUrl;
  final String? bio;
  final String? jobTitle;
  final String? phone;
  final String? location;
  final double balance;
  final bool isVerified;
  final double rating;
  final int totalReviews;
  final int completedOrders;
  final bool isSpecialNeeds;
  final String? specialNeedsCardUrl;
  final bool specialNeedsVerified;
  final DateTime? createdAt;

  UserProfile({
    required this.id,
    this.fullName,
    this.avatarUrl,
    this.bio,
    this.jobTitle,
    this.phone,
    this.location,
    this.balance = 0,
    this.isVerified = false,
    this.rating = 0,
    this.totalReviews = 0,
    this.completedOrders = 0,
    this.isSpecialNeeds = false,
    this.specialNeedsCardUrl,
    this.specialNeedsVerified = false,
    this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'],
        fullName: json['full_name'],
        avatarUrl: json['avatar_url'],
        bio: json['bio'],
        jobTitle: json['job_title'],
        phone: json['phone'],
        location: json['location'],
        balance: (json['balance'] ?? 0).toDouble(),
        isVerified: json['is_verified'] ?? false,
        rating: (json['rating'] ?? 0).toDouble(),
        totalReviews: json['total_reviews'] ?? 0,
        completedOrders: json['completed_orders'] ?? 0,
        isSpecialNeeds: json['is_special_needs'] ?? false,
        specialNeedsCardUrl: json['special_needs_card_url'],
        specialNeedsVerified: json['special_needs_verified'] ?? false,
        createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      );
}

class Category {
  final int id;
  final String name;
  final String? nameEn;
  final String? description;
  final String? imageUrl;
  final String? icon;
  final int? parentId;
  final bool isActive;

  Category({
    required this.id,
    required this.name,
    this.nameEn,
    this.description,
    this.imageUrl,
    this.icon,
    this.parentId,
    this.isActive = true,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'],
        name: json['name'],
        nameEn: json['name_en'],
        description: json['description'],
        imageUrl: json['image_url'],
        icon: json['icon'],
        parentId: json['parent_id'],
        isActive: json['is_active'] ?? true,
      );
}

class ServiceModel {
  final int id;
  final String userId;
  final int? categoryId;
  final String title;
  final String? description;
  final List<String> tags;
  final List<String> images;
  final bool isRemote;
  final bool isActive;
  final double rating;
  final int totalReviews;
  final int totalOrders;
  final DateTime createdAt;
  final UserProfile? user;
  final Category? category;
  final List<ServicePackage> packages;

  ServiceModel({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    this.description,
    this.tags = const [],
    this.images = const [],
    this.isRemote = true,
    this.isActive = true,
    this.rating = 0,
    this.totalReviews = 0,
    this.totalOrders = 0,
    required this.createdAt,
    this.user,
    this.category,
    this.packages = const [],
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
        id: json['id'],
        userId: json['user_id'],
        categoryId: json['category_id'],
        title: json['title'],
        description: json['description'],
        tags: List<String>.from(json['tags'] ?? []),
        images: List<String>.from(json['images'] ?? []),
        isRemote: json['is_remote'] ?? true,
        isActive: json['is_active'] ?? true,
        rating: (json['rating'] ?? 0).toDouble(),
        totalReviews: json['total_reviews'] ?? 0,
        totalOrders: json['total_orders'] ?? 0,
        createdAt: DateTime.parse(json['created_at']),
        user: json['profiles'] != null ? UserProfile.fromJson(json['profiles']) : null,
        category: json['categories'] != null ? Category.fromJson(json['categories']) : null,
        packages: (json['service_packages'] as List?)?.map((p) => ServicePackage.fromJson(p)).toList() ?? [],
      );

  double get minPrice {
    if (packages.isEmpty) return 0;
    return packages.map((p) => p.price).reduce((a, b) => a < b ? a : b);
  }
}

class ServicePackage {
  final int? id;
  final int? serviceId;
  final String packageType;
  final String? description;
  final double price;
  final int deliveryDays;
  final int revisions;
  final List<String> features;

  ServicePackage({
    this.id,
    this.serviceId,
    required this.packageType,
    this.description,
    required this.price,
    required this.deliveryDays,
    this.revisions = 1,
    this.features = const [],
  });

  factory ServicePackage.fromJson(Map<String, dynamic> json) => ServicePackage(
        id: json['id'],
        serviceId: json['service_id'],
        packageType: json['package_type'],
        description: json['description'],
        price: (json['price'] ?? 0).toDouble(),
        deliveryDays: json['delivery_days'] ?? 1,
        revisions: json['revisions'] ?? 1,
        features: List<String>.from(json['features'] ?? []),
      );

  String get typeName {
    switch (packageType) {
      case 'basic':
        return 'الأساسية';
      case 'medium':
        return 'المتوسطة';
      case 'advanced':
        return 'المتقدمة';
      default:
        return packageType;
    }
  }
}

class Project {
  final int id;
  final String userId;
  final int? categoryId;
  final String title;
  final String? description;
  final double? minBudget;
  final double? maxBudget;
  final String status;
  final bool isRemote;
  final String? location;
  final List<String> tags;
  final DateTime? deadline;
  final int offersCount;
  final DateTime createdAt;
  final UserProfile? user;
  final Category? category;

  Project({
    required this.id,
    required this.userId,
    this.categoryId,
    required this.title,
    this.description,
    this.minBudget,
    this.maxBudget,
    this.status = 'open',
    this.isRemote = true,
    this.location,
    this.tags = const [],
    this.deadline,
    this.offersCount = 0,
    required this.createdAt,
    this.user,
    this.category,
  });

  factory Project.fromJson(Map<String, dynamic> json) => Project(
        id: json['id'],
        userId: json['user_id'],
        categoryId: json['category_id'],
        title: json['title'],
        description: json['description'],
        minBudget: json['min_budget']?.toDouble(),
        maxBudget: json['max_budget']?.toDouble(),
        status: json['status'] ?? 'open',
        isRemote: json['is_remote'] ?? true,
        location: json['location'],
        tags: List<String>.from(json['tags'] ?? []),
        deadline: json['deadline'] != null ? DateTime.parse(json['deadline']) : null,
        offersCount: json['offers_count'] ?? 0,
        createdAt: DateTime.parse(json['created_at']),
        user: json['profiles'] != null ? UserProfile.fromJson(json['profiles']) : null,
        category: json['categories'] != null ? Category.fromJson(json['categories']) : null,
      );
}

class OrderModel {
  final int id;
  final int? serviceId;
  final int? packageId;
  final int? projectId;
  final String buyerId;
  final String sellerId;
  final String? title;
  final double price;
  final String status;
  final DateTime? deliveryDate;
  final DateTime createdAt;
  final UserProfile? buyer;
  final UserProfile? seller;
  final ServiceModel? service;

  OrderModel({
    required this.id,
    this.serviceId,
    this.packageId,
    this.projectId,
    required this.buyerId,
    required this.sellerId,
    this.title,
    required this.price,
    required this.status,
    this.deliveryDate,
    required this.createdAt,
    this.buyer,
    this.seller,
    this.service,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: json['id'],
        serviceId: json['service_id'],
        packageId: json['package_id'],
        projectId: json['project_id'],
        buyerId: json['buyer_id'],
        sellerId: json['seller_id'],
        title: json['title'],
        price: (json['price'] ?? 0).toDouble(),
        status: json['status'] ?? 'pending',
        deliveryDate: json['delivery_date'] != null ? DateTime.parse(json['delivery_date']) : null,
        createdAt: DateTime.parse(json['created_at']),
        buyer: json['buyer'] != null ? UserProfile.fromJson(json['buyer']) : null,
        seller: json['seller'] != null ? UserProfile.fromJson(json['seller']) : null,
        service: json['services'] != null ? ServiceModel.fromJson(json['services']) : null,
      );

  String get statusText {
    switch (status) {
      case 'pending': return 'قيد المراجعة';
      case 'accepted': return 'تم القبول';
      case 'rejected': return 'مرفوض';
      case 'in_progress': return 'قيد التنفيذ';
      case 'delivered': return 'تم التسليم';
      case 'revision': return 'طلب تعديل';
      case 'completed': return 'مكتمل';
      case 'cancelled': return 'ملغي';
      case 'disputed': return 'متنازع عليه';
      default: return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'accepted':
      case 'in_progress': return Colors.blue;
      case 'delivered': return Colors.purple;
      case 'completed': return Colors.green;
      case 'rejected':
      case 'cancelled': return Colors.red;
      case 'revision': return Colors.amber;
      case 'disputed': return Colors.deepOrange;
      default: return Colors.grey;
    }
  }
}

// ==================== App ====================
class ShoghlanaApp extends StatelessWidget {
  const ShoghlanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'شغلانة',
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
        primaryColor: AppColors.primary,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white,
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
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade200),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}

// ==================== Splash Screen ====================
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

    final appState = context.read<AppState>();
    await appState.loadCategories();

    final session = supabase.auth.currentSession;
    if (session != null) {
      await appState.loadCurrentUser();
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => session != null ? const MainNavigation() : const WelcomeScreen(),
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
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work_rounded, size: 100, color: Colors.white),
              SizedBox(height: 24),
              Text(
                "شغلانة",
                style: TextStyle(color: Colors.white, fontSize: 42, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                "منصة الخدمات المصغرة",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
              SizedBox(height: 60),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== Welcome Screen ====================
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.primaryDark],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                const Icon(Icons.work_rounded, size: 100, color: Colors.white),
                const SizedBox(height: 24),
                const Text(
                  "مرحباً بك في شغلانة",
                  style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                const Text(
                  "منصة تجمع بين أصحاب الخدمات والباحثين عنها\nابدأ رحلتك معنا الآن",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
                ),
                const Spacer(),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.primary,
                    ),
                    child: const Text("إنشاء حساب جديد", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white, width: 2),
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("تسجيل الدخول", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== Login Screen ====================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (mounted) {
        await context.read<AppState>().loadCurrentUser();
        if (mounted) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigation()),
            (route) => false,
          );
        }
      }
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('حدث خطأ غير متوقع');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("تسجيل الدخول", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text("أدخل بياناتك للمتابعة", style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
                const SizedBox(height: 40),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: "البريد الإلكتروني",
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'مطلوب';
                    if (!v.contains('@')) return 'بريد غير صحيح';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: "كلمة المرور",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'مطلوب';
                    if (v.length < 6) return 'كلمة المرور قصيرة';
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("تسجيل الدخول", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("ليس لديك حساب؟"),
                    TextButton(
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterScreen()),
                      ),
                      child: const Text("سجل الآن", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== Register Screen ====================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isSpecialNeeds = false;
  File? _specialNeedsCard;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickSpecialNeedsCard() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );

    if (image != null) {
      setState(() => _specialNeedsCard = File(image.path));
    }
  }

  Future<String?> _uploadSpecialNeedsCard(String userId) async {
    if (_specialNeedsCard == null) return null;

    try {
      final path = '$userId/special_needs_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await supabase.storage.from('documents').upload(
            path,
            _specialNeedsCard!,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      return supabase.storage.from('documents').getPublicUrl(path);
    } catch (e) {
      debugPrint('Error uploading card: $e');
      return null;
    }
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    if (_isSpecialNeeds && _specialNeedsCard == null) {
      _showError('يرجى رفع صورة كارنيه الخدمات المتكاملة');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        data: {'full_name': _nameController.text.trim()},
      );

      if (response.user == null) {
        throw Exception('فشل إنشاء الحساب');
      }

      final userId = response.user!.id;

      String? cardUrl;
      if (_isSpecialNeeds && _specialNeedsCard != null) {
        cardUrl = await _uploadSpecialNeedsCard(userId);
      }

      await supabase.from('profiles').update({
        'phone': _phoneController.text.trim(),
        'is_special_needs': _isSpecialNeeds,
        'special_needs_card_url': cardUrl,
        'special_needs_submitted_at': _isSpecialNeeds ? DateTime.now().toIso8601String() : null,
      }).eq('id', userId);

      if (mounted) {
        await context.read<AppState>().loadCurrentUser();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_isSpecialNeeds ? 'تم إنشاء الحساب! جاري مراجعة بيانات ذوي الهمم' : 'تم إنشاء الحساب بنجاح!'),
              backgroundColor: AppColors.success,
            ),
          );

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const MainNavigation()),
            (route) => false,
          );
        }
      }
    } on AuthException catch (e) {
      _showError(e.message);
    } catch (e) {
      _showError('حدث خطأ: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("إنشاء حساب جديد", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 32),

                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: "الاسم الكامل",
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: "البريد الإلكتروني",
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'مطلوب';
                    if (!v.contains('@')) return 'بريد غير صحيح';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: "رقم الهاتف",
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.length < 11) ? 'رقم غير صحيح' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: "كلمة المرور",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) => (v == null || v.length < 6) ? 'كلمة المرور قصيرة' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    labelText: "تأكيد كلمة المرور",
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureConfirm ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    ),
                  ),
                  validator: (v) => v != _passwordController.text ? 'كلمة المرور غير متطابقة' : null,
                ),
                const SizedBox(height: 24),

                // خيار ذوي الهمم
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _isSpecialNeeds ? AppColors.primary.withAlpha(25) : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isSpecialNeeds ? AppColors.primary : Colors.grey.shade200,
                      width: _isSpecialNeeds ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withAlpha(25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.accessibility_new, color: AppColors.primary),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("هل أنت من ذوي الهمم؟", style: TextStyle(fontWeight: FontWeight.bold)),
                                Text("سيتم توثيق حسابك بشارة خاصة", style: TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isSpecialNeeds,
                            onChanged: (v) => setState(() => _isSpecialNeeds = v),
                            activeColor: AppColors.primary,
                          ),
                        ],
                      ),

                      if (_isSpecialNeeds) ...[
                        const SizedBox(height: 16),
                        const Divider(),
                        const SizedBox(height: 16),
                        const Text("يرجى رفع صورة كارنيه الخدمات المتكاملة", style: TextStyle(fontWeight: FontWeight.w500)),
                        const SizedBox(height: 12),
                        GestureDetector(
                          onTap: _pickSpecialNeedsCard,
                          child: Container(
                            width: double.infinity,
                            height: 150,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: _specialNeedsCard != null ? AppColors.success : Colors.grey.shade300, width: 2),
                            ),
                            child: _specialNeedsCard != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.file(_specialNeedsCard!, fit: BoxFit.cover),
                                        Positioned(
                                          top: 8,
                                          right: 8,
                                          child: GestureDetector(
                                            onTap: () => setState(() => _specialNeedsCard = null),
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                              child: const Icon(Icons.close, color: Colors.white, size: 16),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_photo_alternate_outlined, size: 48, color: Colors.grey.shade400),
                                      const SizedBox(height: 8),
                                      Text("اضغط لرفع الصورة", style: TextStyle(color: Colors.grey.shade600)),
                                    ],
                                  ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _register,
                    child: _isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("إنشاء الحساب", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("لديك حساب بالفعل؟"),
                    TextButton(
                      onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                      child: const Text("سجل دخولك", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== Main Navigation ====================
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CategoriesScreen(),
    const AddServiceScreen(),
    const OrdersScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 20, offset: const Offset(0, -5))],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _navItem(0, Icons.home_rounded, "الرئيسية"),
                _navItem(1, Icons.category_rounded, "التصنيفات"),
                _buildCenterButton(),
                _navItem(3, Icons.assignment_rounded, "طلباتي"),
                _navItem(4, Icons.person_rounded, "حسابي"),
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
          Icon(icon, color: isSelected ? AppColors.primary : Colors.grey, size: 26),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: isSelected ? AppColors.primary : Colors.grey,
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
          gradient: LinearGradient(colors: [Color(0xFFFFB74D), Color(0xFFFF9800)]),
          boxShadow: [BoxShadow(color: Colors.orange, blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
    );
  }
}

// ==================== Home Screen ====================
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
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
      final response = await supabase
          .from('services')
          .select('*, profiles(*), service_packages(*), categories(*)')
          .eq('is_active', true)
          .order('created_at', ascending: false)
          .limit(20);

      _services = (response as List).map((e) => ServiceModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final user = appState.currentUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildHeader(user),
              _buildSearchBar(),
              _buildCategoriesSection(appState.categories),
              _buildServicesSection(),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(UserProfile? user) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundImage: user?.avatarUrl != null ? CachedNetworkImageProvider(user!.avatarUrl!) : null,
            child: user?.avatarUrl == null ? const Icon(Icons.person, color: Colors.white) : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "مرحباً ${user?.fullName?.split(' ').first ?? 'بك'} 👋",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    const Text("رصيدك: ", style: TextStyle(color: Colors.white70, fontSize: 14)),
                    Text(
                      "${user?.balance.toStringAsFixed(0) ?? '0'} ج.م",
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    if (user?.isSpecialNeeds == true) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.accessibility_new, size: 16, color: Colors.white),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10)],
        ),
        child: Row(
          children: [
            const Icon(Icons.search, color: Colors.grey),
            const SizedBox(width: 12),
            Text("ابحث عن خدمة...", style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(List<Category> categories) {
    if (categories.isEmpty) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text("التصنيفات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            itemBuilder: (context, i) {
              final category = categories[i];
              return GestureDetector(
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryServicesScreen(category: category)));
                },
                child: Container(
                  width: 80,
                  margin: const EdgeInsets.only(left: 12),
                  child: Column(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withAlpha(25),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.category, color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildServicesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.all(16),
          child: Text("أحدث الخدمات", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _services.isEmpty
                ? const Center(child: Padding(padding: EdgeInsets.all(32), child: Text("لا توجد خدمات")))
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _services.length,
                    itemBuilder: (context, i) {
                      final service = _services[i];
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: service)));
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withAlpha(13), blurRadius: 10)],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                  image: service.images.isNotEmpty
                                      ? DecorationImage(image: CachedNetworkImageProvider(service.images[0]), fit: BoxFit.cover)
                                      : null,
                                ),
                                child: service.images.isEmpty ? const Icon(Icons.image, color: Colors.grey) : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 12,
                                          backgroundImage: service.user?.avatarUrl != null
                                              ? CachedNetworkImageProvider(service.user!.avatarUrl!)
                                              : null,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(child: Text(service.user?.fullName ?? '', style: const TextStyle(fontSize: 12))),
                                        if (service.user?.isSpecialNeeds == true)
                                          const Icon(Icons.accessibility_new, size: 14, color: AppColors.primary),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      service.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            const Icon(Icons.star, color: Colors.amber, size: 14),
                                            Text(" ${service.rating.toStringAsFixed(1)}", style: const TextStyle(fontSize: 12)),
                                          ],
                                        ),
                                        Text(
                                          "من ${service.minPrice.toStringAsFixed(0)} ج.م",
                                          style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ],
    );
  }
}

// ==================== Categories Screen ====================
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<AppState>().categories;

    return Scaffold(
      appBar: AppBar(title: const Text("التصنيفات"), automaticallyImplyLeading: false),
      body: categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.1,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: categories.length,
              itemBuilder: (context, i) {
                final category = categories[i];
                return GestureDetector(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryServicesScreen(category: category)));
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.category, color: Colors.white, size: 48),
                        const SizedBox(height: 12),
                        Text(category.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ==================== Category Services Screen ====================
class CategoryServicesScreen extends StatefulWidget {
  final Category category;

  const CategoryServicesScreen({super.key, required this.category});

  @override
  State<CategoryServicesScreen> createState() => _CategoryServicesScreenState();
}

class _CategoryServicesScreenState extends State<CategoryServicesScreen> {
  List<ServiceModel> _services = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    try {
      final response = await supabase
          .from('services')
          .select('*, profiles(*), service_packages(*), categories(*)')
          .eq('category_id', widget.category.id)
          .eq('is_active', true)
          .order('created_at', ascending: false);

      _services = (response as List).map((e) => ServiceModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _services.isEmpty
              ? const Center(child: Text("لا توجد خدمات في هذا التصنيف"))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _services.length,
                  itemBuilder: (context, i) {
                    final service = _services[i];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => ServiceDetailsScreen(service: service)));
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.image, color: Colors.grey),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(service.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 8),
                                  Text(
                                    "من ${service.minPrice.toStringAsFixed(0)} ج.م",
                                    style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

// ==================== Service Details Screen ====================
class ServiceDetailsScreen extends StatefulWidget {
  final ServiceModel service;

  const ServiceDetailsScreen({super.key, required this.service});

  @override
  State<ServiceDetailsScreen> createState() => _ServiceDetailsScreenState();
}

class _ServiceDetailsScreenState extends State<ServiceDetailsScreen> {
  int _selectedPackageIndex = 0;
  bool _isOrdering = false;

  Future<void> _orderService() async {
    final currentUser = context.read<AppState>().currentUser;
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('يرجى تسجيل الدخول أولاً')));
      return;
    }

    if (currentUser.id == widget.service.userId) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('لا يمكنك طلب خدمتك الخاصة')));
      return;
    }

    if (widget.service.packages.isEmpty) return;

    final selectedPackage = widget.service.packages[_selectedPackageIndex];

    setState(() => _isOrdering = true);
    try {
      await supabase.from('orders').insert({
        'service_id': widget.service.id,
        'package_id': selectedPackage.id,
        'buyer_id': currentUser.id,
        'seller_id': widget.service.userId,
        'title': widget.service.title,
        'price': selectedPackage.price,
        'platform_fee': selectedPackage.price * 0.1,
        'seller_amount': selectedPackage.price * 0.9,
        'status': 'pending',
        'delivery_date': DateTime.now().add(Duration(days: selectedPackage.deliveryDays)).toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إرسال طلبك بنجاح!'), backgroundColor: AppColors.success),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    } finally {
      if (mounted) setState(() => _isOrdering = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final packages = service.packages;

    return Scaffold(
      appBar: AppBar(title: const Text("تفاصيل الخدمة")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // صورة الخدمة
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                image: service.images.isNotEmpty
                    ? DecorationImage(image: CachedNetworkImageProvider(service.images[0]), fit: BoxFit.cover)
                    : null,
              ),
              child: service.images.isEmpty ? const Center(child: Icon(Icons.image, size: 60, color: Colors.grey)) : null,
            ),
            const SizedBox(height: 16),

            // عنوان الخدمة
            Text(service.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            // معلومات البائع
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundImage: service.user?.avatarUrl != null ? CachedNetworkImageProvider(service.user!.avatarUrl!) : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(service.user?.fullName ?? 'مستخدم', style: const TextStyle(fontWeight: FontWeight.bold)),
                            if (service.user?.isSpecialNeeds == true) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withAlpha(25),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.accessibility_new, size: 12, color: AppColors.primary),
                                    SizedBox(width: 2),
                                    Text("ذوي همم", style: TextStyle(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            Text(" ${service.rating.toStringAsFixed(1)} (${service.totalReviews} تقييم)"),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // وصف الخدمة
            const Text("وصف الخدمة", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(service.description ?? 'لا يوجد وصف', style: TextStyle(color: Colors.grey.shade700, height: 1.6)),
            const SizedBox(height: 20),

            // الباقات
            if (packages.isNotEmpty) ...[
              const Text("اختر الباقة", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...packages.asMap().entries.map((entry) {
                final index = entry.key;
                final package = entry.value;
                final isSelected = _selectedPackageIndex == index;

                return GestureDetector(
                  onTap: () => setState(() => _selectedPackageIndex = index),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withAlpha(25) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : Colors.grey.shade200,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
                                  color: isSelected ? AppColors.primary : Colors.grey,
                                ),
                                const SizedBox(width: 8),
                                Text(package.typeName, style: TextStyle(fontWeight: FontWeight.bold, color: isSelected ? AppColors.primary : Colors.black)),
                              ],
                            ),
                            Text(
                              "${package.price.toStringAsFixed(0)} ج.م",
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: isSelected ? AppColors.primary : Colors.black),
                            ),
                          ],
                        ),
                        if (package.description != null) ...[
                          const SizedBox(height: 8),
                          Text(package.description!, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.access_time, size: 16, color: Colors.grey),
                            Text(" التسليم خلال ${package.deliveryDays} يوم", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomNavigationBar: packages.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withAlpha(25), blurRadius: 10, offset: const Offset(0, -5))],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("السعر الإجمالي", style: TextStyle(color: Colors.grey, fontSize: 12)),
                          Text(
                            "${packages[_selectedPackageIndex].price.toStringAsFixed(0)} ج.م",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isOrdering ? null : _orderService,
                        child: _isOrdering
                            ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text("اطلب الآن", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

// ==================== Add Service Screen ====================
class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _tagController = TextEditingController();

  List<String> _tags = [];
  List<File> _images = [];
  bool _isRemote = true;
  int? _selectedCategory;
  bool _isLoading = false;

  final Map<String, Map<String, TextEditingController>> _packageControllers = {
    'basic': {'desc': TextEditingController(), 'price': TextEditingController(), 'days': TextEditingController()},
    'medium': {'desc': TextEditingController(), 'price': TextEditingController(), 'days': TextEditingController()},
    'advanced': {'desc': TextEditingController(), 'price': TextEditingController(), 'days': TextEditingController()},
  };

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _tagController.dispose();
    for (var controllers in _packageControllers.values) {
      for (var controller in controllers.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    final picker = ImagePicker();
    final images = await picker.pickMultiImage(maxWidth: 1024, maxHeight: 1024, imageQuality: 80);

    if (images.isNotEmpty) {
      setState(() {
        _images.addAll(images.map((e) => File(e.path)));
        if (_images.length > 5) _images = _images.sublist(0, 5);
      });
    }
  }

  Future<List<String>> _uploadImages(String userId) async {
    final urls = <String>[];
    for (var i = 0; i < _images.length; i++) {
      try {
        final path = '$userId/service_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';
        await supabase.storage.from('services').upload(path, _images[i], fileOptions: const FileOptions(cacheControl: '3600', upsert: true));
        urls.add(supabase.storage.from('services').getPublicUrl(path));
      } catch (e) {
        debugPrint('Error uploading image $i: $e');
      }
    }
    return urls;
  }

  Future<void> _submitService() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedCategory == null) {
      _showError('يرجى اختيار التصنيف');
      return;
    }

    bool hasPackage = false;
    for (var controllers in _packageControllers.values) {
      if (controllers['price']!.text.isNotEmpty) {
        hasPackage = true;
        break;
      }
    }

    if (!hasPackage) {
      _showError('يرجى إضافة باقة واحدة على الأقل');
      return;
    }

    final user = context.read<AppState>().currentUser;
    if (user == null) {
      _showError('يرجى تسجيل الدخول');
      return;
    }

    setState(() => _isLoading = true);

    try {
      List<String> imageUrls = [];
      if (_images.isNotEmpty) {
        imageUrls = await _uploadImages(user.id);
      }

      final serviceResponse = await supabase.from('services').insert({
        'user_id': user.id,
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'category_id': _selectedCategory,
        'tags': _tags,
        'images': imageUrls,
        'is_remote': _isRemote,
      }).select().single();

      final serviceId = serviceResponse['id'];

      for (var entry in _packageControllers.entries) {
        final type = entry.key;
        final controllers = entry.value;
        final price = double.tryParse(controllers['price']!.text);

        if (price != null && price > 0) {
          await supabase.from('service_packages').insert({
            'service_id': serviceId,
            'package_type': type,
            'description': controllers['desc']!.text.trim(),
            'price': price,
            'delivery_days': int.tryParse(controllers['days']!.text) ?? 1,
          });
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم نشر الخدمة بنجاح!'), backgroundColor: AppColors.success),
        );

        _titleController.clear();
        _descController.clear();
        setState(() {
          _tags = [];
          _images = [];
          _selectedCategory = null;
          for (var controllers in _packageControllers.values) {
            for (var controller in controllers.values) {
              controller.clear();
            }
          }
        });
      }
    } catch (e) {
      _showError('خطأ في نشر الخدمة: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: AppColors.error));
  }

  Widget _buildPackageCard(String type, String title) {
    final controllers = _packageControllers[type]!;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          TextField(
            controller: controllers['desc'],
            decoration: const InputDecoration(labelText: "وصف الباقة", hintText: "ما يتضمنه هذا العرض..."),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controllers['price'],
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "السعر (ج.م)"),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: controllers['days'],
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "أيام التسليم"),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<AppState>().categories;

    return Scaffold(
      appBar: AppBar(title: const Text("إضافة خدمة جديدة"), automaticallyImplyLeading: false),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // رفع الصور
              const Text("صور الخدمة", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    GestureDetector(
                      onTap: _pickImages,
                      child: Container(
                        width: 100,
                        decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.grey.shade300)),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [Icon(Icons.add_photo_alternate, size: 32, color: Colors.grey), Text("إضافة", style: TextStyle(color: Colors.grey, fontSize: 12))],
                        ),
                      ),
                    ),
                    ..._images.asMap().entries.map((entry) {
                      return Container(
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        child: Stack(
                          children: [
                            ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(entry.value, width: 100, height: 100, fit: BoxFit.cover)),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () => setState(() => _images.removeAt(entry.key)),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "عنوان الخدمة", hintText: "مثال: تصميم شعار احترافي"),
                validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _descController,
                maxLines: 4,
                decoration: const InputDecoration(labelText: "وصف الخدمة", alignLabelWithHint: true),
                validator: (v) => (v == null || v.isEmpty) ? 'مطلوب' : null,
              ),
              const SizedBox(height: 16),

              // التصنيف
              const Text("التصنيف", style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    isExpanded: true,
                    value: _selectedCategory,
                    hint: const Text("اختر التصنيف"),
                    items: categories.map((cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name))).toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // الكلمات المفتاحية
              Row(
                children: [
                  Expanded(child: TextField(controller: _tagController, decoration: const InputDecoration(hintText: "كلمة مفتاحية"))),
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
                    child: const Text("إضافة"),
                  ),
                ],
              ),
              if (_tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _tags.map((tag) => Chip(label: Text(tag), onDeleted: () => setState(() => _tags.remove(tag)))).toList(),
                ),
              ],
              const SizedBox(height: 16),

              // خدمة عن بعد
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("الخدمة متوفرة عن بعد"),
                    Switch(value: _isRemote, onChanged: (v) => setState(() => _isRemote = v), activeColor: AppColors.primary),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // الباقات
              const Text("باقات الخدمة", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 12),
              _buildPackageCard('basic', 'الباقة الأساسية'),
              _buildPackageCard('medium', 'الباقة المتوسطة'),
              _buildPackageCard('advanced', 'الباقة المتقدمة'),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitService,
                  child: _isLoading
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text("نشر الخدمة", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================== Orders Screen ====================
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<OrderModel> _buyerOrders = [];
  List<OrderModel> _sellerOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    setState(() => _isLoading = true);
    try {
      // طلباتي كمشتري
      final buyerResponse = await supabase
          .from('orders')
          .select('*, services(*), seller:profiles!seller_id(*)')
          .eq('buyer_id', userId)
          .order('created_at', ascending: false);

      _buyerOrders = (buyerResponse as List).map((e) => OrderModel.fromJson(e)).toList();

      // طلباتي كبائع
      final sellerResponse = await supabase
          .from('orders')
          .select('*, services(*), buyer:profiles!buyer_id(*)')
          .eq('seller_id', userId)
          .order('created_at', ascending: false);

      _sellerOrders = (sellerResponse as List).map((e) => OrderModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateOrderStatus(int orderId, String status) async {
    try {
      await supabase.from('orders').update({'status': status}).eq('id', orderId);
      _loadOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم تحديث حالة الطلب'), backgroundColor: AppColors.success));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("طلباتي"),
        automaticallyImplyLeading: false,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          tabs: const [Tab(text: "مشترياتي"), Tab(text: "مبيعاتي")],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOrdersList(_buyerOrders, isBuyer: true),
                _buildOrdersList(_sellerOrders, isBuyer: false),
              ],
            ),
    );
  }

  Widget _buildOrdersList(List<OrderModel> orders, {required bool isBuyer}) {
    if (orders.isEmpty) {
      return const Center(child: Text("لا توجد طلبات"));
    }

    return RefreshIndicator(
      onRefresh: _loadOrders,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, i) {
          final order = orders[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("#${order.id}", style: const TextStyle(fontWeight: FontWeight.bold)),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: order.statusColor.withAlpha(25), borderRadius: BorderRadius.circular(12)),
                      child: Text(order.statusText, style: TextStyle(color: order.statusColor, fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(order.title ?? 'طلب', style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(isBuyer ? "البائع: ${order.seller?.fullName ?? '-'}" : "المشتري: ${order.buyer?.fullName ?? '-'}", style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    Text("${order.price.toStringAsFixed(0)} ج.م", style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
                  ],
                ),
                if (!isBuyer && order.status == 'pending') ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _updateOrderStatus(order.id, 'accepted'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                          child: const Text("قبول"),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => _updateOrderStatus(order.id, 'rejected'),
                          child: const Text("رفض"),
                        ),
                      ),
                    ],
                  ),
                ],
                if (!isBuyer && order.status == 'accepted') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _updateOrderStatus(order.id, 'delivered'),
                      child: const Text("تسليم العمل"),
                    ),
                  ),
                ],
                if (isBuyer && order.status == 'delivered') ...[
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _updateOrderStatus(order.id, 'completed'),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
                      child: const Text("تأكيد الاستلام"),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

// ==================== Profile Screen ====================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<ServiceModel> _myServices = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMyServices();
  }

  Future<void> _loadMyServices() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final response = await supabase.from('services').select('*, service_packages(*)').eq('user_id', userId).order('created_at', ascending: false);

      _myServices = (response as List).map((e) => ServiceModel.fromJson(e)).toList();
    } catch (e) {
      debugPrint('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _logout() async {
    await supabase.auth.signOut();
    context.read<AppState>().logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const WelcomeScreen()), (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AppState>().currentUser;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.primary, AppColors.primaryDark]),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: user?.avatarUrl != null ? CachedNetworkImageProvider(user!.avatarUrl!) : null,
                        child: user?.avatarUrl == null ? const Icon(Icons.person, size: 40, color: Colors.white) : null,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(user?.fullName ?? 'المستخدم', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                                if (user?.isSpecialNeeds == true) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(color: Colors.white.withAlpha(51), borderRadius: BorderRadius.circular(8)),
                                    child: const Icon(Icons.accessibility_new, size: 16, color: Colors.white),
                                  ),
                                ],
                              ],
                            ),
                            Text(user?.email ?? '', style: const TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat("الرصيد", "${user?.balance.toStringAsFixed(0) ?? '0'} ج.م"),
                      _buildStat("التقييم", "${user?.rating.toStringAsFixed(1) ?? '0'}"),
                      _buildStat("الطلبات", "${user?.completedOrders ?? 0}"),
                    ],
                  ),
                ],
              ),
            ),

            // My Services
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("خدماتي", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : _myServices.isEmpty
                          ? const Center(child: Padding(padding: EdgeInsets.all(32), child: Text("لم تضف أي خدمات بعد")))
                          : Column(
                              children: _myServices.map((service) {
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(8),
                                          image: service.images.isNotEmpty
                                              ? DecorationImage(image: CachedNetworkImageProvider(service.images[0]), fit: BoxFit.cover)
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(service.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                            Text("من ${service.minPrice.toStringAsFixed(0)} ج.م", style: const TextStyle(color: AppColors.primary)),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: service.isActive ? AppColors.success.withAlpha(25) : Colors.grey.withAlpha(25),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          service.isActive ? "نشط" : "متوقف",
                                          style: TextStyle(color: service.isActive ? AppColors.success : Colors.grey, fontSize: 12),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                ],
              ),
            ),

            // Menu Items
            Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  _menuItem(Icons.person_outline, "تعديل الملف الشخصي", () {}),
                  const Divider(height: 1),
                  _menuItem(Icons.account_balance_wallet_outlined, "المحفظة", () {}),
                  const Divider(height: 1),
                  _menuItem(Icons.settings_outlined, "الإعدادات", () {}),
                  const Divider(height: 1),
                  _menuItem(Icons.help_outline, "المساعدة", () {}),
                  const Divider(height: 1),
                  _menuItem(Icons.logout, "تسجيل الخروج", _logout, color: Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {Color color = Colors.black87}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color)),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade400),
    );
  }
}