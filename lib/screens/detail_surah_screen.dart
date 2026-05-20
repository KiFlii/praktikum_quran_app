import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:audioplayers/audioplayers.dart'; // Import package audio
import '../providers/providers.dart';

// UBAH: Menjadi StatefulWidget agar bisa mengatur status audio
class DetailSurahScreen extends StatefulWidget {
  final int surahNumber;

  const DetailSurahScreen({super.key, required this.surahNumber});

  @override
  State<DetailSurahScreen> createState() => _DetailSurahScreenState();
}

class _DetailSurahScreenState extends State<DetailSurahScreen> {
  // Inisialisasi Audio Player
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Variabel untuk melacak URL audio mana yang sedang diputar
  String? _playingUrl;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    // Fetch data surah
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<SurahProvider>(
        context,
        listen: false,
      ).fetchSurahDetail(widget.surahNumber);
    });

    // Dengarkan perubahan status audio (Play/Pause/Stop)
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
    });

    // Kembalikan status jika audio selesai diputar
    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _playingUrl = null;
        });
      }
    });
  }

  @override
  void dispose() {
    // PENTING: Hentikan dan bersihkan pemutar audio saat keluar dari halaman
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  // Fungsi utama untuk Play/Pause
  Future<void> _toggleAudio(String url) async {
    try {
      if (_playingUrl == url && _isPlaying) {
        await _audioPlayer.pause();
      } else if (_playingUrl == url && !_isPlaying) {
        await _audioPlayer.resume();
      } else {
        await _audioPlayer.stop(); // Hentikan audio sebelumnya jika ada
        setState(() {
          _playingUrl = url;
        });
        await _audioPlayer.play(UrlSource(url)); // Putar audio baru
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memutar audio: $e')),
        );
      }
    }
  }

  // Fungsi pembantu untuk mengambil URL audio
  // API e-quran memiliki beberapa pilihan Qari (01, 02, 03, dll)
  // Kita ambil '05' (Misyari Rasyid) sebagai default, atau urutan pertama jika tidak ada
  String _getAudioUrl(Map<String, String> audioMap) {
    if (audioMap.containsKey('05')) {
      return audioMap['05']!;
    } else if (audioMap.isNotEmpty) {
      return audioMap.values.first;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<SurahProvider>(
          builder: (context, provider, child) {
            if (provider.selectedSurah != null) {
              return Text(
                '${provider.selectedSurah!.nomor}. ${provider.selectedSurah!.nama ?? 'Tidak Diketahui'}',
              );
            }
            return const Text('Detail Surah');
          },
        ),
        backgroundColor: Colors.green[800],
        foregroundColor: Colors.white,
      ),
      body: Consumer<SurahProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.selectedSurah == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 64),
                  const SizedBox(height: 16),
                  Text(
                    provider.errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      provider.fetchSurahDetail(widget.surahNumber);
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            );
          }

          if (provider.selectedSurah == null) {
            return const Center(child: Text('Tidak ada data surah'));
          }

          final surah = provider.selectedSurah!;
          final surahAudioUrl = _getAudioUrl(surah.audioFull);

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Surah Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: Colors.green[100],
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Center(
                                  child: Text(
                                    surah.nomor.toString(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.green,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      surah.nama ?? 'Tidak Diketahui',
                                      style: const TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      surah.namaLatin ?? 'Tidak Diketahui',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              _buildInfoChip(
                                surah.jumlahAyat.toString(),
                                'Ayat',
                              ),
                              const SizedBox(width: 8),
                              _buildInfoChip(
                                surah.tempatTurun ?? 'Tidak Diketahui',
                                'Turun',
                              ),
                              const SizedBox(width: 8),
                              _buildInfoChip(
                                surah.arti ?? 'Tidak Diketahui',
                                'Arti',
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // Audio player untuk Surah Full
                          if (surahAudioUrl.isNotEmpty)
                            InkWell(
                              onTap: () => _toggleAudio(surahAudioUrl),
                              child: Row(
                                children: [
                                  Icon(
                                    _playingUrl == surahAudioUrl && _isPlaying
                                        ? Icons.pause_circle_filled
                                        : Icons.play_circle_fill,
                                    color: Colors.green,
                                    size: 36,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _playingUrl == surahAudioUrl && _isPlaying
                                        ? 'Jeda Audio Surah'
                                        : 'Dengarkan Audio Surah',
                                    style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          
                          const SizedBox(height: 16),
                          ExpansionTile(
                            title: const Text(
                              'Deskripsi Surat',
                              style: TextStyle(fontWeight: FontWeight.w500),
                            ),
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Html(
                                  data: surah.deskripsi ?? 'Tidak ada deskripsi',
                                  style: {
                                    "body": Style(
                                      fontSize: FontSize(14),
                                      color: Colors.grey[700],
                                    ),
                                    "i": Style(fontStyle: FontStyle.italic),
                                    "br": Style(margin: Margins.only(top: 8.0)),
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    'Daftar Ayat',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Daftar Ayat
                  ...surah.ayat.map((ayah) {
                    final ayahAudioUrl = _getAudioUrl(ayah.audio);
                    final isThisAyahPlaying = _playingUrl == ayahAudioUrl && _isPlaying;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: isThisAyahPlaying ? Colors.green[50] : Colors.white, // Highlight ayat yang sedang diputar
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Container(
                                  width: 30,
                                  height: 30,
                                  decoration: BoxDecoration(
                                    color: Colors.green[100],
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      ayah.nomorAyat.toString(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.green[800],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ayah.teksArab ?? '',
                              style: const TextStyle(fontSize: 24, height: 2),
                              textAlign: TextAlign.right,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              ayah.teksLatin ?? '',
                              style: TextStyle(
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ayah.teksIndonesia ?? '',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            
                            // Audio Player Per Ayat
                            if (ayahAudioUrl.isNotEmpty)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      isThisAyahPlaying
                                          ? Icons.pause_circle_outline
                                          : Icons.play_circle_outline,
                                      color: isThisAyahPlaying ? Colors.green : Colors.grey,
                                    ),
                                    onPressed: () => _toggleAudio(ayahAudioUrl),
                                  ),
                                  Text(
                                    'Audio',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isThisAyahPlaying ? Colors.green : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoChip(String label, String description) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
          ),
          Text(description, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ],
      ),
    );
  }
}