import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../services/product_admin_service.dart';
import '../../services/user_admin_service.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  static const List<String> _categories = <String>[
    'Alitas',
    'Hamburguesas',
    'Boneless',
    'Combos',
  ];

  final ProductAdminService _service = ProductAdminService();
  final TextEditingController _searchController = TextEditingController();

  List<ProductModel> _products = <ProductModel>[];
  String _selectedCategory = 'Todos';
  bool _loading = true;
  bool _fromFallback = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _loading = true);
    final ProductsFetchResult result = await _service.fetchProducts();
    if (!mounted) return;
    setState(() {
      _products = List<ProductModel>.from(result.products);
      _fromFallback = result.fromFallback;
      _loading = false;
    });
  }

  List<ProductModel> get _filteredProducts {
    final String query = _searchController.text.trim().toLowerCase();
    return _products.where((ProductModel p) {
      final bool matchesCategory =
          _selectedCategory == 'Todos' || p.category == _selectedCategory;
      final bool matchesQuery = query.isEmpty ||
          p.name.toLowerCase().contains(query) ||
          p.description.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  Future<void> _openFormDialog({ProductModel? existing}) async {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl =
        TextEditingController(text: existing?.name ?? '');
    final TextEditingController descCtrl =
        TextEditingController(text: existing?.description ?? '');
    final TextEditingController priceCtrl = TextEditingController(
      text: existing != null ? existing.price.toStringAsFixed(2) : '',
    );
    final TextEditingController imageCtrl =
        TextEditingController(text: existing?.imageUrl ?? '');

    String category = _categories.contains(existing?.category)
        ? existing!.category
        : _categories.first;
    bool isAvailable = existing?.isAvailable ?? true;

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF151922),
          title: Text(existing == null ? 'Nuevo producto' : 'Editar producto'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Ingresa un nombre.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  InputDecorator(
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: category,
                        isExpanded: true,
                        items: _categories
                            .map(
                              (c) => DropdownMenuItem<String>(
                                value: c,
                                child: Text(c),
                              ),
                            )
                            .toList(),
                        onChanged: (String? val) {
                          if (val != null) {
                            setDialogState(() => category = val);
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: priceCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Precio'),
                    validator: (v) {
                      final double? parsed =
                          double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (parsed == null || parsed <= 0) {
                        return 'Precio inválido.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    validator: (v) => (v == null || v.trim().length < 3)
                        ? 'Agrega una breve descripción.'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: imageCtrl,
                    decoration: const InputDecoration(
                      labelText: 'URL de imagen (opcional)',
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Disponible en menú'),
                    value: isAvailable,
                    onChanged: (bool val) =>
                        setDialogState(() => isAvailable = val),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                final double price =
                    double.parse(priceCtrl.text.trim().replaceAll(',', '.'));
                try {
                  if (existing == null) {
                    final ProductModel created = await _service.createProduct(
                      name: nameCtrl.text,
                      category: category,
                      price: price,
                      description: descCtrl.text,
                      imageUrl: imageCtrl.text,
                      isAvailable: isAvailable,
                    );
                    if (!mounted) return;
                    setState(() => _products.insert(0, created));
                  } else {
                    final ProductModel updated = await _service.updateProduct(
                      productId: existing.id,
                      name: nameCtrl.text,
                      category: category,
                      price: price,
                      description: descCtrl.text,
                      imageUrl: imageCtrl.text,
                      isAvailable: isAvailable,
                    );
                    if (!mounted) return;
                    setState(() {
                      final int idx =
                          _products.indexWhere((p) => p.id == existing.id);
                      if (idx != -1) _products[idx] = updated;
                    });
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop(true);
                } on AdminApiException catch (e) {
                  if (!ctx.mounted) return;
                  ScaffoldMessenger.of(ctx)
                      .showSnackBar(SnackBar(content: Text(e.message)));
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );

    nameCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    imageCtrl.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            existing == null ? 'Producto creado.' : 'Producto actualizado.',
          ),
        ),
      );
    }
  }

  Future<void> _toggleAvailability(ProductModel product, bool value) async {
    final int index = _products.indexWhere((p) => p.id == product.id);
    if (index == -1) return;

    final ProductModel previous = _products[index];
    setState(() => _products[index] = previous.copyWith(isAvailable: value));

    try {
      final ProductModel updated = await _service.updateProduct(
        productId: previous.id,
        name: previous.name,
        category: previous.category,
        price: previous.price,
        description: previous.description,
        imageUrl: previous.imageUrl,
        isAvailable: value,
      );
      if (!mounted) return;
      setState(() => _products[index] = updated);
    } on AdminApiException catch (e) {
      if (!mounted) return;
      setState(() => _products[index] = previous);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _deleteProduct(ProductModel product) async {
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF151922),
        title: const Text('Eliminar producto'),
        content: Text('¿Quitar "${product.name}" del menú?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _service.deleteProduct(product.id);
      if (!mounted) return;
      setState(() => _products.removeWhere((p) => p.id == product.id));
    } on AdminApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<ProductModel> visible = _filteredProducts;
    final List<String> filters = <String>['Todos', ..._categories];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de menú'),
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openFormDialog(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo platillo'),
      ),
      body: Column(
        children: [
          if (_fromFallback)
            Container(
              width: double.infinity,
              color: Colors.amber.withValues(alpha: 0.16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: const Text(
                'Modo demostración: sin conexión a /api/admin/products.',
                style: TextStyle(color: Colors.amber, fontSize: 12),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar platillo o descripción...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: filters.map((String cat) {
                final bool selected = _selectedCategory == cat;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : visible.isEmpty
                    ? const Center(child: Text('No hay platillos para mostrar.'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, int i) {
                          final ProductModel p = visible[i];
                          return Card(
                            color: const Color(0xFF141821),
                            child: ListTile(
                              title: Text(
                                '${p.name} • \$${p.price.toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                '${p.category} — ${p.description}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Switch(
                                    value: p.isAvailable,
                                    onChanged: (bool val) =>
                                        _toggleAvailability(p, val),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined),
                                    onPressed: () => _openFormDialog(existing: p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    onPressed: () => _deleteProduct(p),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}