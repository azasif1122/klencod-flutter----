
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

// إعدادات التطبيق
const String adminPassword = '123456';
const String whatsappNumber = '967730772670';
const String instagramUrl = 'https://www.instagram.com/Lamst_fn77/';
const String facebookUrl = 'https://www.facebook.com/share/19nUheRGzq/';

const Color cream = Color(0xFFF7F3EB);
const Color beige = Color(0xFFE8DDCC);
const Color gold = Color(0xFFB69A65);
const Color charcoal = Color(0xFF252525);
const Color olive = Color(0xFF72745B);
const Color whatsappGreen = Color(0xFF258D55);

String createId() => DateTime.now().microsecondsSinceEpoch.toString();

Future<String> saveImage(String path) async {
  final directory = await getApplicationDocumentsDirectory();
  final folder = Directory('${directory.path}/lamset_fan_images');

  if (!await folder.exists()) {
    await folder.create(recursive: true);
  }

  final extension = path.contains('.')
      ? path.substring(path.lastIndexOf('.'))
      : '.jpg';

  final file = File(
    '${folder.path}/${DateTime.now().microsecondsSinceEpoch}$extension',
  );

  await File(path).copy(file.path);
  return file.path;
}

Future<void> openWhatsApp(String message) async {
  final uri = Uri.parse(
    'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}',
  );

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

Future<void> openExternal(String url) async {
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

// القسم
class ProductCategory {
  String id;
  String name;
  String imagePath;
  int code;
  int nextNumber;

  ProductCategory({
    required this.id,
    required this.name,
    this.imagePath = '',
    required this.code,
    this.nextNumber = 1,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'imagePath': imagePath,
    'code': code,
    'nextNumber': nextNumber,
  };

  factory ProductCategory.fromJson(Map<String, dynamic> json) {
    return ProductCategory(
      id: json['id']?.toString() ?? createId(),
      name: json['name'] ?? '',
      imagePath: json['imagePath'] ?? '',
      code: json['code'] is int
          ? json['code']
          : int.tryParse(json['code']?.toString() ?? '') ?? 1,
      nextNumber: json['nextNumber'] is int
          ? json['nextNumber']
          : int.tryParse(json['nextNumber']?.toString() ?? '') ?? 1,
    );
  }
}

// المنتج
class Product {
  String id;
  String name;
  String description;
  String categoryId;
  String imagePath;
  int productNumber;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.imagePath,
    required this.productNumber,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'categoryId': categoryId,
    'imagePath': imagePath,
    'productNumber': productNumber,
  };

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? createId(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      categoryId: json['categoryId'] ?? '',
      imagePath: json['imagePath'] ?? '',
      productNumber: json['productNumber'] is int
          ? json['productNumber']
          : int.tryParse(json['productNumber']?.toString() ?? '') ?? 0,
    );
  }
}

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LamsetFanApp());
}

