import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../application/auth_cubit.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final auth = AuthCubit();
  bool isRegistering = false;
  File? _imageFile;

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const backgroundColor = Color(0xFFFDF7FD);
    const primaryPurple = Color(0xFF8F67E8);
    const darkText = Color(0xFF1D1B20);

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: BlocConsumer<AuthCubit, AuthState>(
              bloc: auth,
              listener: (context, state) {
                if (state is Unauthenticated) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Error: Verifica tus credenciales. Si acabas de registrarte, confirma tu email.')),
                  );
                }
              },
              builder: (context, state) {
                if (state is AuthLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is Authenticated) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      isRegistering ? 'Crear Cuenta' : 'Bienvenido',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: darkText,
                        letterSpacing: 0.5,
                      ),
                    ),
                    if (!isRegistering)
                      Text(
                        'Ingresa tus datos para continuar',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    const SizedBox(height: 40),
                    if (isRegistering) ...[
                      Center(
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: _imageFile != null
                                ? FileImage(_imageFile!)
                                : null,
                            child: _imageFile == null
                                ? const Icon(Icons.add_a_photo,
                                    size: 40, color: Colors.grey)
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      _buildUnderlineInput(
                        controller: nameCtrl,
                        label: 'Nombre',
                        isObscure: false,
                        accentColor: primaryPurple,
                      ),
                      const SizedBox(height: 30),
                    ],
                    _buildUnderlineInput(
                      controller: emailCtrl,
                      label: 'Email',
                      isObscure: false,
                      accentColor: primaryPurple,
                    ),
                    const SizedBox(height: 30),
                    _buildUnderlineInput(
                      controller: passCtrl,
                      label: 'Password',
                      isObscure: true,
                      accentColor: primaryPurple,
                    ),
                    const SizedBox(height: 60),
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: primaryPurple.withOpacity(0.3),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: SizedBox(
                          width: 200,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              final email = emailCtrl.text.trim();
                              final pass = passCtrl.text.trim();
                              final name = nameCtrl.text.trim();

                              if (isRegistering) {
                                if (name.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Ingresa tu nombre')),
                                  );
                                  return;
                                }
                                auth.signUpEmail(
                                  email: email,
                                  password: pass,
                                  name: name,
                                  imageFile: _imageFile,
                                );
                              } else {
                                auth.signInEmail(email, pass);
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryPurple,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                            child: Text(
                              isRegistering ? 'Registrarse' : 'Ingresar',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          isRegistering = !isRegistering;
                        });
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: primaryPurple,
                      ),
                      child: Text(
                        isRegistering
                            ? '¿Ya tienes cuenta? Ingresa aquí'
                            : '¿No tienes cuenta? Regístrate',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: primaryPurple,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnderlineInput({
    required TextEditingController controller,
    required String label,
    required bool isObscure,
    required Color accentColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.black54,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        TextField(
          controller: controller,
          obscureText: isObscure,
          style: const TextStyle(color: Colors.black87),
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.black26),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: accentColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
