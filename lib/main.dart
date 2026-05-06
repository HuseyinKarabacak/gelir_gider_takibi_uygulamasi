import 'package:flutter/material.dart';

void main() {
  runApp(const GelirGiderApp());
}

class GelirGiderApp extends StatelessWidget {
  const GelirGiderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gelir Gider Takibi',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF1E1E1E),
        primaryColor: const Color(0xFF80CBC4),
      ),
      home: const AnaSayfa(),
    );
  }
}

class Islem {
  final String id;
  final String baslik;
  final double miktar;
  final bool gelirMi;
  final DateTime tarih;

  Islem({
    required this.id,
    required this.baslik,
    required this.miktar,
    required this.gelirMi,
    required this.tarih,
  });
}

class AnaSayfa extends StatefulWidget {
  const AnaSayfa({super.key});

  @override
  State<AnaSayfa> createState() => _AnaSayfaState();
}

class _AnaSayfaState extends State<AnaSayfa> {
  final List<Islem> _islemler = [
    Islem(id: '1', baslik: "Maaş", miktar: 5000, gelirMi: true, tarih: DateTime.now()),
    Islem(id: '2', baslik: "Kira", miktar: 6000, gelirMi: false, tarih: DateTime.now()),
  ];

  final _baslikController = TextEditingController();
  final _miktarController = TextEditingController();

  double get toplamGelir => _islemler.where((e) => e.gelirMi).fold(0, (sum, item) => sum + item.miktar);
  double get toplamGider => _islemler.where((e) => !e.gelirMi).fold(0, (sum, item) => sum + item.miktar);
  double get netBakiye => toplamGelir - toplamGider;

  void _yeniIslemEkle(bool gelirMi) {
    final baslik = _baslikController.text;
    final miktar = double.tryParse(_miktarController.text) ?? 0;
    if (baslik.isEmpty || miktar <= 0) return;

    setState(() {
      _islemler.insert(0, Islem(
        id: DateTime.now().toString(),
        baslik: baslik,
        miktar: miktar,
        gelirMi: gelirMi,
        tarih: DateTime.now(),
      ));
    });
    _baslikController.clear();
    _miktarController.clear();
    Navigator.of(context).pop();
  }

  void _islemSil(int index) {
    final silinenIslem = _islemler[index];
    setState(() {
      _islemler.removeAt(index);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${silinenIslem.baslik} silindi"),
        backgroundColor: Colors.redAccent,
        action: SnackBarAction(
          label: "GERİ AL",
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              _islemler.insert(index, silinenIslem);
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Gelir Gider Takibi"),
        backgroundColor: const Color(0xFF80CBC4),
        centerTitle: false,
        elevation: 0,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
              _ozetKart("Aylık Gelir", toplamGelir, Colors.green.shade400, Icons.arrow_upward),
              _ozetKart("Aylık Gider", toplamGider, Colors.red.shade400, Icons.arrow_downward),
               _ozetKart(
                 "Net Durum", 
                  netBakiye, 
                  netBakiye >= 0 ? Colors.blue.shade400 : Colors.orange.shade800, 
                  Icons.account_balance_wallet
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            "İşlemi silmek için sağa veya sola kaydırın",
            style: TextStyle(color: Colors.grey, fontSize: 11, fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 5),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF262626),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: _islemler.isEmpty 
                ? const Center(child: Text("Henüz bir işlem bulunmuyor."))
                : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: _islemler.length,
                itemBuilder: (ctx, index) {
                final item = _islemler[index];
                return Dismissible(
                   key: Key(item.id),
                   direction: DismissDirection.horizontal,
                    background: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    color: Colors.red.withOpacity(0.8),
                     child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    secondaryBackground: Container(
                     alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red.withOpacity(0.8),
                    child: const Icon(Icons.delete, color: Colors.white),
                    ),
                    onDismissed: (direction) => _islemSil(index),
                    child: Card(
                      color: Colors.transparent,
                      elevation: 0,
                      child: ListTile(
                      contentPadding: EdgeInsets.zero,
                     leading: CircleAvatar(
                     backgroundColor: Colors.grey.shade800,
                     child: Icon(
                            item.gelirMi ? Icons.keyboard_double_arrow_up : Icons.keyboard_double_arrow_down, 
                        color: item.gelirMi ? Colors.greenAccent : Colors.redAccent,
                       size: 20
                          ),
                        ),
                     title: Text(item.baslik, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${item.tarih.day.toString().padLeft(2, '0')}/${item.tarih.month.toString().padLeft(2, '0')}/${item.tarih.year}"),
                     trailing: Text(
                    "${item.gelirMi ? '+' : '-'} ₺${item.miktar.toStringAsFixed(2)}",
                      style: TextStyle(
                      color: item.gelirMi ? Colors.greenAccent : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                   ),
                 ),
               ),
              ),
            );
           },
         ),
         ),
      ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
       onPressed: () => _eklemePaneliniAc(context),
       backgroundColor: const Color(0xFFF48FB1),
       child: const Icon(Icons.add, size: 35, color: Colors.white),
      ),
      bottomNavigationBar: BottomAppBar(
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      color: const Color(0xFF80CBC4),
      child: const SizedBox(height: 60),
      ),
    );
  }

  Widget _ozetKart(String baslik, double miktar, Color renk, IconData icon) {
    return Container(
      width: 150,
      margin: const EdgeInsets.symmetric(horizontal: 5),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: renk,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.white),
          const SizedBox(height: 10),
          Text(baslik, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 5),
          FittedBox(
            child: Text(
              miktar < 0 ? "-₺${miktar.abs().toStringAsFixed(0)}" : "₺${miktar.toStringAsFixed(0)}",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _eklemePaneliniAc(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom + 20, left: 25, right: 25, top: 25),
      child: Column(
       mainAxisSize: MainAxisSize.min,
       children: [
       const Text("Yeni İşlem Ekle", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(controller: _baslikController, decoration: const InputDecoration(hintText: 'Açıklama')),
         TextField(controller: _miktarController, decoration: const InputDecoration(hintText: 'Miktar (₺)'), keyboardType: TextInputType.number),
        const SizedBox(height: 25),
         Row(
          children: [
            Expanded(
              child: ElevatedButton(
               onPressed: () => _yeniIslemEkle(true),
               style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 15)),
               child: const Text("GELİR EKLE"),
              ),
             ),
             const SizedBox(width: 12),
              Expanded(
              child: ElevatedButton(
                onPressed: () => _yeniIslemEkle(false),
                 style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(vertical: 15)),
                 child: const Text("GİDER EKLE"),
             ),
            ),
          ],
          )
         ],
        ),
      ),
    );
  }
}