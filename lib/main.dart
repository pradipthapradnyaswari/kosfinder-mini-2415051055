import 'package:flutter/material.dart';

void main() {
  runApp(const KosFinderApp());
}

class KosFinderApp extends StatelessWidget {
  const KosFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KosFinder Mini',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const KosFinderHomePage(),
    );
  }
}

class KosFinderHomePage extends StatefulWidget {
  const KosFinderHomePage({super.key});

  @override
  State<KosFinderHomePage> createState() => _KosFinderHomePageState();
}

class _KosFinderHomePageState extends State<KosFinderHomePage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<String> _favoriteKosNames = <String>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Kos> get _filteredKos {
    final query = _searchQuery.trim().toLowerCase();
    return contohKos
        .where((kos) => kos.nama.toLowerCase().contains(query))
        .toList();
  }

  void _toggleFavorite(Kos kos) {
    setState(() {
      if (!_favoriteKosNames.add(kos.nama)) {
        _favoriteKosNames.remove(kos.nama);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredKos = _filteredKos;

    return Scaffold(
      appBar: AppBar(title: const Text('KosFinder Mini')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari nama kos',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Hapus pencarian',
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: filteredKos.isEmpty
                ? const Center(
                    child: Text('Kos tidak ditemukan'),
                  )
                : ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      for (final kos in filteredKos)
                        KosCard(
                          kos: kos,
                          isFavorite: _favoriteKosNames.contains(kos.nama),
                          onFavoritePressed: () => _toggleFavorite(kos),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class KosCard extends StatelessWidget {
  const KosCard({
    super.key,
    required this.kos,
    required this.isFavorite,
    required this.onFavoritePressed,
  });

  final Kos kos;
  final bool isFavorite;
  final VoidCallback onFavoritePressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(kos.nama),
        subtitle: Text('${kos.lokasi}\n${kos.hargaPerBulan} / bulan'),
        trailing: Semantics(
          key: ValueKey('favorite-state-${kos.nama}'),
          toggled: isFavorite,
          child: IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Tambahkan ke favorit',
            onPressed: onFavoritePressed,
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : null,
            ),
          ),
        ),
      ),
    );
  }
}

class Kos {
  const Kos({
    required this.nama,
    required this.lokasi,
    required this.hargaPerBulan,
  });

  final String nama;
  final String lokasi;
  final String hargaPerBulan;
}

const contohKos = <Kos>[
  Kos(
    nama: 'Kos Melati',
    lokasi: 'Kebayoran Baru, Jakarta Selatan',
    hargaPerBulan: 'Rp1.200.000',
  ),
  Kos(
    nama: 'Kos Cempaka',
    lokasi: 'Coblong, Bandung',
    hargaPerBulan: 'Rp850.000',
  ),
  Kos(
    nama: 'Kos Anggrek',
    lokasi: 'Depok, Jawa Barat',
    hargaPerBulan: 'Rp950.000',
  ),
  Kos(
    nama: 'Kos Kenanga',
    lokasi: 'Sleman, Yogyakarta',
    hargaPerBulan: 'Rp700.000',
  ),
  Kos(
    nama: 'Kos Dahlia',
    lokasi: 'Sukolilo, Surabaya',
    hargaPerBulan: 'Rp1.000.000',
  ),
  Kos(
    nama: 'Kos Mawar',
    lokasi: 'Tembalang, Semarang',
    hargaPerBulan: 'Rp750.000',
  ),
];
