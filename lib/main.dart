import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/providers.dart';
import 'screens/screens.dart'; // Pastikan DetailSurahScreen sudah di-export di sini

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SurahProvider()..fetchSurahList(),
      child: MaterialApp(
        title: 'Quran App',
        theme: ThemeData(
          // Gunakan colorScheme karena primarySwatch mulai ditinggalkan di Flutter terbaru
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const ListSurahScreen(),
          
          // Nama rute disamakan dengan pemanggilan di list_surah_screen.dart
          'surah-detail': (context) {
            // Tangkap argumen dengan aman (safe navigation)
            final args = ModalRoute.of(context)?.settings.arguments;
            
            // Validasi: Pastikan argumen ada dan bertipe integer
            if (args is int) {
              return DetailSurahScreen(surahNumber: args);
            }
            
            // Halaman fallback jika terjadi error pengiriman data
            return const Scaffold(
              body: Center(
                child: Text('Error: Nomor Surah tidak ditemukan.'),
              ),
            );
          },
        },
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}