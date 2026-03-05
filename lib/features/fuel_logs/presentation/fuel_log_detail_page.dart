import 'package:flutter/material.dart';
import '../data/fuel_logs_repository.dart';

class FuelLogDetailPage extends StatelessWidget {
  const FuelLogDetailPage({super.key, required this.log});

  final FuelLog log;

  @override
  Widget build(BuildContext context) {
    final createdAt = log.createdAt != null
        ? '${log.createdAt}'
        : 'Procesando...';

    return Scaffold(
      appBar: AppBar(title: Text('Cargue ${log.plate}')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _InfoRow(label: 'Proyecto', value: log.projectName),
          _InfoRow(label: 'Placa', value: log.plate),
          _InfoRow(
            label: 'Creado por',
            value: log.createdByName.isNotEmpty
                ? log.createdByName
                : log.createdByUid,
          ),
          _InfoRow(label: 'Fecha', value: createdAt),
          const SizedBox(height: 16),

          Text('Foto', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: ZoomableNetworkImage(
                url: log.photoUrl,
                fit: BoxFit.cover,
                dialogBackground: Colors.black,
              ),
            ),
          ),

          const SizedBox(height: 16),
          Text('Firma', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              color: Colors.white,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ZoomableNetworkImage(
                  url: log.signatureUrl,
                  fit: BoxFit.contain,
                  dialogBackground: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ZoomableNetworkImage extends StatelessWidget {
  const ZoomableNetworkImage({
    super.key,
    required this.url,
    required this.fit,
    required this.dialogBackground,
  });

  final String url;
  final BoxFit fit;
  final Color dialogBackground;

  void _openFullscreen(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(12),
        backgroundColor: dialogBackground,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 1,
                maxScale: 5,
                child: Image.network(
                  url,
                  fit: BoxFit.contain,
                  loadingBuilder: (c, w, p) => p == null
                      ? w
                      : const Center(child: CircularProgressIndicator()),
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text('No se pudo cargar la imagen')),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openFullscreen(context),
        child: Image.network(
          url,
          fit: fit,
          loadingBuilder: (c, w, p) =>
              p == null ? w : const Center(child: CircularProgressIndicator()),
          errorBuilder: (_, __, ___) =>
              const Center(child: Text('No se pudo cargar la imagen')),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 92, child: Text('$label:')),
          Expanded(child: Text(value.isEmpty ? '-' : value)),
        ],
      ),
    );
  }
}
