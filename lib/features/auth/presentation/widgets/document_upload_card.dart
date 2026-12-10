import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/constants/app_colors.dart';

class DocumentUploadCard extends StatefulWidget {
  const DocumentUploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.uploaded = false,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final bool uploaded;

  @override
  State<DocumentUploadCard> createState() => _DocumentUploadCardState();
}

class _DocumentUploadCardState extends State<DocumentUploadCard> {
  String? _fileName;
  bool _isPicking = false;

  Future<void> _pickDocument() async {
    setState(() => _isPicking = true);
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
      );
      if (!mounted) return;
      if (result.isNotEmpty && result.first.name.isNotEmpty) {
        setState(() => _fileName = result.first.name);
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.border),
      boxShadow: const [
        BoxShadow(
          color: Color(0x12000000),
          blurRadius: 7,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFFFE5D0),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            _fileName != null || widget.uploaded
                ? Icons.check_circle_rounded
                : widget.icon,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 3),
              Text(
                _fileName ?? widget.subtitle,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _isPicking ? null : _pickDocument,
          tooltip: 'Upload document',
          icon: _isPicking
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  _fileName != null
                      ? Icons.check_circle_outline_rounded
                      : Icons.upload_file_rounded,
                  color: AppColors.primary,
                ),
        ),
      ],
    ),
  );
}
