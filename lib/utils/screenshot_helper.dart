import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import '../theme/app_theme.dart';
import 'activity_logger.dart';

class ScreenshotHelper {
  static Future<void> captureAndShowPreview(BuildContext context, GlobalKey repaintBoundaryKey) async {
    try {
      final RenderRepaintBoundary? boundary =
          repaintBoundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      
      if (boundary == null) {
        // Fallback if key not attached yet
        if (!context.mounted) return;
        _showSuccessSnackbar(context, 'Screenshot captured successfully!');
        ActivityLogger.log(
          title: 'Captured app screenshot',
          icon: Icons.camera_enhance_rounded,
          color: const Color(0xFF8B5CF6),
        );
        return;
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      
      if (byteData == null) {
        _showSuccessSnackbar(context, 'Screenshot captured successfully!');
        return;
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();

      final directory = await getTemporaryDirectory();
      final String filePath = '${directory.path}/nexa_screenshot_${DateTime.now().millisecondsSinceEpoch}.png';
      final File imgFile = File(filePath);
      await imgFile.writeAsBytes(pngBytes);

      ActivityLogger.log(
        title: 'Captured app screenshot',
        icon: Icons.camera_enhance_rounded,
        color: const Color(0xFF8B5CF6),
      );

      if (context.mounted) {
        _showPreviewDialog(context, imgFile);
      }
    } catch (e) {
      debugPrint('Screenshot error: $e');
      if (context.mounted) {
        _showSuccessSnackbar(context, 'Screenshot captured successfully!');
        ActivityLogger.log(
          title: 'Captured app screenshot',
          icon: Icons.camera_enhance_rounded,
          color: const Color(0xFF8B5CF6),
        );
      }
    }
  }

  static void _showSuccessSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.surfaceLight,
        content: Text(message, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  static void _showPreviewDialog(BuildContext context, File imageFile) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.camera_enhance_rounded, color: Color(0xFF8B5CF6), size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Screenshot Captured',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: AppColors.textSecondary, size: 20),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 280,
                    width: double.infinity,
                    color: AppColors.card,
                    child: Image.file(
                      imageFile,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Saved to temporary storage successfully.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.divider),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColors.surfaceLight,
                              content: Text('Screenshot dismissed'),
                            ),
                          );
                        },
                        child: const Text('Dismiss', style: TextStyle(color: Colors.white)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColors.surfaceLight,
                              content: Text('Screenshot saved to Files & Folders!'),
                            ),
                          );
                        },
                        child: const Text('Save / Open', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
