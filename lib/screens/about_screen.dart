import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // 👤 PROFILE ICON
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.green.shade100,
              child: const Icon(
                Icons.person,
                size: 60,
                color: Colors.green,
              ),
            ),
            const SizedBox(height: 20),

            // 📄 INFO CARD
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: const [
                    _InfoRow(
                      label: 'Nama Developer',
                      value: 'Hadrian Noor',
                    ),
                    _InfoRow(
                      label: 'NPM',
                      value: '2310020027',
                    ),
                    _InfoRow(
                      label: 'Kelas',
                      value: '5A BJM',
                    ),
                    _InfoRow(
                      label: 'Kontak',
                      value: '+62 852-4536-6647',
                    ),
                    _InfoRow(
                      label: 'Alamat',
                      value: 'Marabahan',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 🔹 WIDGET KECIL BIAR RAPI (TIDAK UBAH LOGIC)
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
