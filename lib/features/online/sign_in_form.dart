import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/strings.dart';
import '../../online/online_api.dart';
import '../../online/online_repo.dart';
import '../../online/online_saver.dart';
import '../common/fields.dart';

enum SignInKind { signUp, signIn, recover }

String onlineProblemText(OnlineProblem p) => switch (p) {
  OnlineProblem.offline => S.noConnection,
  OnlineProblem.wrong => S.wrongSignIn,
  OnlineProblem.nameTaken => S.nameTaken,
  OnlineProblem.tooMany => S.tooManySignIns,
  OnlineProblem.signedOut => S.signedOutOnline,
  OnlineProblem.changed => S.onlineChanged,
  OnlineProblem.tooBig => S.onlineTooBig,
  OnlineProblem.tooNew => S.onlineTooNew,
  OnlineProblem.damaged => S.onlineDamaged,
};

/// Make an account, sign in, or set a new password with the recovery code.
class SignInForm extends ConsumerStatefulWidget {
  const SignInForm({
    super.key,
    required this.kind,
    required this.onForgot,
    required this.onDone,
    this.fixedName,
  });
  final SignInKind kind;

  /// Signing in again: the records here belong to this account.
  final String? fixedName;
  final VoidCallback onForgot;

  /// Signed in. With the recovery code to show, if there is a new one.
  final void Function(String? code) onDone;

  @override
  ConsumerState<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends ConsumerState<SignInForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.fixedName);
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _busy = false;
  bool _show = false;
  String _problem = '';

  @override
  void dispose() {
    _name.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _problem = '';
    });
    String? problem;
    String? code;
    try {
      code = await ref.read(onlineSaverProvider.notifier).alone((r) async {
        switch (widget.kind) {
          case SignInKind.signUp:
            return r.signUp(_name.text, _password.text);
          case SignInKind.signIn:
            await r.signIn(_name.text, _password.text);
            return null;
          case SignInKind.recover:
            return r.recover(_name.text, _code.text, _password.text);
        }
      });
    } on OnlineException catch (e) {
      problem =
          e.problem == OnlineProblem.wrong && widget.kind == SignInKind.recover
          ? S.wrongCode
          : onlineProblemText(e.problem);
    } catch (_) {
      problem = S.somethingWrong;
    }
    if (problem == null) {
      // Even if this form is already gone: the code is shown only once.
      widget.onDone(code);
      return;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _problem = problem!;
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = Theme.of(context).colorScheme.error;
    final text = Theme.of(context).textTheme;
    final kind = widget.kind;
    final isNew = kind != SignInKind.signIn;
    final title = switch (kind) {
      SignInKind.signUp => S.makeAccount,
      SignInKind.signIn => S.signIn,
      SignInKind.recover => S.setNewPassword,
    };
    return AutofillGroup(
      child: Form(
        key: _form,
        autovalidateMode: recheckAfterError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: text.headlineSmall),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              readOnly: widget.fixedName != null,
              maxLength: 50,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: S.accountName,
                helperText: kind == SignInKind.signUp
                    ? S.accountNameHelp
                    : null,
                helperMaxLines: 3,
                counterText: '',
              ),
              validator: (v) => validName(v ?? '') ? null : S.accountNameShort,
            ),
            const SizedBox(height: 16),
            if (kind == SignInKind.recover) ...[
              TextFormField(
                controller: _code,
                autocorrect: false,
                enableSuggestions: false,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: S.recoveryCode,
                  helperText: S.recoveryCodeHelp,
                  helperMaxLines: 3,
                ),
                validator: (v) =>
                    validCode(v ?? '') ? null : S.recoveryCodeHelp,
              ),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _password,
              obscureText: !_show,
              autocorrect: false,
              enableSuggestions: false,
              autofillHints: [
                isNew ? AutofillHints.newPassword : AutofillHints.password,
              ],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _go(),
              decoration: InputDecoration(
                labelText: kind == SignInKind.recover
                    ? S.newPassword
                    : S.password,
                helperText: isNew ? S.passwordShort : null,
                helperMaxLines: 3,
                suffixIcon: IconButton(
                  tooltip: S.showPassword,
                  isSelected: _show,
                  icon: const Icon(Icons.visibility_outlined),
                  selectedIcon: const Icon(Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
              validator: (v) =>
                  (v ?? '').length >= minPassword ? null : S.passwordShort,
            ),
            const SizedBox(height: 16),
            if (_problem.isNotEmpty) ...[
              Semantics(
                liveRegion: true,
                child: Text(
                  _problem,
                  style: text.bodyLarge?.copyWith(color: error),
                ),
              ),
              const SizedBox(height: 16),
            ],
            MainButton(
              label: title,
              icon: Icons.login,
              onPressed: _busy ? null : _go,
            ),
            if (kind == SignInKind.signIn) ...[
              const SizedBox(height: 8),
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: _busy ? null : widget.onForgot,
                child: Text(S.forgotPassword),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
