import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../state/cart_controller.dart';
import 'admin/admin_dashboard.dart';
import 'login_screen.dart';
import 'menu_screen.dart';

class HomeScreen extends StatefulWidget {
  final CartController cartController;

  const HomeScreen({
    super.key,
    required this.cartController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService();
  UserModel? _currentUser;

  @override
  void initState() {
    super.initState();
    _loadSavedUser();
  }

  Future<void> _loadSavedUser() async {
    final user = await _authService.getSavedUser();
    if (!mounted) return;
    setState(() => _currentUser = user);
  }

  void _showPlaceholder(BuildContext context, String section) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Próximamente conectaremos la pantalla de: $section'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1F2633),
      ),
    );
  }

  Future<void> _openMenu() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuScreen(cartController: widget.cartController),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openAdmin() async {
    final user = _currentUser;
    if (user == null || !user.isAdmin) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminDashboard(currentUser: user),
      ),
    );
  }

  Future<void> _openLogin() async {
    final UserModel? loggedUser = await Navigator.of(context).push<UserModel>(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          onLoginSuccess: (UserModel user) {
            Navigator.of(context).pop(user);
          },
        ),
      ),
    );

    if (loggedUser == null || !mounted) return;

    setState(() => _currentUser = loggedUser);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          loggedUser.isAdmin
              ? 'Sesión admin iniciada: ${loggedUser.name}'
              : '¡Hola, ${loggedUser.name}!',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1F2633),
      ),
    );
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    setState(() => _currentUser = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sesión cerrada.'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF1F2633),
      ),
    );
  }

  String _shortName(String fullName) {
    final trimmed = fullName.trim();
    if (trimmed.isEmpty) return 'Usuario';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    final bool isWide = width >= 980;
    final bool showCompactTitle = width < 420;
    final UserModel? user = _currentUser;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: isWide ? 20 : 12,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.local_fire_department,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "PIMO'S",
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: showCompactTitle ? 1.0 : 1.5,
                fontSize: showCompactTitle ? 18 : 22,
              ),
            ),
          ],
        ),
        actions: isWide
            ? [
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Inicio',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
                TextButton(
                  onPressed: _openMenu,
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Menú',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _showPlaceholder(context, 'Nosotros / Contacto'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  child: const Text(
                    'Contacto',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
                if (user != null && user.isAdmin)
                  TextButton.icon(
                    onPressed: _openAdmin,
                    icon: const Icon(Icons.admin_panel_settings, size: 18),
                    label: const Text('Admin'),
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                  ),
                const SizedBox(width: 6),
                if (user == null)
                  OutlinedButton.icon(
                    onPressed: _openLogin,
                    icon: const Icon(Icons.person_outline, size: 18),
                    label: const Text('Iniciar sesión'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout, size: 18),
                    label: Text('Salir (${_shortName(user.name)})'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white24),
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: AnimatedBuilder(
                    animation: widget.cartController,
                    builder: (context, _) {
                      final count = widget.cartController.totalCount;
                      return ElevatedButton.icon(
                        onPressed: _openMenu,
                        icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                        label: Text(count > 0 ? 'Ordenar ($count)' : 'Ordenar'),
                        style: ElevatedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ]
            : [
                IconButton(
                  tooltip: user == null ? 'Iniciar sesión' : 'Cerrar sesión',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(user == null ? Icons.person_outline : Icons.logout),
                  onPressed: user == null ? _openLogin : _logout,
                ),
                if (user != null && user.isAdmin)
                  IconButton(
                    tooltip: 'Panel Admin',
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.admin_panel_settings),
                    onPressed: _openAdmin,
                  ),
                IconButton(
                  tooltip: 'Menú',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.restaurant_menu),
                  onPressed: _openMenu,
                ),
              ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // HERO SECTION
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 80 : 24,
                vertical: isWide ? 90 : 56,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF14090B), Color(0xFF0B0E14)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Theme.of(context)
                                .colorScheme
                                .primary
                                .withValues(alpha: 0.5),
                          ),
                        ),
                        child: const Text(
                          'Alitas • Boneless • Hamburguesas • Papas',
                          style: TextStyle(
                            color: Color(0xFFFFB4A9),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Sabor intenso,\nrecién salido de la parrilla.',
                        style: TextStyle(
                          fontSize: isWide ? 52 : 34,
                          fontWeight: FontWeight.w900,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 18),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 560),
                        child: const Text(
                          "En Pimo's preparamos nuestras alitas con salsas de la casa y hamburguesas jugosas al momento. Explora el menú, inicia sesión con tu correo o teléfono y haz tu pedido en minutos.",
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            height: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          ElevatedButton.icon(
                            onPressed: _openMenu,
                            icon: const Icon(Icons.restaurant_menu),
                            label: const Text('Ver menú y ordenar'),
                          ),
                          if (user == null)
                            OutlinedButton.icon(
                              onPressed: _openLogin,
                              icon: const Icon(Icons.login),
                              label: const Text('Entrar / Crear cuenta'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white30),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            )
                          else if (user.isAdmin)
                            OutlinedButton.icon(
                              onPressed: _openAdmin,
                              icon: const Icon(Icons.admin_panel_settings),
                              label: const Text('Ir al panel admin'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.white,
                                side: const BorderSide(color: Colors.white30),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ESPECIALIDADES
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 80 : 24,
                vertical: 56,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nuestras especialidades',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Los favoritos de la casa, preparados al instante.',
                      style: TextStyle(color: Colors.white60, fontSize: 15),
                    ),
                    const SizedBox(height: 28),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final int crossAxisCount = constraints.maxWidth >= 900
                            ? 4
                            : constraints.maxWidth >= 560
                                ? 2
                                : 1;

                        final items = [
                          (
                            icon: Icons.whatshot,
                            title: 'Alitas',
                            desc:
                                'Crujientes y bañadas en BBQ, Búfalo, Mango Habanero y más.',
                          ),
                          (
                            icon: Icons.lunch_dining,
                            title: 'Hamburguesas',
                            desc:
                                'Carne jugosa a la plancha, queso derretido y pan artesanal.',
                          ),
                          (
                            icon: Icons.fastfood,
                            title: 'Boneless',
                            desc:
                                'Trozos de pechuga sin hueso listos para combinar con tu salsa.',
                          ),
                          (
                            icon: Icons.takeout_dining,
                            title: 'Papas & Combos',
                            desc:
                                'A la francesa, gajo y paquetes ideales para compartir.',
                          ),
                        ];

                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: items.length,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: crossAxisCount == 1 ? 2.6 : 1.15,
                          ),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    item.icon,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    item.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    item.desc,
                                    style: const TextStyle(
                                      color: Colors.white60,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // HORARIOS Y CONTACTO
            Container(
              width: double.infinity,
              color: const Color(0xFF0F131B),
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 80 : 24,
                vertical: 40,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Wrap(
                    spacing: 48,
                    runSpacing: 24,
                    children: const [
                      _InfoBlock(
                        icon: Icons.schedule,
                        title: 'Horarios',
                        lines: [
                          'Lunes a Jueves: 1:00 PM - 10:00 PM',
                          'Viernes a Domingo: 1:00 PM - 11:30 PM',
                        ],
                      ),
                      _InfoBlock(
                        icon: Icons.delivery_dining,
                        title: 'Pedidos',
                        lines: [
                          'Para recoger en sucursal',
                          'O envío a domicilio desde la web',
                        ],
                      ),
                      _InfoBlock(
                        icon: Icons.phone_in_talk,
                        title: 'Contacto',
                        lines: [
                          'Inicia sesión con tu correo o teléfono',
                          'Atención rápida para tus órdenes',
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // FOOTER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 24),
              color: const Color(0xFF080A0F),
              child: const Center(
                child: Text(
                  "© 2026 Pimo's • Todos los derechos reservados",
                  style: TextStyle(color: Colors.white38, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> lines;

  const _InfoBlock({
    required this.icon,
    required this.title,
    required this.lines,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                for (final line in lines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      line,
                      style: const TextStyle(
                        color: Colors.white60,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}