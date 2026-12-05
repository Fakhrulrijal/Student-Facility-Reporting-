import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../services/api_service.dart';

String resolveReportPhotoUrl(String fotoUrl) {
  final trimmed = fotoUrl.trim();
  if (trimmed.isEmpty) return '';
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return trimmed;
  }
  final normalized = trimmed.startsWith('/') ? trimmed : '/$trimmed';
  return '${ApiService.baseUrl}$normalized';
}

class ReportPhotoBanner extends StatelessWidget {
  final String fotoUrl;
  final String kategori;
  final String? subtitle;
  final double height;

  const ReportPhotoBanner({
    super.key,
    required this.fotoUrl,
    required this.kategori,
    this.subtitle,
    this.height = 220,
  });

  void _openFullScreenViewer(BuildContext context, String resolvedUrl) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => _FullScreenPhotoPage(
          imageUrl: resolvedUrl,
          title: 'Foto Kerusakan: $kategori',
          subtitle: subtitle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveReportPhotoUrl(fotoUrl);
    final hasUrl = resolvedUrl.isNotEmpty;

    return HoverTapBox(
      onTap: hasUrl ? () => _openFullScreenViewer(context, resolvedUrl) : null,
      color: context.subtleBg,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: context.borderCol),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: hasUrl
              ? Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      resolvedUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (ctx, child, progress) {
                        if (progress == null) return child;
                        return Center(
                          child: CircularProgressIndicator(
                            value: progress.expectedTotalBytes != null
                                ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => _buildFallback(context),
                    ),
                    Positioned(
                      right: 10,
                      bottom: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_out_map_rounded, color: Colors.white, size: 15),
                            SizedBox(width: 6),
                            Text(
                              'Ketuk untuk lihat penuh',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : _buildFallback(context),
        ),
      ),
    );
  }

  Widget _buildFallback(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library_outlined, size: 48, color: context.textSecondary),
            const SizedBox(height: 8),
            Text(
              'Foto Kerusakan: $kategori',
              style: TextStyle(fontWeight: FontWeight.bold, color: context.textPrimary),
            ),
            if (subtitle != null && subtitle!.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: context.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ReportPhotoThumbnail extends StatelessWidget {
  final String fotoUrl;
  final double size;
  final IconData fallbackIcon;

  const ReportPhotoThumbnail({
    super.key,
    required this.fotoUrl,
    this.size = 56,
    this.fallbackIcon = Icons.photo_outlined,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = resolveReportPhotoUrl(fotoUrl);

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: size,
        height: size,
        color: context.subtleBg,
        child: resolvedUrl.isNotEmpty
            ? Image.network(
                resolvedUrl,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Icon(
                  fallbackIcon,
                  color: context.primaryCol,
                  size: size * 0.43,
                ),
              )
            : Icon(
                fallbackIcon,
                color: context.primaryCol,
                size: size * 0.43,
              ),
      ),
    );
  }
}

class _FullScreenPhotoPage extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String? subtitle;

  const _FullScreenPhotoPage({
    required this.imageUrl,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.85),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            if (subtitle != null && subtitle!.isNotEmpty)
              Text(
                subtitle!,
                style: const TextStyle(fontSize: 11.5, color: Colors.white70),
              ),
          ],
        ),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white),
          tooltip: 'Tutup',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.5,
          child: Image.network(
            imageUrl,
            fit: BoxFit.contain,
            width: double.infinity,
            height: double.infinity,
            loadingBuilder: (ctx, child, progress) {
              if (progress == null) return child;
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            },
            errorBuilder: (_, __, ___) => const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.broken_image_outlined, size: 64, color: Colors.white54),
                SizedBox(height: 12),
                Text(
                  'Foto tidak dapat dimuat',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
