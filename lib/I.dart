import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AccessibilityUXForm(),
    );
  }
}

class AccessibilityUXForm extends StatefulWidget {
  const AccessibilityUXForm({super.key});

  @override
  State<AccessibilityUXForm> createState() => _AccessibilityUXFormState();
}

class _AccessibilityUXFormState extends State<AccessibilityUXForm> {
  final _formKey = GlobalKey<FormState>();

  final FocusNode _emailNode = FocusNode();
  final FocusNode _phoneNode = FocusNode();
  final FocusNode _addressNode = FocusNode();
  final FocusNode _cityNode = FocusNode();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final List<String> _cities = [
    'Jakarta',
    'Bandung',
    'Surabaya',
    'Palembang',
    'Medan',
    'Makassar',
    'Semarang'
  ];

  @override
  void dispose() {
    _emailNode.dispose();
    _phoneNode.dispose();
    _addressNode.dispose();
    _cityNode.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Form berhasil dikirim')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Form UX & Accessibility Demo"),
      ),
      body: AutofillGroup(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                /// EMAIL FIELD
                TextFormField(
                  controller: _emailController,
                  focusNode: _emailNode,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: "Alamat Email",
                    hintText: "contoh: user@gmail.com",
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Email wajib diisi";
                    }
                    if (!value.contains("@")) {
                      return "Format email tidak valid";
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) {
                    FocusScope.of(context).requestFocus(_phoneNode);
                  },
                ),

                const SizedBox(height: 20),

                /// PHONE FIELD
                Semantics(
                  label: "Masukkan nomor telepon tanpa kode negara",
                  child: TextFormField(
                    controller: _phoneController,
                    focusNode: _phoneNode,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(13),
                    ],
                    decoration: const InputDecoration(
                      labelText: "Nomor WhatsApp",
                      hintText: "081234567890",
                      helperText: "Hanya angka",
                      prefixIcon: Icon(Icons.phone),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Nomor telepon wajib diisi";
                      }
                      if (value.length < 10) {
                        return "Nomor terlalu pendek";
                      }
                      return null;
                    },
                    onFieldSubmitted: (_) {
                      FocusScope.of(context).requestFocus(_addressNode);
                    },
                  ),
                ),

                const SizedBox(height: 20),

                /// ADDRESS MULTILINE FIELD
                TextFormField(
                  focusNode: _addressNode,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.next,
                  maxLines: 3,
                  autofillHints: const [AutofillHints.fullStreetAddress],
                  decoration: const InputDecoration(
                    labelText: "Alamat",
                    hintText: "Masukkan alamat lengkap",
                    prefixIcon: Icon(Icons.home),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Alamat wajib diisi";
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) {
                    FocusScope.of(context).requestFocus(_cityNode);
                  },
                ),

                const SizedBox(height: 20),

                /// AUTOCOMPLETE FIELD
                Autocomplete<String>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    if (textEditingValue.text == '') {
                      return const Iterable<String>.empty();
                    }
                    return _cities.where((city) => city
                        .toLowerCase()
                        .contains(textEditingValue.text.toLowerCase()));
                  },
                  fieldViewBuilder:
                      (context, controller, focusNode, onEditingComplete) {
                    return TextFormField(
                      controller: controller,
                      focusNode: _cityNode,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: "Kota",
                        hintText: "Mulai ketik nama kota",
                        prefixIcon: Icon(Icons.location_city),
                        border: OutlineInputBorder(),
                      ),
                      onFieldSubmitted: (_) => _submitForm(),
                    );
                  },
                  onSelected: (selection) {},
                ),

                const SizedBox(height: 30),

                /// SUBMIT BUTTON (touch target >= 48px)
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _submitForm,
                    child: const Text("Submit Form"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
