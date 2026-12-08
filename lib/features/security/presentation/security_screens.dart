import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/security/auth_controller.dart';
import '../../../core/security/pin_policy.dart';

class SecurityScaffold extends StatelessWidget {
  const SecurityScaffold({super.key, required this.child});
  final Widget child;
  @override Widget build(BuildContext context) => Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: child))));
}

class PinSetupPage extends ConsumerStatefulWidget {
  const PinSetupPage({super.key});
  @override ConsumerState<PinSetupPage> createState() => _PinSetupState();
}
class _PinSetupState extends ConsumerState<PinSetupPage> {
  final first = TextEditingController(); final confirm = TextEditingController(); String? error; bool busy = false;
  Future<void> save() async { setState(() => busy = true); final result = await ref.read(authControllerProvider.notifier).setupPin(first.text, confirm.text); if (!mounted) return; setState(() { busy = false; error = result; }); if (result == null) context.go('/home'); }
  @override void dispose() { first.dispose(); confirm.dispose(); super.dispose(); }
  @override Widget build(BuildContext context) => SecurityScaffold(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Icon(Icons.lock_outline_rounded, size: 56, color: AppColors.primary), const SizedBox(height: 20), Text('Protect your money', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 8), Text('Create a 6-digit PIN. It stays on this device and protects access to Kipi Money.', style: Theme.of(context).textTheme.bodyLarge), const SizedBox(height: 28), TextField(controller: first, obscureText: true, keyboardType: TextInputType.number, maxLength: PinPolicy.length, decoration: const InputDecoration(labelText: 'PIN', prefixIcon: Icon(Icons.password_rounded))), const SizedBox(height: 12), TextField(controller: confirm, obscureText: true, keyboardType: TextInputType.number, maxLength: PinPolicy.length, decoration: const InputDecoration(labelText: 'Confirm PIN', prefixIcon: Icon(Icons.verified_user_outlined))), if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))), const SizedBox(height: 20), SizedBox(width: double.infinity, child: FilledButton(onPressed: busy ? null : save, child: busy ? const CircularProgressIndicator() : const Text('Enable PIN protection'))) ]));
}

class LockPage extends ConsumerStatefulWidget {
  const LockPage({super.key});
  @override ConsumerState<LockPage> createState() => _LockState();
}
class _LockState extends ConsumerState<LockPage> {
  String pin = ''; String message = ''; bool busy = false;
  void add(String digit) { if (pin.length < PinPolicy.length) setState(() => pin += digit); if (pin.length == PinPolicy.length) unlock(); }
  void remove() { if (pin.isNotEmpty) setState(() => pin = pin.substring(0, pin.length - 1)); }
  Future<void> unlock() async { setState(() => busy = true); final ok = await ref.read(authControllerProvider.notifier).unlock(pin); if (!mounted) return; setState(() { busy = false; if (!ok) pin = ''; message = ok ? '' : 'Incorrect PIN'; }); if (ok) context.go('/home'); }
  @override Widget build(BuildContext context) { final state = ref.watch(authControllerProvider); final blocked = state.status == AuthStatus.temporarilyLocked; return Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Container(width: 72, height: 72, decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.trending_up_rounded, color: Colors.white, size: 42)), const SizedBox(height: 20), Text('Welcome back', style: Theme.of(context).textTheme.headlineMedium), const SizedBox(height: 8), Text(blocked ? 'Try again later' : 'Enter your PIN to continue'), const SizedBox(height: 24), Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(PinPolicy.length, (i) => Container(width: 14, height: 14, margin: const EdgeInsets.all(7), decoration: BoxDecoration(shape: BoxShape.circle, color: i < pin.length ? AppColors.primary : Theme.of(context).colorScheme.outline)))), if (message.isNotEmpty) Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)), const SizedBox(height: 24), ...List.generate(3, (row) => Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(3, (col) => _key(context, '${row * 3 + col + 1}', blocked))), Row(mainAxisAlignment: MainAxisAlignment.center, children: [const SizedBox(width: 88, height: 64), _key(context, '0', blocked), IconButton(tooltip: 'Delete digit', onPressed: busy ? null : remove, icon: const Icon(Icons.backspace_outlined))]) ]))))); }
  Widget _key(BuildContext context, String value, bool blocked) => Padding(padding: const EdgeInsets.all(6), child: SizedBox(width: 76, height: 52, child: FilledButton.tonal(onPressed: busy || blocked ? null : () => add(value), child: Text(value, style: const TextStyle(fontSize: 20))));
}
