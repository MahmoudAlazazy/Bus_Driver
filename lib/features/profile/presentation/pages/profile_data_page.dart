import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../auth/data/datasources/auth_remote_datasource.dart';
import '../../../auth/domain/entities/user_entity.dart';
import 'package:image_picker/image_picker.dart';

import 'dart:io';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/storage/local_storage.dart';

class ProfileDataPage extends StatefulWidget {
  const ProfileDataPage({super.key});

  @override
  State<ProfileDataPage> createState() => _ProfileDataPageState();
}

class _ProfileDataPageState extends State<ProfileDataPage> {
  static const _notRegistered = 'غير مسجل';

  bool _loaded = false;
  String _name = _notRegistered;
  String _phone = _notRegistered;
  String _email = _notRegistered;
  String? _identityImage;
  String? _licenseImage;
  String? _profileImage;
  String? _editingKey;
  final Map<String, String> _drafts = {};

  LocalStorage get _storage => GetIt.I<LocalStorage>();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final storage = _storage;
    // The account is read from the API; the cache is only what the screen
    // falls back to when the API cannot be reached.
    UserEntity? account;
    try {
      account = await GetIt.I<AuthRemoteDataSource>().currentUser();
    } on Exception {
      account = null;
    }
    if (account != null) {
      await storage.setString('user_name', account.name);
      await storage.setString('user_phone', account.phone);
      await storage.setString('user_email', account.email);
    }
    if (!mounted) return;
    setState(() {
      _name = account?.name ?? storage.getString('user_name') ?? _notRegistered;
      _phone = account?.phone ?? storage.getString('user_phone') ?? _notRegistered;
      _email = account?.email ?? storage.getString('user_email') ?? _notRegistered;
      _loaded = true;
    });
    await _loadDocuments();
  }

  /// The three slots his design has, filled from the documents the server
  /// already holds. The back sides registration collected stay on the server
  /// and are not shown here, because his screen has no slot for them.
  Future<void> _loadDocuments() async {
    Map<String, String?> documents;
    try {
      documents = await GetIt.I<AuthRemoteDataSource>().applicationDocuments();
    } on Exception {
      return;
    }
    final storage = _storage;
    final identity = documents['national_id_front_url'];
    final license = documents['license_front_url'];
    final photo = documents['photo_url'];
    for (final entry in {
      'identity_image': identity,
      'license_image': license,
      'profile_image': photo,
    }.entries) {
      if (entry.value == null || entry.value!.isEmpty) continue;
      await storage.setString(entry.key, entry.value!);
    }
    if (!mounted) return;
    setState(() {
      _identityImage = identity ?? storage.getString('identity_image');
      _licenseImage = license ?? storage.getString('license_image');
      _profileImage = photo ?? storage.getString('profile_image');
    });
  }

  Future<void> _pickDocument(String key) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;
    await _storage.setString(key, image.path);
    if (!mounted) return;
    setState(() {
      if (key == 'identity_image') _identityImage = image.path;
      if (key == 'license_image') _licenseImage = image.path;
    });
  }

  Future<void> _pickProfileImage() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        elevation: 24,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
        titleTextStyle: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 21,
          fontWeight: FontWeight.w900,
        ),
        title: const Text('اختيار الصورة الشخصية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('اختيار من المعرض'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('التقاط بالكاميرا'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    final image = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (image == null || !mounted) return;
    await _storage.setString('profile_image', image.path);
    if (!mounted) return;
    setState(() => _profileImage = image.path);
  }

  Widget _documentCard(
    String title,
    String? path,
    String key,
    String placeholderAsset,
  ) => Card(
    margin: const EdgeInsets.only(top: 14),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 150,
          child: path == null
              ? Image.asset(placeholderAsset, fit: BoxFit.cover)
              : Image.file(File(path), fit: BoxFit.cover),
        ),
        ListTile(
          title: Text(title, textAlign: TextAlign.right),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _pickDocument(key),
                tooltip: 'تعديل الصورة',
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
              ),
              IconButton(
                onPressed: () => _deleteDocument(key),
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  void _startInlineEdit(String key) => setState(() => _editingKey = key);

  Future<void> _saveInlineField(String key, String value) async {
    final cleanValue = value.trim();
    if (cleanValue.isEmpty) return;
    try {
      await GetIt.I<AuthRemoteDataSource>().updateProfile(
        fullName: key == 'user_name' ? cleanValue : null,
        phone: key == 'user_phone' ? cleanValue : null,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    }
    await _storage.setString(key, cleanValue);
    if (!mounted) return;
    setState(() {
      if (key == 'user_name') _name = cleanValue;
      if (key == 'user_phone') _phone = cleanValue;
      _editingKey = null;
    });
  }

  Future<void> _deleteDocument(String key) async {
    await _storage.remove(key);
    if (!mounted) return;
    setState(() {
      if (key == 'identity_image') _identityImage = null;
      if (key == 'license_image') _licenseImage = null;
    });
  }

  Future<void> _updateProfile() async {
    final api = GetIt.I<AuthRemoteDataSource>();
    // A document picked in this session is a local file: it is uploaded first
    // and merged into the set already on file, so the sides his screen does not
    // show are never lost.
    final replacements = <String, String>{};
    try {
      Future<void> upload(String? path, String field) async {
        if (path == null || path.startsWith('http')) return;
        final file = File(path);
        if (!file.existsSync()) return;
        final url = await api.uploadDocument(
          filename: file.uri.pathSegments.last,
          mimeType: file.path.toLowerCase().endsWith('.png')
              ? 'image/png'
              : 'image/jpeg',
          bytes: await file.readAsBytes(),
        );
        replacements[field] = url;
      }

      await upload(_identityImage, 'national_id_front_url');
      await upload(_licenseImage, 'license_front_url');
      await upload(_profileImage, 'photo_url');
      if (replacements.isNotEmpty) {
        await api.updateApplicationDocuments(replacements);
      }
      await api.updateProfile(fullName: _name, phone: _phone);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
      return;
    }
    await _storage.setString('user_name', _name);
    await _storage.setString('user_phone', _phone);
    await _storage.setString('user_email', _email);
    for (final entry in replacements.entries) {
      final key = switch (entry.key) {
        'national_id_front_url' => 'identity_image',
        'license_front_url' => 'license_image',
        _ => 'profile_image',
      };
      await _storage.setString(key, entry.value);
    }
    if (mounted) {
      setState(() {
        if (replacements['national_id_front_url'] != null) {
          _identityImage = replacements['national_id_front_url'];
        }
        if (replacements['license_front_url'] != null) {
          _licenseImage = replacements['license_front_url'];
        }
        if (replacements['photo_url'] != null) {
          _profileImage = replacements['photo_url'];
        }
      });
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('تم تحديث البيانات بنجاح')));
  }

  Future<void> _editField(String key, String label, String current) async {
    final controller = TextEditingController(
      text: current == _notRegistered ? '' : current,
    );
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        elevation: 24,
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
        contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 22),
        titleTextStyle: const TextStyle(
          color: AppColors.primaryDark,
          fontSize: 21,
          fontWeight: FontWeight.w900,
        ),
        title: Text('تعديل $label'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: key == 'user_phone'
              ? TextInputType.phone
              : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            prefixIcon: const Icon(
              Icons.edit_rounded,
              color: AppColors.primary,
            ),
            filled: true,
            fillColor: AppColors.primary.withValues(alpha: .06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    // لا يتم التخلص منه هنا مباشرة؛ لأن نافذة الحوار قد تكون ما زالت
    // في مرحلة الإغلاق وتستخدم الـ TextField خلال نفس الإطار.
    if (value == null || value.isEmpty || !mounted) return;
    await _storage.setString(key, value);
    if (!mounted) return;
    setState(() {
      if (key == 'user_name') _name = value;
      if (key == 'user_phone') _phone = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final panelTop = topInset + 84;

    final fields = [
      ('الاسم', _name, Icons.person_outline_rounded, false),
      ('رقم الهاتف', _phone, Icons.phone_outlined, true),
      ('البريد الإلكتروني', _email, Icons.mail_outline_rounded, true),
    ];

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: [
            // ───────── Header ─────────
            Container(
              height: panelTop + 40,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
              ),
            ),
            _HeaderDecor(panelTop: panelTop, topInset: topInset),
            SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  Offstage(
                    offstage: true,
                    child: const Padding(
                      padding: EdgeInsets.only(top: 18),
                      child: SizedBox(
                        width: double.infinity,
                        child: Text(
                          'بياناتي',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 8,
                    top: 10,
                    child: IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: 'رجوع',
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ───────── White panel ─────────
            Positioned(
              top: panelTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(40),
                  ),
                  child: SafeArea(
                    top: false,
                    child: !_loaded
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(22, 90, 22, 24),
                            children: [
                              for (var i = 0; i < fields.length; i++) ...[
                                _DataRow(
                                  label: fields[i].$1,
                                  value: fields[i].$2,
                                  icon: fields[i].$3,
                                  ltr: fields[i].$4,
                                  missing: fields[i].$2 == _notRegistered,
                                  editable: i != 2,
                                  editing:
                                      _editingKey ==
                                      (i == 0 ? 'user_name' : 'user_phone'),
                                  onEdit: () => _startInlineEdit(
                                    i == 0 ? 'user_name' : 'user_phone',
                                  ),
                                  onSave: (value) => _saveInlineField(
                                    i == 0 ? 'user_name' : 'user_phone',
                                    _drafts[i == 0
                                            ? 'user_name'
                                            : 'user_phone'] ??
                                        value,
                                  ),
                                  onDraft: (value) =>
                                      _drafts[i == 0
                                              ? 'user_name'
                                              : 'user_phone'] =
                                          value,
                                ),
                                if (i != fields.length - 1)
                                  const Divider(
                                    height: 1,
                                    color: AppColors.border,
                                  ),
                              ],
                              _documentCard(
                                'البطاقة الشخصية',
                                _identityImage,
                                'identity_image',
                                'assets/بطاقة هوية رقمية ثلاثية الأبعاد.png',
                              ),
                              _documentCard(
                                'رخصة القيادة',
                                _licenseImage,
                                'license_image',
                                'assets/رخصة قيادة عصرية ثلاثية الأبعاد.png',
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                height: 56,
                                child: FilledButton.icon(
                                  onPressed: _updateProfile,
                                  icon: const Icon(Icons.save_rounded),
                                  label: const Text('تحديث البيانات'),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: panelTop - 70,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surface,
                    border: Border.all(color: AppColors.surface, width: 6),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x26000000),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: GestureDetector(
                    onTap: _pickProfileImage,
                    child: ClipOval(
                      child: _profileImage == null
                          ? Image.asset(
                              'assets/add photo.png',
                              fit: BoxFit.cover,
                            )
                          : _documentImage(_profileImage!),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═════════════════════════ Widgets ═════════════════════════

/// A document is either a file the driver just picked or the URL the server
/// stored once it was uploaded.
Widget _documentImage(String path) => path.startsWith('http')
    ? Image.network(path, fit: BoxFit.cover)
    : Image.file(File(path), fit: BoxFit.cover);

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.ltr,
    required this.missing,
    required this.editable,
    required this.onEdit,
    required this.editing,
    required this.onSave,
    required this.onDraft,
  });

  final String label;
  final String value;
  final IconData icon;

  /// للقيم اللي بتتكتب LTR (موبايل / إيميل)
  final bool ltr;
  final bool missing;
  final bool editable;
  final VoidCallback onEdit;
  final bool editing;
  final ValueChanged<String> onSave;
  final ValueChanged<String> onDraft;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      value,
      style: TextStyle(
        color: missing ? AppColors.mutedText : AppColors.text,
        fontSize: 17,
        fontWeight: missing ? FontWeight.w500 : FontWeight.w800,
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: .12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                if (editing)
                  TextField(
                    autofocus: true,
                    controller: TextEditingController(
                      text: missing ? '' : value,
                    ),
                    keyboardType: ltr
                        ? TextInputType.phone
                        : TextInputType.text,
                    decoration: const InputDecoration(
                      isDense: true,
                      hintText: 'اكتب القيمة',
                    ),
                    onChanged: onDraft,
                    onSubmitted: onSave,
                  )
                else if (ltr && !missing)
                  Directionality(textDirection: TextDirection.ltr, child: text)
                else
                  text,
              ],
            ),
          ),
          if (editable && editing)
            IconButton(
              onPressed: () => onSave(value),
              tooltip: 'حفظ',
              icon: const Icon(Icons.check_rounded, color: AppColors.primary),
            )
          else if (editable)
            IconButton(
              onPressed: onEdit,
              tooltip: 'تعديل',
              icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
            )
          else
            const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.lock_outline, color: AppColors.mutedText),
            ),
        ],
      ),
    );
  }
}

class _HeaderDecor extends StatelessWidget {
  const _HeaderDecor({required this.panelTop, required this.topInset});
  final double panelTop;
  final double topInset;

  Widget _dot(double left, double top, double size, double alpha) => Positioned(
    left: left,
    top: top,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    ),
  );

  Widget _blob(double? left, double? right, double top, double size) =>
      Positioned(
        left: left,
        right: right,
        top: top,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: .06),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      children: [
        _blob(-70, null, panelTop - 110, 210),
        _blob(null, -80, panelTop - 90, 190),
        _dot(24, topInset + 14, 4, .75),
        _dot(55, topInset + 30, 4, .65),
        _dot(82, topInset + 40, 5, .75),
        _dot(41, topInset + 58, 5, .7),
      ],
    ),
  );
}
