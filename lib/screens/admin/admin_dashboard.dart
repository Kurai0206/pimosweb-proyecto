import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import 'admin_users.dart';
import 'admin_products_screen.dart';

class AdminDashboard extends StatelessWidget {
  final UserModel currentUser;

  const AdminDashboard({
    super.key,
    required this.currentUser,
  });

  @override
  Widget build(BuildContext context) {
    if (!currentUser.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Acceso restringido')),
        body: const Center(
          child: Text('Esta sección es exclusiva para administradores.'),
        ),
      );
    }

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text("Panel Admin • Pimo's (${currentUser.name})"),
          bottom: TabBar(
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: const [
              Tab(icon: Icon(Icons.people_outline), text: 'Usuarios'),
              Tab(icon: Icon(Icons.restaurant_menu), text: 'Menú (CRUD)'),
              Tab(icon: Icon(Icons.receipt_long), text: 'Pedidos'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AdminUsersView(currentAdminId: currentUser.id),
            const AdminProductsScreen(),
            const _AdminSectionPlaceholder(
              title: 'Gestión de Pedidos',
              subtitle:
                  'Aquí conectaremos GET /api/admin/orders y PATCH /api/admin/orders/{id}/status para actualizar estados.',
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminSectionPlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;

  const _AdminSectionPlaceholder({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.construction_outlined,
                size: 42,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white60, height: 1.45),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}