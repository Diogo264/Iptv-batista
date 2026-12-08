import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/xtream_service.dart';
import 'catalog_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final server = TextEditingController();
  final username = TextEditingController();
  final password = TextEditingController();
  final storage = const FlutterSecureStorage();
  bool obscure = true, loading = false;

  @override
  void initState() { super.initState(); _restore(); }
  Future<void> _restore() async {
    server.text = await storage.read(key: 'xt_server') ?? '';
    username.text = await storage.read(key: 'xt_user') ?? '';
    password.text = await storage.read(key: 'xt_pass') ?? '';
    if (mounted) setState(() {});
  }
  @override
  void dispose() { server.dispose(); username.dispose(); password.dispose(); super.dispose(); }

  Future<void> connect() async {
    final s = server.text.trim(), u = username.text.trim(), p = password.text;
    if (s.isEmpty || u.isEmpty || p.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Preencha servidor, usuário e senha.'))); return;
    }
    if (!s.startsWith('http://') && !s.startsWith('https://')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Informe o endereço completo, começando com http:// ou https://.'))); return;
    }
    setState(() => loading = true);
    try {
      final service = XtreamService(server: s, username: u, password: p);
      await service.authenticate();
      await storage.write(key: 'xt_server', value: s);
      await storage.write(key: 'xt_user', value: u);
      await storage.write(key: 'xt_pass', value: p);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => CatalogScreen(service: service)));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Não foi possível conectar: ${e.toString().replaceFirst('Exception: ', '')}')));
    } finally { if (mounted) setState(() => loading = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 480), child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 38), const Icon(Icons.live_tv_rounded, size: 68, color: Color(0xFF9B7BFF)),
        const SizedBox(height: 18), const Text('IPTV BATISTA', textAlign: TextAlign.center, style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: 2)),
        const SizedBox(height: 8), Text('Seu entretenimento em um só lugar', textAlign: TextAlign.center, style: TextStyle(color: Colors.white.withValues(alpha: .65))),
        const SizedBox(height: 42), const Text('Entrar com Xtream Codes', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 18), TextField(controller: server, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'Endereço do servidor', hintText: 'http://servidor:porta', prefixIcon: Icon(Icons.dns_outlined))),
        const SizedBox(height: 14), TextField(controller: username, decoration: const InputDecoration(labelText: 'Usuário', prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 14), TextField(controller: password, obscureText: obscure, decoration: InputDecoration(labelText: 'Senha', prefixIcon: const Icon(Icons.lock_outline), suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility : Icons.visibility_off)))),
        const SizedBox(height: 22), FilledButton(onPressed: loading ? null : connect, style: FilledButton.styleFrom(backgroundColor: const Color(0xFF7652E8), padding: const EdgeInsets.symmetric(vertical: 17)), child: loading ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('CONECTAR')),
        const SizedBox(height: 22), Text('As credenciais ficam salvas com armazenamento seguro no aparelho. Use apenas serviços e conteúdos autorizados.', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: .48))),
      ]))))));
}
