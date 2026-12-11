import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/constants/app_colors.dart';

class DocumentUploadCard extends StatefulWidget {
  const DocumentUploadCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.uploaded = false,
    this.isProfilePhoto = false,
    this.onUploaded,
  });
  final String title;
  final String subtitle;
  final IconData icon;
  final bool uploaded;
  final bool isProfilePhoto;
  final ValueChanged<XFile>? onUploaded;

  @override
  State<DocumentUploadCard> createState() => _DocumentUploadCardState();
}

class _DocumentUploadCardState extends State<DocumentUploadCard> {
  String? _fileName;
  static const _isPicking = false;

  /* Future<void> _pickProfilePhoto() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('إضافة صورة شخصية'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: const Text('اختيار صورة من المعرض'),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: const Text('التقاط صورة بالكاميرا'),
          ),
        ],
      ),
    );
    if (source == null) return;
    final photo = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (photo != null && mounted) {
      setState(() => _fileName = photo.name);
      widget.onUploaded?.call(photo);
    }
  } */

  Future<void> _showSourcePicker() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Text(
                'إضافة المستند',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من المعرض'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('التقاط صورة بالكاميرا'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final photo = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (photo != null && mounted) {
      setState(() => _fileName = photo.name);
      widget.onUploaded?.call(photo);
    }
  }

  /* Future<void> _pickDocument() async {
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
  } */

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: _isPicking ? null : _showSourcePicker,
    child: Container(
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
            child: widget.isProfilePhoto && _fileName == null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Image.asset(
                      'assets/add photo.jpeg',
                      fit: BoxFit.cover,
                    ),
                  )
                : Icon(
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
                Text(
                  widget.title,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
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
            onPressed: _isPicking ? null : _showSourcePicker,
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
    ),
  );
}