class LamsetFanApp extends StatelessWidget {
  const LamsetFanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'لمسة فن',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gold,
          surface: cream,
        ),
        fontFamily: 'Cairo',
        appBarTheme: const AppBarTheme(
          backgroundColor: cream,
          foregroundColor: charcoal,
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<ProductCategory> categories = [];
  List<Product> products = [];

  int currentTab = 0;
  String selectedCategoryId = '';
  bool isAdmin = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final categoryData = prefs.getString('lamset_fan_categories');
    final productData = prefs.getString('lamset_fan_products');

    if (categoryData != null) {
      categories = (jsonDecode(categoryData) as List)
          .map((e) => ProductCategory.fromJson(e))
          .toList();

      // ترحيل الأقسام القديمة التي لم يكن لها رقم
      for (int i = 0; i < categories.length; i++) {
        if (categories[i].code < 1) {
          categories[i].code = i + 1;
        }
      }
    } else {
      categories = [
        ProductCategory(id: '1', name: 'غرف النوم', code: 1),
        ProductCategory(id: '2', name: 'الدواليب', code: 2),
        ProductCategory(id: '3', name: 'الطاولات', code: 3),
        ProductCategory(id: '4', name: 'التسريحات', code: 4),
        ProductCategory(id: '5', name: 'الديكورات', code: 5),
        ProductCategory(id: '6', name: 'كوش المناسبات', code: 6),
        ProductCategory(id: '7', name: 'الحديد والخشب', code: 7),
      ];
    }

    if (productData != null) {
      products = (jsonDecode(productData) as List)
          .map((e) => Product.fromJson(e))
          .toList();
    }

    // حماية عداد كل قسم من إعادة استخدام الأرقام القديمة
    for (final category in categories) {
      final existing = products
          .where((p) => p.categoryId == category.id)
          .map((p) => p.productNumber)
          .where((n) => n > 0)
          .toList();

      if (existing.isNotEmpty) {
        final largest = existing.reduce((a, b) => a > b ? a : b);
        final requiredNext = largest - (category.code * 100) + 1;

        if (category.nextNumber < requiredNext) {
          category.nextNumber = requiredNext;
        }
      }
    }

    await saveData();

    if (mounted) {
      setState(() => loading = false);
    }
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      'lamset_fan_categories',
      jsonEncode(categories.map((e) => e.toJson()).toList()),
    );

    await prefs.setString(
      'lamset_fan_products',
      jsonEncode(products.map((e) => e.toJson()).toList()),
    );
  }

  ProductCategory? getCategory(String id) {
    for (final category in categories) {
      if (category.id == id) return category;
    }
    return null;
  }

  String categoryName(String id) {
    return getCategory(id)?.name ?? 'غير محدد';
  }

  Future<void> loginAdmin() async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('مدير التطبيق'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'كلمة المرور',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              dialogContext,
              controller.text == adminPassword,
            ),
            child: const Text('دخول'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (result == true) {
      setState(() => isAdmin = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تم الدخول إلى وضع المدير')),
      );
    } else if (result == false && controller.text.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('كلمة المرور غير صحيحة')),
      );
    }

    controller.dispose();
  }

  void logoutAdmin() {
    setState(() => isAdmin = false);
  }

  Future<bool> confirmDelete(String message) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('حذف'),
              ),
            ],
          ),
        ) ??
        false;
  }

  // إضافة أو تعديل قسم
  Future<void> editCategory({ProductCategory? category}) async {
    if (!isAdmin) return;

    final nameController = TextEditingController(
      text: category?.name ?? '',
    );

    String imagePath = category?.imagePath ?? '';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: Text(category == null ? 'إضافة قسم' : 'تعديل القسم'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'اسم القسم',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                if (imagePath.isNotEmpty && File(imagePath).existsSync())
                  Image.file(
                    File(imagePath),
                    height: 120,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await ImagePicker().pickImage(
                      source: ImageSource.gallery,
                      imageQuality: 85,
                    );

                    if (picked != null) {
                      imagePath = await saveImage(picked.path);
                      refresh(() {});
                    }
                  },
                  icon: const Icon(Icons.image),
                  label: const Text('اختيار صورة القسم'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (nameController.text.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      setState(() {
        if (category == null) {
          // رقم جديد للقسم، ولا نكرر رموز الأقسام الموجودة
          final usedCodes = categories.map((e) => e.code).toSet();
          int newCode = 1;
          while (usedCodes.contains(newCode)) {
            newCode++;
          }

          categories.add(ProductCategory(
            id: createId(),
            name: nameController.text.trim(),
            imagePath: imagePath,
            code: newCode,
          ));
        } else {
          category.name = nameController.text.trim();
          category.imagePath = imagePath;
        }
      });

      await saveData();
    }

    nameController.dispose();
  }

  Future<void> deleteCategory(ProductCategory category) async {
    if (!isAdmin) return;

    if (products.any((p) => p.categoryId == category.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('لا يمكن حذف قسم يحتوي على منتجات. انقل المنتجات أولاً.'),
        ),
      );
      return;
    }

    if (!await confirmDelete('هل تريد حذف هذا القسم؟')) return;

    setState(() {
      categories.removeWhere((e) => e.id == category.id);
      if (selectedCategoryId == category.id) {
        selectedCategoryId = '';
      }
    });

    await saveData();
  }

  Future<void> manageCategories() async {
    if (!isAdmin) return;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('إدارة الأقسام'),
          content: SizedBox(
            width: double.maxFinite,
            height: 380,
            child: Column(
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    await editCategory();
                    refresh(() {});
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة قسم'),
                ),
                Expanded(
                  child: ReorderableListView.builder(
                    itemCount: categories.length,
                    onReorder: (oldIndex, newIndex) async {
                      if (newIndex > oldIndex) newIndex--;

                      final item = categories.removeAt(oldIndex);
                      categories.insert(newIndex, item);

                      await saveData();
                      refresh(() {});
                      if (mounted) setState(() {});
                    },
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return ListTile(
                        key: ValueKey(category.id),
                        leading: const Icon(Icons.drag_handle),
                        title: Text(category.name),
                        subtitle: Text('رمز القسم: ${category.code}'),
                        trailing: PopupMenuButton<String>(
                          onSelected: (value) async {
                            if (value == 'edit') {
                              await editCategory(category: category);
                            } else {
                              await deleteCategory(category);
                            }
                            refresh(() {});
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'edit',
                              child: Text('تعديل'),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Text('حذف'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      ),
    );

    if (mounted) setState(() {});
  }

  // رقم المنتج: رمز القسم × 100 + التسلسل
  int allocateProductNumber(ProductCategory category) {
    final number = (category.code * 100) + category.nextNumber;
    category.nextNumber++;
    return number;
  }

  Future<void> editProduct({Product? product}) async {
    if (!isAdmin) return;

    if (categories.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('أضف قسماً أولاً')),
      );
      return;
    }

    final result = await showDialog<Product>(
      context: context,
      builder: (_) => ProductFormDialog(
        categories: categories,
        product: product,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      if (product == null) {
        final category = getCategory(result.categoryId);
        if (category == null) return;

        result.productNumber = allocateProductNumber(category);
        products.add(result);
      } else {
        final index = products.indexWhere((e) => e.id == product.id);
        if (index != -1) {
          // الرقم الأصلي لا يتغير عند تعديل الاسم أو الصورة
          result.productNumber = product.productNumber;
          products[index] = result;
        }
      }
    });

    await saveData();
  }

  Future<void> deleteProduct(Product product) async {
    if (!isAdmin) return;

    if (!await confirmDelete('هل تريد حذف هذا المنتج؟')) return;

    setState(() {
      products.removeWhere((e) => e.id == product.id);
    });

    // لا نعيد استخدام رقم المنتج المحذوف
    await saveData();
  }

  void showProductImage(Product product) {
    if (product.imagePath.isEmpty ||
        !File(product.imagePath).existsSync()) {
      return;
    }

    showDialog(
      context: context,
      barrierColor: Colors.black,
      builder: (_) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.7,
                maxScale: 5,
                child: Center(
                  child: Image.file(
                    File(product.imagePath),
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 35,
              right: 15,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
            Positioned(
              bottom: 25,
              left: 15,
              right: 15,
              child: Text(
                '${product.name} - رقم ${product.productNumber}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Product> get visibleProducts {
    if (selectedCategoryId.isEmpty) return products;

    return products
        .where((p) => p.categoryId == selectedCategoryId)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'لمسة فن',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (isAdmin)
            IconButton(
              onPressed: logoutAdmin,
              icon: const Icon(Icons.logout),
              tooltip: 'تسجيل الخروج',
            ),
        ],
      ),
      body: IndexedStack(
        index: currentTab,
        children: [
          homePage(),
          productsPage(),
          contactPage(),
        ],
      ),
      floatingActionButton: currentTab == 1 && isAdmin
          ? FloatingActionButton(
              backgroundColor: gold,
              foregroundColor: Colors.white,
              onPressed: () => editProduct(),
              child: const Icon(Icons.add),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentTab,
        backgroundColor: beige,
        indicatorColor: gold.withValues(alpha: 0.25),
        onDestinationSelected: (index) {
          setState(() {
            currentTab = index;
            if (index != 1) selectedCategoryId = '';
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'المنتجات',
          ),
          NavigationDestination(
            icon: Icon(Icons.contact_phone_outlined),
            selectedIcon: Icon(Icons.contact_phone),
            label: 'تواصل معنا',
          ),
        ],
      ),
    );
  }

  Widget homePage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: charcoal,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Icon(Icons.auto_awesome, color: gold, size: 35),
              SizedBox(height: 10),
              Text(
                'لمسة فن',
                style: TextStyle(
                  color: gold,
                  fontSize: 27,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'للحديد والخشب والديكورات',
                style: TextStyle(color: cream),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'الأقسام',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isAdmin)
              TextButton.icon(
                onPressed: manageCategories,
                icon: const Icon(Icons.settings),
                label: const Text('إدارة الأقسام'),
              ),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemBuilder: (context, index) {
            final category = categories[index];

            return InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () {
                setState(() {
                  selectedCategoryId = category.id;
                  currentTab = 1;
                });
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (category.imagePath.isNotEmpty &&
                        File(category.imagePath).existsSync())
                      Image.file(
                        File(category.imagePath),
                        fit: BoxFit.cover,
                      )
                    else
                      const ColoredBox(
                        color: beige,
                        child: Icon(
                          Icons.category_outlined,
                          size: 45,
                          color: gold,
                        ),
                      ),
                    Container(color: Colors.black.withValues(alpha: 0.35)),
                    Center(
                      child: Text(
                        category.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 25),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: whatsappGreen,
            padding: const EdgeInsets.all(14),
          ),
          onPressed: () => openWhatsApp(
            'السلام عليكم، أريد الاستفسار عن منتجات لمسة فن',
          ),
          icon: const Icon(Icons.chat),
          label: const Text('تواصل معنا عبر واتساب'),
        ),
      ],
    );
  }

  Widget productsPage() {
    final list = visibleProducts;

    return Column(
      children: [
        if (categories.isNotEmpty)
          SizedBox(
            height: 58,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              children: [
                ChoiceChip(
                  label: const Text('الكل'),
                  selected: selectedCategoryId.isEmpty,
                  onSelected: (_) {
                    setState(() => selectedCategoryId = '');
                  },
                ),
                ...categories.map(
                  (category) => Padding(
                    padding: const EdgeInsets.only(right: 5),
                    child: ChoiceChip(
                      label: Text(category.name),
                      selected: selectedCategoryId == category.id,
                      onSelected: (_) {
                        setState(() => selectedCategoryId = category.id);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: list.isEmpty
              ? const Center(
                  child: Text('لا توجد منتجات في هذا القسم حالياً'),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: list.length,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.70,
                  ),
                  itemBuilder: (context, index) {
                    return productCard(list[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget productCard(Product product) {
    final hasImage = product.imagePath.isNotEmpty &&
        File(product.imagePath).existsSync();

    final message =
        'السلام عليكم ورحمة الله وبركاته\n'
        'أرغب بالاستفسار عن منتج من تطبيق لمسة فن:\n\n'
        'رقم المنتج: ${product.productNumber}\n'
        'اسم المنتج: ${product.name}\n'
        'القسم: ${categoryName(product.categoryId)}\n'
        'الوصف: ${product.description}\n\n'
        'أرجو تزويدي بالتفاصيل.';

    return Card(
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                InkWell(
                  onTap: () => showProductImage(product),
                  child: hasImage
                      ? Image.file(
                          File(product.imagePath),
                          fit: BoxFit.cover,
                        )
                      : const ColoredBox(
                          color: beige,
                          child: Icon(
                            Icons.image_outlined,
                            size: 50,
                            color: gold,
                          ),
                        ),
                ),
                // أيقونة واتساب في وسط الصورة
                Center(
                  child: Material(
                    color: whatsappGreen.withValues(alpha: 0.94),
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => openWhatsApp(message),
                      child: const Padding(
                        padding: EdgeInsets.all(9),
                        child: Icon(
                          Icons.chat,
                          color: Colors.white,
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ),
                // رقم المنتج
                Positioned(
                  top: 7,
                  right: 7,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: charcoal.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      '${product.productNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  left: 7,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.zoom_in,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 3),
            child: Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: charcoal,
              ),
            ),
          ),
          Text(
            'رقم المنتج: ${product.productNumber}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: gold,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          if (product.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(6),
              child: Text(
                product.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 11,
                ),
              ),
            ),
          if (isAdmin)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => editProduct(product: product),
                  icon: const Icon(
                    Icons.edit,
                    size: 19,
                    color: olive,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => deleteProduct(product),
                  icon: const Icon(
                    Icons.delete,
                    size: 19,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget contactPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 10),
        const Icon(Icons.auto_awesome, size: 55, color: gold),
        const SizedBox(height: 8),
        const Text(
          'لمسة فن',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: charcoal,
          ),
        ),
        const Text(
          'للحديد والخشب والديكورات',
          textAlign: TextAlign.center,
          style: TextStyle(color: olive),
        ),
        const SizedBox(height: 25),
        contactButton(
          icon: Icons.chat,
          title: 'واتساب / اتصال',
          subtitle: '730772670',
          color: whatsappGreen,
          onTap: () => openWhatsApp(
            'السلام عليكم، أريد التواصل مع لمسة فن',
          ),
        ),
        contactButton(
          icon: Icons.camera_alt,
          title: 'إنستجرام',
          subtitle: 'Lamst_fn77',
          color: const Color(0xFF9B547B),
          onTap: () => openExternal(instagramUrl),
        ),
        contactButton(
          icon: Icons.facebook,
          title: 'فيسبوك',
          subtitle: 'صفحة لمسة فن',
          color: const Color(0xFF1877F2),
          onTap: () => openExternal(facebookUrl),
        ),
        const SizedBox(height: 15),
        const ListTile(
          leading: Icon(Icons.location_on, color: gold),
          title: Text('موقعنا'),
          subtitle: Text('تعز - الحوبان - شارع البريد'),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: isAdmin ? logoutAdmin : loginAdmin,
          icon: Icon(
            isAdmin ? Icons.logout : Icons.admin_panel_settings,
          ),
          label: Text(
            isAdmin ? 'تسجيل الخروج من المدير' : 'مدير التطبيق',
          ),
        ),
        if (isAdmin) ...[
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: manageCategories,
            icon: const Icon(Icons.category),
            label: const Text('إدارة الأقسام'),
          ),
        ],
      ],
    );
  }

  Widget contactButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// نافذة إضافة وتعديل المنتجات
class ProductFormDialog extends StatefulWidget {
  final List<ProductCategory> categories;
  final Product? product;

  const ProductFormDialog({
    super.key,
    required this.categories,
    this.product,
  });

  @override
  State<ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<ProductFormDialog> {
  late TextEditingController nameController;
  late TextEditingController descriptionController;

  String? categoryId;
  String imagePath = '';

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.product?.name ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.product?.description ?? '',
    );

    categoryId = widget.product?.categoryId ??
        widget.categories.first.id;

    imagePath = widget.product?.imagePath ?? '';
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> chooseImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );

    if (picked != null) {
      imagePath = await saveImage(picked.path);
      setState(() {});
    }
  }

  void saveProduct() {
    if (nameController.text.trim().isEmpty || imagePath.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('أدخل اسم المنتج واختر صورته'),
        ),
      );
      return;
    }

    final result = Product(
      id: widget.product?.id ?? createId(),
      name: nameController.text.trim(),
      description: descriptionController.text.trim(),
      categoryId: categoryId!,
      imagePath: imagePath,
      // الرقم يخصصه النظام عند الحفظ
      productNumber: widget.product?.productNumber ?? 0,
    );

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.product == null ? 'إضافة منتج' : 'تعديل المنتج',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'اسم المنتج',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'وصف المنتج',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: categoryId,
              decoration: const InputDecoration(
                labelText: 'القسم',
                border: OutlineInputBorder(),
              ),
              items: widget.categories.map((category) {
                return DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => categoryId = value);
              },
            ),
            const SizedBox(height: 12),
            if (imagePath.isNotEmpty && File(imagePath).existsSync())
              Image.file(
                File(imagePath),
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            OutlinedButton.icon(
              onPressed: chooseImage,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('اختيار صورة المنتج'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: saveProduct,
          child: const Text('حفظ المنتج'),
        ),
      ],
    );
  }
}