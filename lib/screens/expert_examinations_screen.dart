import 'package:flutter/material.dart';

import '../models/account_profile.dart';
import '../models/examination_record.dart';
import '../services/examination_service.dart';
import '../theme/app_theme.dart';

class ExpertExaminationsScreen extends StatelessWidget {
  const ExpertExaminationsScreen({
    super.key,
    required this.profile,
    required this.examinationService,
    required this.onSignOut,
  });

  final AccountProfile profile;
  final ExaminationService examinationService;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evaluasi Pemeriksaan'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Akun',
            onSelected: (value) {
              if (value == 'logout') onSignOut();
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                enabled: false,
                child: Text('${profile.name}\n${profile.email}'),
              ),
              const PopupMenuItem(value: 'logout', child: Text('Keluar')),
            ],
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text(
                'Hasil pemeriksaan petani terbaru untuk bahan evaluasi.',
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AgroColors.textSecondary),
              ),
            ),
            Expanded(
              child: StreamBuilder<List<ExaminationRecord>>(
                stream: examinationService.watchAllForActiveExperts(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return const _ExaminationMessage(
                      icon: Icons.cloud_off_outlined,
                      message: 'Data belum dapat dimuat. Periksa koneksi dan aturan Firestore.',
                    );
                  }
                  final records = snapshot.data ?? const [];
                  if (records.isEmpty) {
                    return const _ExaminationMessage(
                      icon: Icons.assignment_outlined,
                      message: 'Belum ada hasil pemeriksaan petani.',
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: records.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) =>
                        _ExaminationCard(record: records[index]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExaminationCard extends StatelessWidget {
  const _ExaminationCard({required this.record});

  final ExaminationRecord record;

  String _dateLabel() {
    final date = record.createdAt;
    if (date == null) return 'Waktu belum tersedia';
    final local = date.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final isHealthy = record.labelId == 'normal';
    final isUncertain = record.labelId == 'uncertain';
    final resultColor = isHealthy
        ? AgroColors.healthy
        : isUncertain
        ? AgroColors.uncertain
        : AgroColors.warning;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isHealthy
                      ? Icons.check_circle_outline
                      : isUncertain
                      ? Icons.help_outline
                      : Icons.warning_amber_rounded,
                  color: resultColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    record.displayName,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: resultColor,
                    ),
                  ),
                ),
                Text('${(record.confidence * 100).toStringAsFixed(1)}%'),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              record.farmerName,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            if (record.farmerRegion.isNotEmpty)
              Text(
                record.farmerRegion,
                style: const TextStyle(color: AgroColors.textSecondary),
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(
                  Icons.schedule,
                  size: 15,
                  color: AgroColors.textMuted,
                ),
                const SizedBox(width: 5),
                Text(
                  _dateLabel(),
                  style: const TextStyle(
                    color: AgroColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            if (isUncertain)
              const Padding(
                padding: EdgeInsets.only(top: 10),
                child: Text(
                  'Hasil belum meyakinkan; petani disarankan mengambil foto ulang.',
                  style: TextStyle(
                    color: AgroColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ExaminationMessage extends StatelessWidget {
  const _ExaminationMessage({required this.icon, required this.message});

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 44, color: AgroColors.textMuted),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}
