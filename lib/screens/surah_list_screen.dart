import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'surah_detail_screen.dart';
import 'about_screen.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  List allSurah = [];
  List filteredSurah = [];

  bool isSearching = false;
  final TextEditingController searchController = TextEditingController();

  Future<void> fetchSurah() async {
    final response =
        await http.get(Uri.parse('https://equran.id/api/v2/surat'));
    final data = json.decode(response.body);

    setState(() {
      allSurah = data['data'];
      filteredSurah = allSurah;
    });
  }

  void searchSurah(String query) {
    final q = query.toLowerCase();

    setState(() {
      filteredSurah = allSurah.where((surah) {
        return surah['namaLatin'].toLowerCase().contains(q) ||
            surah['tempatTurun'].toLowerCase().contains(q) ||
            surah['nomor'].toString().contains(q);
      }).toList();
    });
  }

  @override
  void initState() {
    super.initState();
    fetchSurah();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: isSearching
            ? TextField(
                controller: searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Cari nomor, nama, atau tempat turun...',
                  border: InputBorder.none,
                ),
                onChanged: searchSurah,
              )
            : const Text('Daftar Surat'),
        leading: IconButton(
          icon: Icon(isSearching ? Icons.close : Icons.search),
          onPressed: () {
            setState(() {
              isSearching = !isSearching;
              searchController.clear();
              filteredSurah = allSurah;
            });
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AboutScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: filteredSurah.isEmpty
          ? const Center(child: Text('Surat tidak ditemukan'))
          : ListView.builder(
              itemCount: filteredSurah.length,
              itemBuilder: (context, index) {
                final surah = filteredSurah[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(surah['nomor'].toString()),
                    ),
                    title: Text(
                      surah['namaLatin'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                        '${surah['tempatTurun']} • ${surah['jumlahAyat']} Ayat'),
                    trailing: Text(
                      surah['nama'],
                      style: const TextStyle(fontSize: 18),
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SurahDetailScreen(
                            nomor: surah['nomor'],
                            nama: surah['namaLatin'],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}
