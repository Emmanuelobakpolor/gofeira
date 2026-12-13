import 'package:flutter/material.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/primary_button.dart';
import '../../customer/home/sheets/sheet_frame.dart';
import '../state/rider_controller.dart';
import '../widgets/rider_widgets.dart';

/// First verification step: ID and driving licence photos.
class UploadDocumentsScreen extends StatelessWidget {
  const UploadDocumentsScreen({super.key, this.header});

  /// Header row, so the rider home can add its log-out button.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    final rider = RiderScope.of(context);
    final ready = rider.documentsComplete;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header ?? const RiderHeader(),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 16, bottom: 12),
                  children: [
                    const RiderTitle(
                      'Upload documents',
                      'Add the documents we need to review your application.',
                    ),
                    const SizedBox(height: 20),
                    for (final document in RiderDocument.values) ...[
                      _DocumentCard(document: document),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: ready
                          ? const RiderNote(
                              key: ValueKey('ready'),
                              icon: Icons.check_circle_outline,
                              title: 'Ready to submit',
                              message:
                                  'Check that every document is clear and '
                                  'readable.',
                            )
                          : const RiderNote(
                              key: ValueKey('tips'),
                              icon: Icons.light_mode_outlined,
                              title: 'Clear photos get approved faster',
                              message:
                                  'Use good light and make sure all four '
                                  'corners are in the photo.',
                            ),
                    ),
                  ],
                ),
              ),
              PrimaryButton(
                label: 'Submit application',
                onPressed: ready
                    ? () => Navigator.of(
                        context,
                      ).pushNamed(AppRoutes.riderReviewApplication)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _PhotoSource { camera, gallery }

class _DocumentCard extends StatefulWidget {
  const _DocumentCard({required this.document});

  final RiderDocument document;

  @override
  State<_DocumentCard> createState() => _DocumentCardState();
}

class _DocumentCardState extends State<_DocumentCard> {
  bool _uploading = false;

  /// Frontend only: no photo is picked yet (that needs image_picker); the
  /// choice just simulates an upload.
  Future<void> _upload() async {
    final source = await showModalBottomSheet<_PhotoSource>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.45),
      builder: (_) => _SourceSheet(document: widget.document),
    );
    if (source == null || !mounted) return;
    setState(() => _uploading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _uploading = false);
    RiderScope.read(context).setUploaded(widget.document);
  }

  @override
  Widget build(BuildContext context) {
    final document = widget.document;
    final added = RiderScope.of(context).isUploaded(document);
    final label = _uploading
        ? 'Uploading…'
        : added
        ? '${document.shortName} added'
        : document.uploadLabel;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            document.title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Semantics(
            button: true,
            label: added ? 'Replace ${document.title}' : label,
            excludeSemantics: true,
            child: GestureDetector(
              onTap: _uploading ? null : _upload,
              child: CustomPaint(
                painter: _DashedBorderPainter(
                  color: added ? AppColors.primary : AppColors.border,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: added ? AppColors.primaryLight : Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 22,
                        child: _uploading
                            ? const SizedBox(
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : Icon(
                                added
                                    ? Icons.check_circle_outline
                                    : Icons.file_upload_outlined,
                                size: 22,
                                color: AppColors.primary,
                              ),
                      ),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          text: label,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                          children: [
                            if (added && !_uploading) ...const [
                              TextSpan(
                                text: ' · ',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              TextSpan(
                                text: 'Replace',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'JPG or PNG · Front and back',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceSheet extends StatelessWidget {
  const _SourceSheet({required this.document});

  final RiderDocument document;

  @override
  Widget build(BuildContext context) {
    Widget option(IconData icon, String label, _PhotoSource source) => ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.primary),
      ),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      onTap: () => Navigator.of(context).pop(source),
    );

    return SheetFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Add ${document.title.toLowerCase()}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Photograph the front and back on a flat, well-lit surface.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 10),
          option(
            Icons.photo_camera_outlined,
            'Take photos',
            _PhotoSource.camera,
          ),
          option(
            Icons.photo_library_outlined,
            'Choose from gallery',
            _PhotoSource.gallery,
          ),
        ],
      ),
    );
  }
}

/// Dashed rounded outline for the upload drop zones.
class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(10)),
      );
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 9) {
        canvas.drawPath(metric.extractPath(d, d + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
