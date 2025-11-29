import 'package:flutter/material.dart';

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  int _currentStep = 0;

  // KITA PECAH KUNCINYA BIAR GAK SALAH CEK
  final _formKeyDataPribadi = GlobalKey<FormState>(); // Khusus Langkah 1
  final _formKeyDataAkademik = GlobalKey<FormState>(); // Khusus Langkah 2

  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _hpController = TextEditingController();

  String? _selectedJurusan;
  final List<String> _jurusanList = [
    'Sistem Informasi',
    'Teknik Informatika',
    'Ilmu Komputer',
    'Manajemen Informatika'
  ];

  double _semester = 1;

  Map<String, bool> _hobi = {
    'Koding': false,
    'Olahraga': false,
    'Musik': false,
    'Traveling': false,
  };

  bool _isAgreed = false;

  // --- LOGIC TOMBOL LANJUT YANG SUDAH DIPERBAIKI ---
  void _onStepContinue() {
    if (_currentStep == 0) {
      // Cuma cek validasi Langkah 1 (Data Pribadi)
      if (_formKeyDataPribadi.currentState!.validate()) {
        setState(() => _currentStep += 1);
      }
    } else if (_currentStep == 1) {
      // Cuma cek validasi Langkah 2 (Data Akademik)
      if (_formKeyDataAkademik.currentState!.validate()) {
        setState(() => _currentStep += 1);
      }
    } else {
      // Langkah Terakhir (Submit)
      _submitForm();
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      setState(() => _currentStep -= 1);
    }
  }

  void _submitForm() {
    if (!_isAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Wajib setuju syarat & ketentuan!'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    List<String> hobiTerpilih = _hobi.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Data Berhasil Disimpan!'),
        content: SingleChildScrollView(
          child: ListBody(
            children: [
              Text('Nama: ${_namaController.text}'),
              Text('Email: ${_emailController.text}'),
              Text('Jurusan: $_selectedJurusan'),
              Text('Semester: ${_semester.round()}'),
              Text('Hobi: ${hobiTerpilih.isEmpty ? "-" : hobiTerpilih.join(", ")}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Validasi Mahasiswa'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      // Form utamanya kita hapus dari sini, kita masukin per langkah aja
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: _onStepContinue,
        onStepCancel: _onStepCancel,
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                  child: Text(_currentStep == 2 ? 'SUBMIT' : 'LANJUT'),
                ),
                const SizedBox(width: 10),
                if (_currentStep > 0)
                  OutlinedButton(
                    onPressed: details.onStepCancel,
                    child: const Text('KEMBALI'),
                  ),
              ],
            ),
          );
        },
        steps: [
          // --- LANGKAH 1 (DIBUNGKUS FORM KUNCI 1) ---
          Step(
            title: const Text('Data Pribadi'),
            isActive: _currentStep >= 0,
            content: Form(
              key: _formKeyDataPribadi, // Ini kuncinya!
              child: Column(
                children: [
                  TextFormField(
                    controller: _namaController,
                    decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder()),
                    validator: (value) => value == null || value.isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _emailController,
                    decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Email wajib diisi';
                      if (!value.contains('@')) return 'Format email salah';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  TextFormField(
                    controller: _hpController,
                    decoration: const InputDecoration(labelText: 'Nomor HP', border: OutlineInputBorder()),
                    keyboardType: TextInputType.phone,
                    validator: (value) => value == null || value.isEmpty ? 'Nomor HP wajib diisi' : null,
                  ),
                ],
              ),
            ),
          ),

          // --- LANGKAH 2 (DIBUNGKUS FORM KUNCI 2) ---
          Step(
            title: const Text('Data Akademik'),
            isActive: _currentStep >= 1,
            content: Form(
              key: _formKeyDataAkademik, // Ini kuncinya!
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(labelText: 'Jurusan', border: OutlineInputBorder()),
                    value: _selectedJurusan,
                    items: _jurusanList.map((jurusan) {
                      return DropdownMenuItem(value: jurusan, child: Text(jurusan));
                    }).toList(),
                    onChanged: (val) => setState(() => _selectedJurusan = val),
                    validator: (val) => val == null ? 'Pilih jurusan dulu' : null,
                  ),
                  const SizedBox(height: 20),
                  const Text('Semester Saat Ini:'),
                  Slider(
                    value: _semester,
                    min: 1,
                    max: 8,
                    divisions: 7,
                    label: _semester.round().toString(),
                    activeColor: Colors.teal,
                    onChanged: (val) => setState(() => _semester = val),
                  ),
                  Center(child: Text('Semester: ${_semester.round()}', style: const TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),
          ),

          // --- LANGKAH 3 (GAK PERLU VALIDASI FORM) ---
          Step(
            title: const Text('Lain-lain'),
            isActive: _currentStep >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Hobi:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ..._hobi.keys.map((String key) {
                  return CheckboxListTile(
                    title: Text(key),
                    value: _hobi[key],
                    onChanged: (bool? val) {
                      setState(() {
                        _hobi[key] = val!;
                      });
                    },
                  );
                }).toList(),
                const Divider(),
                SwitchListTile(
                  title: const Text('Saya menyetujui syarat dan ketentuan yang berlaku'),
                  value: _isAgreed,
                  onChanged: (val) => setState(() => _isAgreed = val),
                ),
                if (!_isAgreed)
                  const Text('* Wajib disetujui untuk lanjut', style: TextStyle(color: Colors.red, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}