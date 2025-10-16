import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/auth_viewmodel.dart';
import 'login_page.dart'; // ✅ Asegúrate de tener este import correcto

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  // 🔹 Controladores de los campos
  final _name = TextEditingController();
  final _dni = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();

  // 🔹 Variables de selección
  String _role = 'cliente';
  String? _category;

  final _categories = const [
    'limpieza',
    'plomería',
    'electricidad',
    'pintura',
    'carpintería',
    'técnico en soporte ti',
    'técnico de computadoras',
    'técnico informático',
  ];

  @override
  void dispose() {
    _name.dispose();
    _dni.dispose();
    _phone.dispose();
    _address.dispose();
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  // 🔍 Validadores
  String? _validateName(String? v) =>
      (v == null || v.trim().isEmpty) ? 'El nombre es obligatorio' : null;

  String? _validateDNI(String? v) {
    if (v == null || v.isEmpty) return 'El DNI es obligatorio';
    if (!RegExp(r'^\d{8}$').hasMatch(v)) return 'Debe tener 8 dígitos';
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.isEmpty) return 'El celular es obligatorio';
    if (!RegExp(r'^\d{9}$').hasMatch(v)) return 'Debe tener 9 dígitos';
    return null;
  }

  String? _validateAddress(String? v) =>
      (v == null || v.isEmpty) ? 'La dirección es obligatoria' : null;

  String? _validateEmail(String? v) {
    if (v == null || v.isEmpty) return 'El correo es obligatorio';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Correo inválido';
    return null;
  }

  String? _validatePass(String? v) =>
      (v == null || v.length < 6) ? 'Mínimo 6 caracteres' : null;

  // 🔹 Lógica de registro
  Future<void> _doRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<AuthViewModel>();

    // Validar categoría si es trabajador
    if (_role == 'trabajador' && (_category == null || _category!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una categoría')),
      );
      return;
    }

    // 🔹 Estandarizamos formato de guardado
    final standardizedRole = (_role == 'trabajador') ? 'worker' : 'client';
    final normalizedCategory =
        (_category != null) ? _category!.trim().toLowerCase() : null;

    final user = await vm.register(
      name: _name.text.trim(),
      email: _email.text.trim(),
      password: _pass.text.trim(),
      phone: _phone.text.trim(),
      role: standardizedRole,
      category: standardizedRole == 'worker' ? normalizedCategory : null,
      address: _address.text.trim(),
    );

    if (!mounted) return;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.error ?? 'No se pudo registrar')),
      );
      return;
    }

    // 🎉 Éxito
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Cuenta creada correctamente ✅')),
    );

    // Limpiar campos
    _formKey.currentState!.reset();
    _name.clear();
    _dni.clear();
    _phone.clear();
    _address.clear();
    _email.clear();
    _pass.clear();

    // 🔄 Redirigir al login
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<AuthViewModel, bool>((vm) => vm.loading);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro de usuario'),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: _validateName,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _dni,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'DNI',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
                validator: _validateDNI,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Celular',
                  prefixIcon: Icon(Icons.phone_android),
                ),
                validator: _validatePhone,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _address,
                decoration: const InputDecoration(
                  labelText: 'Dirección',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: _validateAddress,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correo electrónico',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: _validateEmail,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _pass,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Contraseña',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                validator: _validatePass,
              ),
              const SizedBox(height: 20),

              // 🎭 Selección de rol
              Row(
                children: [
                  const Text(
                    'Rol:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 12),
                  DropdownButton<String>(
                    value: _role,
                    items: const [
                      DropdownMenuItem(value: 'cliente', child: Text('Cliente')),
                      DropdownMenuItem(
                          value: 'trabajador', child: Text('Trabajador')),
                    ],
                    onChanged: (v) => setState(() => _role = v!),
                  ),
                ],
              ),

              // 👷 Categoría solo si es trabajador
              if (_role == 'trabajador') ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text(
                      'Categoría:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 12),
                    DropdownButton<String>(
                      value: _category,
                      hint: const Text('Selecciona categoría'),
                      items: _categories
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(
                                  c[0].toUpperCase() + c.substring(1),
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.check_circle_outline),
                  label: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Registrarme'),
                  onPressed: isLoading ? null : _doRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
