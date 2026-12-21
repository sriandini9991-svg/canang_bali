// table_calendar mungkin masih memakai Material versi lama (flutter/material),
// jadi kalender dibungkus legacy.Material agar tidak error "No Material widget".
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../logic/format.dart';
import '../providers/hari_suci_provider.dart';
import '../widgets/ornamen_bali.dart';
import '../widgets/state_views.dart';
import '../widgets/tema.dart';

/// (Bonus) Kalender dengan tanda hari suci:
/// maroon = Kajeng Kliwon, emas = Purnama, biru gelap = Tilem,
/// abu-abu = Nyepi, ungu = Siwaratri, hijau = rerainan Pawukon.
class KalenderScreen extends StatefulWidget {
  const KalenderScreen({super.key});

  @override
  State<KalenderScreen> createState() => _KalenderScreenState();
}

class _KalenderScreenState extends State<KalenderScreen> {
  DateTime _fokus = DateTime.now();
  DateTime _dipilih = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HariSuciProvider>();
    final kalender = provider.kalender;
    final labelDipilih = kalender.labelHariSuci(_dipilih);

    return Scaffold(
      appBar: appBarBali('Kalender Hari Suci'),
      body: provider.isLoading
          ? const LoadingView()
          : provider.error != null
          ? ErrorView(pesan: provider.error!, onCobaLagi: provider.muat)
          : ListView(
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: legacy.Material(
                    type: legacy.MaterialType.transparency,
                    child: TableCalendar<String>(
                      locale: 'id_ID',
                      firstDay: DateTime(2020, 1, 1),
                      lastDay: DateTime(2035, 12, 31),
                      focusedDay: _fokus,
                      startingDayOfWeek: StartingDayOfWeek.monday,
                      availableCalendarFormats: const {
                        CalendarFormat.month: 'Bulan',
                      },
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                      ),
                      selectedDayPredicate: (hari) => isSameDay(hari, _dipilih),
                      onDaySelected: (dipilih, fokus) => setState(() {
                        _dipilih = dipilih;
                        _fokus = fokus;
                      }),
                      onPageChanged: (fokus) => _fokus = fokus,
                      // Label hari suci untuk setiap tanggal
                      eventLoader: (hari) => kalender.labelHariSuci(hari),
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: WarnaBali.gold,
                          shape: BoxShape.circle,
                          border: Border.all(color: WarnaBali.maroon),
                        ),
                        todayTextStyle: const TextStyle(color: WarnaBali.teks),
                        selectedDecoration: const BoxDecoration(
                          color: WarnaBali.hijau,
                          shape: BoxShape.circle,
                        ),
                      ),
                      calendarBuilders: CalendarBuilders<String>(
                        // Titik berwarna di bawah tanggal hari suci
                        markerBuilder: (context, hari, label) {
                          if (label.isEmpty) return null;
                          return Positioned(
                            bottom: 4,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                for (final l in label)
                                  Container(
                                    width: 7,
                                    height: 7,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: LabelHariSuci.warnaUntuk(l),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                // Keterangan warna
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Wrap(
                    children: [
                      LabelHariSuci('Kajeng Kliwon'),
                      LabelHariSuci('Purnama'),
                      LabelHariSuci('Tilem'),
                      LabelHariSuci('Nyepi'),
                      LabelHariSuci('Siwaratri'),
                      LabelHariSuci('Galungan, Tumpek, dll.'),
                    ],
                  ),
                ),
                // Detail tanggal yang dipilih (berganti dengan animasi)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: Card(
                    key: ValueKey(_dipilih),
                    child: ListTile(
                      leading: const Icon(
                        Icons.event_note_outlined,
                        color: WarnaBali.maroon,
                      ),
                      title: Text(formatTanggalPanjang(_dipilih)),
                      subtitle: labelDipilih.isEmpty
                          ? const Text('Hari biasa (faktor 1)')
                          : Text(
                              '${labelDipilih.join(', ')}\n'
                              'Faktor produksi: ${kalender.faktorHari(_dipilih)}',
                            ),
                      isThreeLine: labelDipilih.isNotEmpty,
                    ),
                  ),
                ),
                if (provider.acuanKajengKliwon == null)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'Tanggal acuan Kajeng Kliwon belum diatur. '
                      'Atur di menu Hari Suci agar Kajeng Kliwon tampil.',
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),
    );
  }
}
