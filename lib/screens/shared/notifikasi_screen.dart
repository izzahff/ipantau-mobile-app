import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../utils/ip_format.dart';
import '../../utils/notifikasi.dart';
import '../../widgets/v2/ui.dart';

/// Notices sent by MBDK (performance reminders, site visit dates). Opened from the bell.
class NotifikasiScreen extends StatefulWidget {
  const NotifikasiScreen({super.key});

  @override
  State<NotifikasiScreen> createState() => _NotifikasiScreenState();
}

class _NotifikasiScreenState extends State<NotifikasiScreen> {
  bool _loading = true;
  String? _error;
  List<Map<String, dynamic>> _senarai = [];

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) {
      setState(() {
        _loading = false;
        _error = 'Sesi tamat. Sila log masuk semula.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await ApiService.getNotifikasi(token);
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() {
        _senarai = ((res['data'] as List?) ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();
        _loading = false;
      });
    } else {
      setState(() {
        _loading = false;
        _error = res['message']?.toString() ?? 'Gagal memuatkan notifikasi.';
      });
    }
  }

  // Marks one notice read on screen first, then on the server; a failure puts it back so the list never lies.
  Future<void> _baca(Map<String, dynamic> n) async {
    if (n['dibaca_pada'] != null) return;
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    setState(() => n['dibaca_pada'] = DateTime.now().toIso8601String());
    final res = await ApiService.tandaBacaNotifikasi(token, (n['id'] as num).toInt());
    if (!mounted || res['success'] == true) return;
    setState(() => n['dibaca_pada'] = null);
    showIpToast(context, res['message']?.toString() ?? 'Tidak dapat menanda notifikasi.', tone: IpToastTone.danger);
  }

  Future<void> _bacaSemua() async {
    final token = context.read<AuthProvider>().token;
    if (token == null) return;
    final res = await ApiService.tandaSemuaBaca(token);
    if (!mounted) return;
    if (res['success'] == true) {
      await _muat();
    } else {
      showIpToast(context, res['message']?.toString() ?? 'Tidak dapat menanda notifikasi.', tone: IpToastTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.ip;
    final belum = bilBelumBaca(_senarai);
    return IpPushedScaffold(
      title: 'Notifikasi',
      sub: belum > 0 ? '$belum belum dibaca' : null,
      right: const SizedBox(width: 44),
      body: _loading
          ? const IpLoading()
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: c.crimson600, fontSize: 14)),
                      const SizedBox(height: 12),
                      IpButton('Cuba lagi', variant: IpButtonVariant.outline, onPressed: _muat),
                    ]),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: _senarai.isEmpty
                      ? ListView(children: const [
                          IpEmptyState(title: 'Tiada notifikasi', sub: 'Peringatan dan notis lawatan daripada MBDK akan dipaparkan di sini.', icon: 'bell'),
                        ])
                      : ListView(padding: const EdgeInsets.fromLTRB(16, 12, 16, 24), children: [
                          if (belum > 0)
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(onPressed: _bacaSemua, child: const Text('Tandakan semua sudah dibaca')),
                            ),
                          for (final n in _senarai)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _Kad(n: n, onTap: () => _baca(n)),
                            ),
                        ]),
                ),
    );
  }
}

class _Kad extends StatelessWidget {
  const _Kad({required this.n, required this.onTap});
  final Map<String, dynamic> n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.ip;
    final baru = n['dibaca_pada'] == null;
    return IpCard(
      onTap: onTap,
      borderColor: baru ? c.azure400 : null,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Text(
              n['tajuk']?.toString() ?? '',
              style: TextStyle(fontSize: 15, fontWeight: baru ? FontWeight.w700 : FontWeight.w600, color: c.text),
            ),
          ),
          if (baru) ...[
            const SizedBox(width: 8),
            Text('Baharu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: c.azure600)),
          ],
        ]),
        const SizedBox(height: 6),
        Text(n['mesej']?.toString() ?? '', style: TextStyle(fontSize: 14, height: 1.45, color: c.text2)),
        const SizedBox(height: 8),
        Text(IpFormat.dateTime(n['dibuat_pada']), style: TextStyle(fontSize: 12, color: c.text3)),
      ]),
    );
  }
}
