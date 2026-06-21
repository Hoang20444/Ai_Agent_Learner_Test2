import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/app_state.dart';
import '../../widgets/app_background.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _baseUrl = TextEditingController();
  bool _isRegister = false;
  bool _isLoading = false;
  bool _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _baseUrl.text = context.read<AppState>().baseUrl;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _baseUrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final state = context.read<AppState>();
    try {
      await state.setBaseUrl(_baseUrl.text);
      if (_isRegister) {
        await state.register(_name.text, _email.text, _password.text);
      } else {
        await state.login(_email.text, _password.text);
      }
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth > 760;
                    final form = _AuthForm(
                      formKey: _formKey,
                      isRegister: _isRegister,
                      isLoading: _isLoading,
                      obscure: _obscure,
                      error: _error,
                      name: _name,
                      email: _email,
                      password: _password,
                      baseUrl: _baseUrl,
                      onToggleMode: () =>
                          setState(() => _isRegister = !_isRegister),
                      onToggleObscure: () =>
                          setState(() => _obscure = !_obscure),
                      onSubmit: _submit,
                    );

                    if (!wide) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const _BrandPanel(),
                          const SizedBox(height: 18),
                          form,
                        ],
                      );
                    }

                    return Row(
                      children: [
                        const Expanded(child: _BrandPanel()),
                        const SizedBox(width: 24),
                        Expanded(child: form),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.school_rounded,
              color: Colors.white,
              size: 34,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'HanGo',
            style: Theme.of(
              context,
            ).textTheme.headlineLarge?.copyWith(fontSize: 44),
          ),
          const SizedBox(height: 10),
          Text(
            'Luyện thi tiếng Anh THPTQG với bài thi, phân tích điểm yếu, gợi ý khóa học và AI Assistant theo từng bài học.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFF48635A),
                  height: 1.45,
                ),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: const [
              _TrustPill(icon: Icons.verified_rounded, label: 'JWT bảo mật'),
              _TrustPill(
                icon: Icons.psychology_alt_rounded,
                label: 'AI có guardrail',
              ),
              _TrustPill(
                icon: Icons.insights_rounded,
                label: 'Weakness analysis',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TrustPill extends StatelessWidget {
  const _TrustPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFDDEBE4)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _AuthForm extends StatelessWidget {
  const _AuthForm({
    required this.formKey,
    required this.isRegister,
    required this.isLoading,
    required this.obscure,
    required this.name,
    required this.email,
    required this.password,
    required this.baseUrl,
    required this.onToggleMode,
    required this.onToggleObscure,
    required this.onSubmit,
    this.error,
  });

  final GlobalKey<FormState> formKey;
  final bool isRegister;
  final bool isLoading;
  final bool obscure;
  final String? error;
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController password;
  final TextEditingController baseUrl;
  final VoidCallback onToggleMode;
  final VoidCallback onToggleObscure;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Align(
                  key: ValueKey(isRegister),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    isRegister ? 'Tạo tài khoản learner' : 'Đăng nhập',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                isRegister
                    ? 'Bắt đầu hành trình luyện thi cá nhân hóa.'
                    : 'Tiếp tục nơi bạn đã dừng lại.',
              ),
              const SizedBox(height: 20),
              if (isRegister) ...[
                TextFormField(
                  controller: name,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Họ tên',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nhập họ tên'
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) {
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return 'Nhập email';
                  if (!text.contains('@')) return 'Email chưa hợp lệ';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: password,
                obscureText: obscure,
                onFieldSubmitted: (_) => onSubmit(),
                decoration: InputDecoration(
                  labelText: 'Mật khẩu',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onPressed: onToggleObscure,
                    icon: Icon(
                      obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  final text = value ?? '';
                  if (text.isEmpty) return 'Nhập mật khẩu';
                  if (isRegister && text.length < 6)
                    return 'Mật khẩu tối thiểu 6 ký tự';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Backend URL'),
                children: [
                  TextFormField(
                    controller: baseUrl,
                    decoration: const InputDecoration(
                      labelText: 'Base URL',
                      prefixIcon: Icon(Icons.link_rounded),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Nhập base URL'
                        : null,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
              if (error != null) ...[
                const SizedBox(height: 12),
                _ErrorBox(message: error!),
              ],
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: isLoading ? null : onSubmit,
                icon: isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.arrow_forward_rounded),
                label: Text(isRegister ? 'Đăng ký' : 'Đăng nhập'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: isLoading ? null : onToggleMode,
                child: Text(
                  isRegister
                      ? 'Đã có tài khoản? Đăng nhập'
                      : 'Chưa có tài khoản? Đăng ký',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFBE123C)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF9F1239)),
            ),
          ),
        ],
      ),
    );
  }
}
