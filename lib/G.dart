import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

/// Simple in-app storage untuk demo "state management" tanpa paket eksternal.
/// Menyimpan nilai form sehingga ketika kita pindah halaman dan kembali,
/// isian tidak hilang.
class FormStateStorage {
  FormStateStorage._privateConstructor();
  static final FormStateStorage _instance =
      FormStateStorage._privateConstructor();
  factory FormStateStorage() => _instance;

  String name = '';
  String email = '';
  String password = '';
  bool agreed = false;
  String search = '';

  void clear() {
    name = '';
    email = '';
    password = '';
    agreed = false;
    search = '';
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Aktifkan restorationScopeId agar RestorableTextEditingController bekerja
    return MaterialApp(
      restorationScopeId: 'root',
      title: 'Form Demo - Flutter 3.27.4',
      theme: ThemeData(primarySwatch: Colors.blue),
      routes: {
        '/': (context) => const HomePage(),
        '/preview': (context) => const PreviewPage(),
      },
    );
  }
}

/// HomePage memperlihatkan form lengkap.
/// State memakai RestorationMixin untuk menunjukkan RestorableTextEditingController.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with RestorationMixin {
  // GlobalKey untuk validasi massal
  final _formKey = GlobalKey<FormState>();

  // Controller untuk field "name" - contoh TextEditingController (harus di-dispose)
  final TextEditingController _nameController = TextEditingController();

  // Restorable controller untuk field "email" - ini otomatis restore bila app dibunuh
  final RestorableTextEditingController _restorableEmailController =
      RestorableTextEditingController();

  // password: contoh menggunakan onChanged (tidak perlu controller)
  String _password = '';

  // Fokus: contoh FocusNode untuk berpindah fokus dengan keyboard action
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();

  // Custom FormField value
  bool _agreed = false;

  // Contoh: search field menggunakan onChanged dan langsung update storage
  String _searchQuery = '';

  // Shortcut ke storage
  final FormStateStorage _storage = FormStateStorage();

  @override
  String? get restorationId => 'home_page';

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) {
    // Register restorable controller dengan key unik
    registerForRestoration(_restorableEmailController, 'email_controller');

    // Jika storage sudah ada nilai, isi controller/variabel awal.
    // Note: restorasi OS akan mengisi _restorableEmailController.text secara otomatis
    // jika ada snapshot; jadi prioritasnya: restorasi OS > storage in-app.
    if (_storage.name.isNotEmpty) {
      _nameController.text = _storage.name;
    }
    if (_storage.password.isNotEmpty) {
      _password = _storage.password;
    }
    if (_storage.search.isNotEmpty) {
      _searchQuery = _storage.search;
    }
    _agreed = _storage.agreed;
    // Jika storage.email ada dan restorasi belum mengisi, set ke restorable controller.
    if (_storage.email.isNotEmpty &&
        _restorableEmailController.value.text.isEmpty) {
      _restorableEmailController.value.text = _storage.email;
    }
  }

  @override
  void initState() {
    super.initState();

    // Jika ada nilai di storage saat pertama kali, isi controller/variabel.
    // (restoreState juga menangani ini pada beberapa kasus; ini untuk safety)
    _nameController.text = _storage.name;
    _password = _storage.password;
    _agreed = _storage.agreed;
    _searchQuery = _storage.search;
    if (_storage.email.isNotEmpty) {
      // jika restorable belum di-restore, set nanti di restoreState, tapi untuk safety:
      _restorableEmailController.value.text = _storage.email;
    }
  }

  @override
  void dispose() {
    // Dispose semua yang perlu di-dispose.
    _nameController.dispose();
    // RestorableTextEditingController tidak perlu dipanggil dispose langsung;
    // unregistering happens automatically by RestorationMixin, but calling dispose is fine.
    _restorableEmailController.dispose();

    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  // Fungsi untuk simpan ke storage (simulasi state management)
  void _saveToStorage() {
    _storage.name = _nameController.text;
    _storage.email = _restorableEmailController.value.text;
    _storage.password = _password;
    _storage.agreed = _agreed;
    _storage.search = _searchQuery;
  }

  void _onSubmit() {
    final valid = _formKey.currentState!.validate();
    setState(() {}); // untuk menampilkan error text pada custom FormField
    if (valid) {
      _formKey.currentState!.save();
      _saveToStorage();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form valid. Menyimpan data...')),
      );
      // lakukan logika simpan di sini (API atau local db)
      debugPrint(
          'Saved: name=${_nameController.text}, email=${_restorableEmailController.value.text}, password=$_password, agreed=$_agreed');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Periksa input, ada yang belum benar.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Demo (single file)'),
        actions: [
          IconButton(
            tooltip: 'Preview stored values',
            icon: const Icon(Icons.preview),
            onPressed: () {
              _saveToStorage();
              Navigator.pushNamed(context, '/preview');
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // TextEditingController example dengan tombol clear
                TextFormField(
                  controller: _nameController,
                  focusNode: _nameFocus,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Nama (Controller)',
                    hintText:
                        'Gunakan controller kalau perlu clear/ubah programatik',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _nameController.clear();
                        // contoh manipulasi programatik: pindah fokus ke email
                        FocusScope.of(context).requestFocus(_emailFocus);
                        // update storage juga
                        _storage.name = '';
                        setState(() {});
                      },
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Nama tidak boleh kosong';
                    }
                    if (val.trim().length < 3) {
                      return 'Nama minimal 3 karakter';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_emailFocus),
                ),
                const SizedBox(height: 16),

                // RestorableTextEditingController example untuk email
                // Kita ambil controller melalui _restorableEmailController.value
                TextFormField(
                  controller: _restorableEmailController.value,
                  focusNode: _emailFocus,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Email (Restorable)',
                    hintText: 'Contoh RestorableTextEditingController',
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty)
                      return 'Email tidak boleh kosong';
                    if (!val.contains('@') || !val.contains('.'))
                      return 'Format email tidak valid';
                    return null;
                  },
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_passwordFocus),
                ),
                const SizedBox(height: 16),

                // Password menggunakan onChanged tidak perlu controller
                TextFormField(
                  focusNode: _passwordFocus,
                  initialValue: _password,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password (onChanged)',
                    hintText: 'Gunakan onChanged untuk validasi real-time',
                  ),
                  validator: (val) {
                    if (val == null || val.isEmpty)
                      return 'Password tidak boleh kosong';
                    if (val.length < 6) return 'Password minimal 6 karakter';
                    return null;
                  },
                  onChanged: (val) {
                    // disini kita hanya menyimpan ke variabel dan storage secara realtime
                    _password = val;
                    _storage.password =
                        val; // contoh menyimpan ke state management sederhana
                    setState(() {}); // update tombol/indikator bila perlu
                  },
                ),
                const SizedBox(height: 16),

                // Custom FormField: CheckboxListTile yang bisa divalidasi oleh Form
                FormField<bool>(
                  initialValue: _agreed,
                  validator: (val) {
                    if (val != true)
                      return 'Anda harus setuju syarat & ketentuan';
                    return null;
                  },
                  builder: (state) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CheckboxListTile(
                          title: const Text(
                              'Saya setuju syarat & ketentuan (Custom FormField)'),
                          value: state.value,
                          onChanged: (checked) {
                            state.didChange(checked);
                            _agreed = checked ?? false;
                            _storage.agreed = _agreed;
                          },
                          controlAffinity: ListTileControlAffinity.leading,
                        ),
                        if (state.hasError)
                          Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: Text(state.errorText ?? '',
                                style: const TextStyle(color: Colors.red)),
                          ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),

                // Search field: contoh onChanged untuk real-time feature (tidak butuh controller)
                TextFormField(
                  initialValue: _searchQuery,
                  decoration: const InputDecoration(
                    labelText: 'Search (onChanged, real-time)',
                    hintText:
                        'Contoh: pakai onChanged untuk search/suggestions',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (val) {
                    _searchQuery = val;
                    _storage.search = val;
                    setState(() {});
                  },
                ),
                if (_searchQuery.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Hasil sementara untuk: "$_searchQuery"'),
                  ),
                ],
                const SizedBox(height: 24),

                // Tombol aksi: Validasi massal dan navigasi
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _onSubmit,
                        child: const Text('Submit (validate semua)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          // Simpan state dan buka preview page
                          _saveToStorage();
                          Navigator.pushNamed(context, '/preview');
                        },
                        child: const Text('Simpan & Preview'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Info singkat tentang controllers/focus
                Card(
                  margin: const EdgeInsets.only(top: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Catatan singkat:',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        const Text(
                            '- TextEditingController: gunakan bila perlu manipulasi programatik (clear, set value, cursor).'),
                        const Text(
                            '- onChanged: ringan untuk validasi real-time atau search.'),
                        const Text(
                            '- FocusNode: atur fokus saat user menekan next/enter.'),
                        const Text(
                            '- FormField custom: bungkus widget non-teks agar ikut divalidasi oleh Form.'),
                        const Text(
                            '- RestorationMixin + RestorableTextEditingController: bantu restore saat app dibunuh oleh sistem.'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Tombol untuk reset storage (demo)
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: () {
                    _storage.clear();
                    _nameController.clear();
                    _restorableEmailController.value.clear();
                    _password = '';
                    _agreed = false;
                    _searchQuery = '';
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Storage direset.')));
                  },
                  icon: const Icon(Icons.delete),
                  label: const Text('Reset semua data (storage)'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Halaman preview untuk menampilkan nilai yang tersimpan di FormStateStorage.
class PreviewPage extends StatelessWidget {
  const PreviewPage({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = FormStateStorage();

    return Scaffold(
      appBar: AppBar(title: const Text('Preview Stored Values')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InfoRow(label: 'Nama', value: storage.name),
            InfoRow(label: 'Email', value: storage.email),
            InfoRow(
                label: 'Password',
                value: storage.password.isNotEmpty ? '●●●●●●' : ''),
            InfoRow(
                label: 'Setuju Syarat', value: storage.agreed ? 'Ya' : 'Tidak'),
            InfoRow(label: 'Search terakhir', value: storage.search),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                // Kembali ke home untuk melihat form terisi otomatis
                Navigator.pop(context);
              },
              child: const Text('Kembali ke Form'),
            ),
          ],
        ),
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const InfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
              width: 140,
              child: Text('$label:',
                  style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
