import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Simple in-file localization.
/// Di project nyata gunakan package:intl + .arb files dan gen_l10n.
/// Ini cuma biar demo i18n tetap berjalan dalam satu file.
class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _localizedValues = <String, Map<String, String>>{
    'en': {
      'title': 'Form Validation Demo',
      'name': 'Name',
      'email': 'Email',
      'username': 'Username',
      'password': 'Password',
      'agree': 'I agree to terms',
      'submit': 'Submit',
      'reset': 'Reset',
      'checking': 'Checking...',
      'username_taken': 'Username already taken',
      'username_available': 'Username available',
      'field_required': 'This field is required',
      'min_chars': 'Minimum {n} characters',
      'invalid_email': 'Invalid email format',
      'only_numbers': 'Only numeric characters allowed',
      'form_valid_saved': 'Form valid. Saving data...',
      'form_invalid': 'Please fix errors before submit',
    },
    'id': {
      'title': 'Demo Validasi Form',
      'name': 'Nama',
      'email': 'Email',
      'username': 'Username',
      'password': 'Password',
      'agree': 'Saya setuju syarat & ketentuan',
      'submit': 'Kirim',
      'reset': 'Reset',
      'checking': 'Memeriksa...',
      'username_taken': 'Username sudah digunakan',
      'username_available': 'Username tersedia',
      'field_required': 'Field ini wajib diisi',
      'min_chars': 'Minimal {n} karakter',
      'invalid_email': 'Format email tidak valid',
      'only_numbers': 'Hanya angka yang diperbolehkan',
      'form_valid_saved': 'Form valid. Menyimpan data...',
      'form_invalid': 'Perbaiki error sebelum mengirim',
    },
  };

  String t(String key, {Map<String, String>? params}) {
    final map =
        _localizedValues[locale.languageCode] ?? _localizedValues['en']!;
    String res = map[key] ?? key;
    params?.forEach((k, v) {
      res = res.replaceAll('{$k}', v);
    });
    return res;
  }
}

class AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const AppLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => ['en', 'id'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

/// Reusable validators
class AppValidators {
  static String? required(String? value, {String? fieldName, String? message}) {
    if (value == null || value.trim().isEmpty) {
      return message ??
          (fieldName != null ? '$fieldName wajib diisi' : 'Field wajib diisi');
    }
    return null;
  }

  static String? minLength(String? value, int min, {String? message}) {
    if (value != null && value.length < min) {
      return message ?? 'Minimal $min karakter';
    }
    return null;
  }

  static String? maxLength(String? value, int max, {String? message}) {
    if (value != null && value.length > max) {
      return message ?? 'Maksimal $max karakter';
    }
    return null;
  }

  static String? email(String? value, {String? message}) {
    if (value == null || value.isEmpty) return message ?? 'Email wajib diisi';
    final emailRegex = RegExp(r'^[\w\-\.+]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value))
      return message ?? 'Format email tidak valid';
    return null;
  }

  static String? numeric(String? value, {String? message}) {
    if (value == null || value.isEmpty) return null;
    final numRegex = RegExp(r'^\d+$');
    if (!numRegex.hasMatch(value))
      return message ?? 'Hanya angka yang diperbolehkan';
    return null;
  }

  static String? pattern(String? value, RegExp pattern, {String? message}) {
    if (value == null || value.isEmpty) return null;
    if (!pattern.hasMatch(value)) return message ?? 'Format tidak sesuai';
    return null;
  }
}

/// Simulated server check for username availability.
/// In real app this calls your API.
Future<bool> fakeCheckUsernameAvailable(String username) async {
  await Future.delayed(const Duration(milliseconds: 700));
  // Simulate taken list
  final taken = <String>{'john', 'admin', 'user', 'alice'};
  return !taken.contains(username.toLowerCase());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Form Validation Demo',
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        // In production you may also add GlobalMaterialLocalizations etc.
      ],
      supportedLocales: const [Locale('en'), Locale('id')],
      localeResolutionCallback: (locale, supported) {
        if (locale == null) return const Locale('id');
        return supported.firstWhere(
            (l) => l.languageCode == locale.languageCode,
            orElse: () => const Locale('id'));
      },
      home: const FormDemoPage(),
    );
  }
}

class FormDemoPage extends StatefulWidget {
  const FormDemoPage({super.key});

