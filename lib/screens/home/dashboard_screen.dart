import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/happybee_provider.dart';
import '../../theme/app_theme.dart';
import '../profile/child_profile_screen.dart';
import '../session/brushing_session_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String? _loadedUid;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final uid = context.read<AuthProvider>().firebaseUser?.uid;
    if (uid != null && uid != _loadedUid) {
      _loadedUid = uid;
      Future.microtask(() {
        if (mounted) {
          context.read<HappyBeeProvider>().loadGuardianData(uid);
        }
      });
    }
  }

  IconData _avatarIcon(String avatarId) {
    switch (avatarId) {
      case 'bee_star':
        return Icons.star;
      case 'bee_hero':
        return Icons.shield;
      default:
        return Icons.explore;
    }
  }

  String _formatDate(DateTime date) {
    final d = date.day.toString().padLeft(2, '0');
    final m = date.month.toString().padLeft(2, '0');
    final h = date.hour.toString().padLeft(2, '0');
    final min = date.minute.toString().padLeft(2, '0');
    return '$d/$m/${date.year} $h:$min';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final happyBee = context.watch<HappyBeeProvider>();
    final guardianName =
        auth.userProfile?.nombre ?? auth.firebaseUser?.email ?? 'Apoderado';
    final child = happyBee.activeChild;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel HappyBee'),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () {
              happyBee.clearData();
              auth.logout();
            },
          ),
        ],
      ),
      body: happyBee.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                final uid = auth.firebaseUser?.uid;
                if (uid != null) {
                  await happyBee.loadGuardianData(uid);
                }
              },
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(
                    'Hola, $guardianName',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.charcoalText,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (child == null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.child_care,
                              size: 54,
                              color: AppTheme.skySecondary,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Aún no has creado un perfil infantil',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Crea el perfil del niño o niña para iniciar sesiones guiadas de cepillado.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.black54),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ChildProfileScreen(),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Crear perfil infantil'),
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: AppTheme.honeyPrimary,
                              foregroundColor: AppTheme.charcoalText,
                              child: Icon(_avatarIcon(child.avatar), size: 30),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    child.nombre,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${child.edad} años · Perfil activo',
                                    style: const TextStyle(
                                      color: AppTheme.skySecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Editar perfil',
                              icon: const Icon(Icons.edit_outlined),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ChildProfileScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _MetricCard(
                            title: 'Sesiones totales',
                            value: '${happyBee.totalCompletedSessions}',
                            color: AppTheme.mintAccent,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _MetricCard(
                            title: 'Últimos 7 días',
                            value: '${happyBee.sessionsThisWeek}',
                            color: AppTheme.skySecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final uid = context.read<AuthProvider>().firebaseUser?.uid;
                        final provider = context.read<HappyBeeProvider>();

                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const BrushingSessionScreen(),
                          ),
                        );

                        if (uid != null && mounted) {
                          await provider.loadGuardianData(uid);
                        }
                      },
                      icon: const Icon(Icons.timer),
                      label: const Text('Iniciar sesión de cepillado'),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Historial de cepillados',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.charcoalText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (happyBee.sessions.isEmpty)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Todavía no hay sesiones registradas.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                      )
                    else
                      ...happyBee.sessions.map(
                        (s) => Card(
                          child: ListTile(
                            leading: const Icon(
                              Icons.check_circle,
                              color: AppTheme.mintAccent,
                            ),
                            title: Text(
                              '${_formatDate(s.fecha)} · ${s.duracion}s',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              'Estado: ${s.estado} · Evidencia: ${s.estadoEvidencia}',
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}