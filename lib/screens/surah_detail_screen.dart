import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';

class SurahDetailScreen extends StatefulWidget {
  final int nomor;
  final String nama;

  const SurahDetailScreen({
    super.key,
    required this.nomor,
    required this.nama,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  final AudioPlayer player = AudioPlayer();

  Map surah = {};
  String selectedQori = '05';

  final Map<String, String> qoriList = {
    '01': 'Abdullah Al-Juhany',
    '02': 'Abdurrahman As-Sudais',
    '03': 'Ibrahim Al-Dossari',
    '04': 'Misyari Rasyid',
    '05': 'Maher Al-Muaiqly',
    '06': 'Saad Al-Ghamidi',
  };

  // ✅ FIX UTAMA ADA DI SINI
  void playAudio() async {
    final url = surah['audioFull'][selectedQori];
    if (url == null) return;

    await player.stop();
    await player.play(UrlSource(url)); // 🔥 WAJIB
  }

  Future<void> fetchDetail() async {
    final response = await http.get(
      Uri.parse('https://equran.id/api/v2/surat/${widget.nomor}'),
    );
    final data = json.decode(response.body);
    setState(() {
      surah = data['data'];
    });
  }

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  String cleanHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.nama)),
      body: surah.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // 🔊 AUDIO CARD
                Card(
                  margin: const EdgeInsets.all(12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Qori',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField(
                          value: selectedQori,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                          ),
                          items: qoriList.entries.map((e) {
                            return DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedQori = val!;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: playAudio,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Putar Audio'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 📜 SCROLL AREA
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      // DESKRIPSI
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Deskripsi Surat',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                cleanHtml(surah['deskripsi'] ?? ''),
                                textAlign: TextAlign.justify,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // AYAT
                      ...List.generate(surah['ayat'].length, (index) {
                        final ayat = surah['ayat'][index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  ayat['teksArab'],
                                  textAlign: TextAlign.right,
                                  style: const TextStyle(
                                    fontSize: 26,
                                    height: 1.8,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    ayat['teksLatin'],
                                    style: const TextStyle(
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(ayat['teksIndonesia']),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
