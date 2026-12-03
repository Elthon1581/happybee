import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/happybee_provider.dart';
import '../../theme/app_theme.dart';

class ChildProfileScreen extends StatefulWidget {
  const ChildProfileScreen({super.key});

  @override
  State<ChildProfileScreen> createState() => _ChildProfileScreenState();
}

class _ChildProfileScreenState extends State<ChildProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  int _selectedAge = 8;
  String _selectedAvatar = 'bee_explorer';

  static const _avatars = [
    {
      'id': 'bee_explorer',
      'label': 'Abeja Exploradora',
      'icon': Icons.explore,
    },
    {
      'id': 'bee_star',
      'label': 'Abeja Estrella',
      'icon': Icons.star,
    },
    {
      'id': 'bee_hero',
      'label': 'Abeja Súper Limpia',
      'icon': Icons.shield,
    },
  ];

  @override
  void initState() {
    super.initState();
    final existing = context.read<HappyBeeProvider>().activeChild;
    if (existing != null) {
      _nameController.text = existing.nombre;
      _selectedAge = existing.edad.clamp(7, 12);
      _selectedAvatar = existing.avatar;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().firebaseUser?.uid;
    if (uid == null) return;

    final provider = context.read<HappyBeeProvider>();
    final ok = await provider.saveChild(
      apoderadoUid: uid,
      nombre: _nameController.text,
      edad: _selectedAge,
      avatar: _selectedAvatar,
    );

    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil infantil guardado en Firestore')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HappyBeeProvider>();
    final isEditing = provider.activeChild != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Perfil Infantil' : 'Crear Perfil Infantil'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Datos del niño/a (uso demostrativo)',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.charcoalText,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Usa un nombre o alias ficticio para la demostración del hábito.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre o alias del niño/a',
                    prefixIcon: Icon(Icons.face_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa un nombre o alias';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                DropdownButtonFormField<int>(
                  initialValue: _selectedAge,
                  decoration: const InputDecoration(
                    labelText: 'Edad (7 a 12 años)',
                    prefixIcon: Icon(Icons.cake_outlined),
                  ),
                  items: [7, 8, 9, 10, 11, 12]
                      .map(
                        (age) => DropdownMenuItem(
                          value: age,
                          child: Text('$age años'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedAge = value);
                    }
                  },
                ),
                const SizedBox(height: 22),
                const Text(
                  'Elige un avatar HappyBee:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.charcoalText,
                  ),
                ),
                const SizedBox(height: 12),
                ..._avatars.map((item) {
                  final isSelected = _selectedAvatar == item['id'];
                  return Card(
                    color: isSelected
                        ? AppTheme.honeyPrimary.withValues(alpha: 0.25)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected
                            ? AppTheme.honeyPrimary
                            : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppTheme.honeyPrimary,
                        foregroundColor: AppTheme.charcoalText,
                        child: Icon(item['icon'] as IconData),
                      ),
                      title: Text(item['label'] as String),
                      trailing: isSelected
                          ? const Icon(Icons.check_circle,
                              color: AppTheme.mintAccent)
                          : null,
                      onTap: () {
                        setState(() => _selectedAvatar = item['id'] as String);
                      },
                    ),
                  );
                }),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: provider.isLoading ? null : _save,
                  child: provider.isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Guardar perfil infantil'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}