  @override
  State<FormDemoPage> createState() => _FormDemoPageState();
}

class _FormDemoPageState extends State<FormDemoPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _usernameCtrl = TextEditingController();
  // Password using onChanged
  String _password = '';

  // Async username state
  Timer? _usernameDebounce;
  bool _isCheckingUsername = false;
  String? _usernameAsyncError;
  String? _usernameAsyncInfo;

  // Autovalidate mode (UX validation)
  AutovalidateMode _autoValidateMode = AutovalidateMode.onUserInteraction;

  // Checkbox as FormField state will be handled by FormField itself,
  // but we keep a local copy to decide canSubmit()
  bool _agreed = false;

  @override
  void initState() {
    super.initState();

    // Example: prefill for demo
    _nameCtrl.text = '';
    _emailCtrl.text = '';
    _usernameCtrl.text = '';

    // Listen to username controller changes to run debounce logic
    _usernameCtrl.addListener(_onUsernameChanged);
  }

  void _onUsernameChanged() {
    final v = _usernameCtrl.text.trim();

    // reset previous info/error
    setState(() {
      _usernameAsyncInfo = null;
      _usernameAsyncError = null;
    });

    // cancel previous debounce
    if (_usernameDebounce?.isActive ?? false) _usernameDebounce!.cancel();

    if (v.isEmpty) {
      // nothing to check
      return;
    }

    // start new debounce
    _usernameDebounce = Timer(const Duration(milliseconds: 500), () async {
      setState(() {
        _isCheckingUsername = true;
        _usernameAsyncInfo = null;
        _usernameAsyncError = null;
      });

      final available = await fakeCheckUsernameAvailable(v);

      setState(() {
        _isCheckingUsername = false;
        if (available) {
          _usernameAsyncInfo =
              AppLocalizations.of(context).t('username_available');
          _usernameAsyncError = null;
        } else {
          _usernameAsyncError =
              AppLocalizations.of(context).t('username_taken');
          _usernameAsyncInfo = null;
        }
      });
    });
  }

  bool _canSubmit() {
    // Basic sync validators (without calling Form.validate) so we can enable/disable submit button reactively.
    final nameErr = AppValidators.required(_nameCtrl.text);
    final emailErr = AppValidators.email(_emailCtrl.text);
    final passwordErr = AppValidators.minLength(_password, 6);
    final usernameErr = AppValidators.required(_usernameCtrl.text);

    final basicOk = nameErr == null &&
        emailErr == null &&
        passwordErr == null &&
        usernameErr == null &&
        _agreed;
    final asyncOk = !_isCheckingUsername && (_usernameAsyncError == null);
    return basicOk && asyncOk;
  }

  void _onSubmit() {
    final loc = AppLocalizations.of(context);
    // Trigger full form validation
    final valid = _formKey.currentState?.validate() ?? false;

    // Also ensure async username passed and not currently checking
    if (!valid || _isCheckingUsername || _usernameAsyncError != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(loc.t('form_invalid'))));
      setState(() {
        // When submit pressed, show errors for fields not yet touched
        _autoValidateMode = AutovalidateMode.always;
      });
      return;
    }

    // Save FormField states
    _formKey.currentState!.save();

    // Simulate save
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(loc.t('form_valid_saved'))));
    debugPrint(
        'Saved values: name=${_nameCtrl.text}, email=${_emailCtrl.text}, username=${_usernameCtrl.text}, password=$_password, agreed=$_agreed');
  }

  @override
  void dispose() {
    _usernameDebounce?.cancel();
    _usernameCtrl.removeListener(_onUsernameChanged);
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _usernameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final canSubmit = _canSubmit();

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.t('title')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Switch autovalidate mode so user can test UX choices
              Row(
                children: [
                  const Text('Autovalidate mode:'),
                  const SizedBox(width: 8),
                  DropdownButton<AutovalidateMode>(
                    value: _autoValidateMode,
                    items: const [
                      DropdownMenuItem(
                          value: AutovalidateMode.disabled,
                          child: Text('disabled')),
                      DropdownMenuItem(
                          value: AutovalidateMode.onUserInteraction,
                          child: Text('onUserInteraction')),
                      DropdownMenuItem(
                          value: AutovalidateMode.always,
                          child: Text('always')),
                    ],
                    onChanged: (v) {
                      if (v == null) return;
                      setState(() {
                        _autoValidateMode = v;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Expanded(
                child: SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autoValidateMode,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name - using TextEditingController
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(labelText: loc.t('name')),
                          textInputAction: TextInputAction.next,
                          validator: (v) => AppValidators.required(v,
                              fieldName: loc.t('name')),
                        ),
                        const SizedBox(height: 12),

                        // Email - using AppValidators.email
                        TextFormField(
                          controller: _emailCtrl,
                          decoration:
                              InputDecoration(labelText: loc.t('email')),
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (v) => AppValidators.email(v,
                              message: loc.t('invalid_email')),
                        ),
                        const SizedBox(height: 12),

                        // Username - async check with debounce + show loading indicator
                        TextFormField(
                          controller: _usernameCtrl,
                          decoration: InputDecoration(
                            labelText: loc.t('username'),
                            suffix: _isCheckingUsername
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                        const SizedBox(
                                            width: 8,
                                            height: 8,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2)),
                                        const SizedBox(width: 8),
                                        Text(loc.t('checking'),
                                            style:
                                                const TextStyle(fontSize: 12)),
                                      ])
                                : _usernameAsyncInfo != null
                                    ? const Icon(Icons.check,
                                        color: Colors.green)
                                    : _usernameAsyncError != null
                                        ? const Icon(Icons.close,
                                            color: Colors.red)
                                        : null,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            // Sync checks
                            final req = AppValidators.required(v,
                                fieldName: loc.t('username'));
                            if (req != null) return req;
                            // we return null here because async result handled separately
                            if (_usernameAsyncError != null)
                              return _usernameAsyncError;
                            return null;
                          },
                        ),
                        // Show async specific message under field if needed
                        if (_usernameAsyncError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, left: 12),
                            child: Text(_usernameAsyncError!,
                                style: const TextStyle(color: Colors.red)),
                          )
                        else if (_usernameAsyncInfo != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 6, left: 12),
                            child: Text(_usernameAsyncInfo!,
                                style: const TextStyle(color: Colors.green)),
                          ),
                        const SizedBox(height: 12),

                        // Password - using onChanged (no controller)
                        TextFormField(
                          obscureText: true,
                          decoration:
                              InputDecoration(labelText: loc.t('password')),
                          onChanged: (v) => setState(() => _password = v),
                          validator: (v) => AppValidators.minLength(v, 6,
                              message:
                                  loc.t('min_chars').replaceAll('{n}', '6')),
                        ),
                        const SizedBox(height: 12),

                        // Custom FormField example: Checkbox that participates in validate/save
                        FormField<bool>(
                          initialValue: _agreed,
                          validator: (val) {
                            if (val != true) return loc.t('field_required');
                            return null;
                          },
                          onSaved: (val) => _agreed = val ?? false,
                          builder: (state) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(loc.t('agree')),
                                  value: state.value,
                                  onChanged: (v) {
                                    state.didChange(v);
                                    setState(() {
                                      _agreed = v ?? false;
                                    });
                                  },
                                ),
                                if (state.hasError)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 16),
                                    child: Text(state.errorText!,
                                        style:
                                            const TextStyle(color: Colors.red)),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 18),

                        // Buttons
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: canSubmit ? _onSubmit : null,
                                child: Text(loc.t('submit')),
                              ),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: () {
                                // reset all fields
                                _formKey.currentState?.reset();
                                _nameCtrl.clear();
                                _emailCtrl.clear();
                                _usernameCtrl.clear();
                                _password = '';
                                _usernameAsyncError = null;
                                _usernameAsyncInfo = null;
                                _agreed = false;
                                setState(() {});
                              },
                              child: Text(loc.t('reset')),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Small cheat sheet / notes for developer
                        Card(
                          color: Colors.grey.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Notes',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                const Text(
                                    '- Use AppValidators functions to keep validation logic reusable.'),
                                const Text(
                                    '- For async validation, perform checks in onChanged + debounce, and surface result separately.'),
                                const Text(
                                    '- AutovalidateMode controls when error messages appear.'),
                                const Text(
                                    '- Disable submit button until both sync and async checks pass.'),
                                const SizedBox(height: 6),
                                const Text('Internationalization:'),
                                const Text(
                                    '- In production, use package:intl and ARB files.'),
                                const Text(
                                    '- ARB flow: create app_en.arb & app_id.arb, then run flutter gen-l10n.'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 80),
                      ],
                    ),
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
