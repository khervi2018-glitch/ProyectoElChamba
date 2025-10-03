import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/auth_viewmodel.dart';
import '../view/auth_gate.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _role = "cliente"; // valor por defecto
  String? _category;

  final List<String> _categories = [
    "Electricista",
    "Plomero",
    "Carpintero",
    "Pintor",
    "Gasfitero",
  ];

  Future<void> _doRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final vm = context.read<AuthViewModel>();

    final user = await vm.register(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
      role: _role,
      category: _role == "trabajador" ? _category : null,
    );

    if (!mounted) return;

    if (user != null) {
      // Registro exitoso → redirigir a AuthGate
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AuthGate()),
        (route) => false,
      );
    } else {
      // Manejo de error con SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(vm.error ?? "Error al registrar usuario"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AuthViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text("Registro")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Nombre completo"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Campo obligatorio" : null,
              ),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: "Celular"),
              ),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "Correo"),
                validator: (v) =>
                    v == null || !v.contains("@") ? "Correo inválido" : null,
              ),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: "Contraseña"),
                obscureText: true,
                validator: (v) => v == null || v.length < 6
                    ? "Mínimo 6 caracteres"
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _role,
                decoration: const InputDecoration(labelText: "Rol"),
                items: const [
                  DropdownMenuItem(value: "cliente", child: Text("Cliente")),
                  DropdownMenuItem(value: "trabajador", child: Text("Trabajador")),
                ],
                onChanged: (val) {
                  setState(() => _role = val ?? "cliente");
                },
              ),
              if (_role == "trabajador") ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _category,
                  decoration:
                      const InputDecoration(labelText: "Categoría del trabajador"),
                  items: _categories
                      .map((c) =>
                          DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (val) {
                    setState(() => _category = val);
                  },
                  validator: (v) =>
                      v == null ? "Selecciona una categoría" : null,
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: vm.loading ? null : _doRegister,
                child: vm.loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Registrarme"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
