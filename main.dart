import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ShabakatyApp());
}

class NetworkItem {
  const NetworkItem({
    required this.id,
    required this.name,
    required this.area,
    required this.subscribers,
  });

  final String id;
  final String name;
  final String area;
  final int subscribers;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'area': area,
        'subscribers': subscribers,
      };

  factory NetworkItem.fromJson(Map<String, dynamic> json) => NetworkItem(
        id: json['id'] as String,
        name: json['name'] as String,
        area: json['area'] as String,
        subscribers: json['subscribers'] as int,
      );
}

class ShabakatyApp extends StatelessWidget {
  const ShabakatyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF087F80);
    return MaterialApp(
      title: 'شبكتي بلس',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        useMaterial3: true,
        fontFamily: 'Arial',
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
  static const _storageKey = 'shabakaty_plus_networks_v1';
  final List<NetworkItem> _networks = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadNetworks();
  }

  Future<void> _loadNetworks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      try {
        final decoded = jsonDecode(raw) as List<dynamic>;
        _networks
          ..clear()
          ..addAll(decoded.map((item) =>
              NetworkItem.fromJson(item as Map<String, dynamic>)));
      } catch (_) {
        // Ignore invalid local demo data and start with an empty list.
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _saveNetworks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _storageKey,
      jsonEncode(_networks.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> _addNetwork() async {
    final nameController = TextEditingController();
    final areaController = TextEditingController();
    final countController = TextEditingController(text: '0');
    final formKey = GlobalKey<FormState>();

    final result = await showDialog<NetworkItem>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إضافة شبكة'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'اسم الشبكة'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'أدخل اسم الشبكة' : null,
                ),
                TextFormField(
                  controller: areaController,
                  decoration: const InputDecoration(labelText: 'المنطقة'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'أدخل المنطقة' : null,
                ),
                TextFormField(
                  controller: countController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'عدد المشتركين'),
                  validator: (value) {
                    final number = int.tryParse(value ?? '');
                    return number == null || number < 0
                        ? 'أدخل رقماً صحيحاً غير سالب'
                        : null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;
              Navigator.pop(
                dialogContext,
                NetworkItem(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: nameController.text.trim(),
                  area: areaController.text.trim(),
                  subscribers: int.parse(countController.text),
                ),
              );
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );

    nameController.dispose();
    areaController.dispose();
    countController.dispose();

    if (result != null) {
      setState(() => _networks.insert(0, result));
      await _saveNetworks();
    }
  }

  Future<void> _deleteNetwork(NetworkItem network) async {
    setState(() => _networks.removeWhere((item) => item.id == network.id));
    await _saveNetworks();
  }

  @override
  Widget build(BuildContext context) {
    final totalSubscribers =
        _networks.fold<int>(0, (sum, item) => sum + item.subscribers);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('شبكتي بلس'),
          actions: [
            IconButton(
              tooltip: 'إضافة شبكة',
              onPressed: _addNetwork,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _addNetwork,
          icon: const Icon(Icons.add),
          label: const Text('إضافة شبكة'),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF101B32),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SHABAKATI PLUS',
                            style: TextStyle(color: Colors.white70)),
                        SizedBox(height: 10),
                        Text(
                          'كل خدمات شبكتك في تطبيق واحد',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text('نسخة تجريبية محلية',
                            style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'الشبكات',
                          value: _networks.length.toString(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _StatCard(
                          label: 'المشتركون',
                          value: totalSubscribers.toString(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text('الشبكات المسجلة',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  if (_networks.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(22),
                        child: Text('لا توجد شبكات. اضغط «إضافة شبكة» للبدء.'),
                      ),
                    ),
                  ..._networks.map(
                    (network) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.router),
                        ),
                        title: Text(network.name),
                        subtitle: Text(
                          '${network.area} · ${network.subscribers} مشترك',
                        ),
                        trailing: IconButton(
                          tooltip: 'حذف الشبكة',
                          onPressed: () => _deleteNetwork(network),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 80),
                  const Text(
                    'تنبيه: البيانات محفوظة على هذا الجهاز فقط. لا توجد حسابات أو مدفوعات أو بث حقيقي.',
                    style: TextStyle(color: Colors.black54, fontSize: 12),
                  ),
                ],
              ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 6),
            Text(value,
                style: const TextStyle(
                    fontSize: 25, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
