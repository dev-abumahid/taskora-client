import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:service_marketplace_au_frontend/app/theme/app_colors.dart';
import 'package:service_marketplace_au_frontend/core/utils/file_upload_helper.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/model/admin_category_model.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/view/web/widget/category_blob_image.dart';
import 'package:service_marketplace_au_frontend/features/admin/categories/viewmodel/admin_categories_viewmodel.dart';
import 'package:service_marketplace_au_frontend/features/storage/model/storage_folder.dart';
import 'package:service_marketplace_au_frontend/shared/widgets/primary_button.dart';

Future<bool?> showCategoryFormDialog({
  required BuildContext context,
  AdminCategoryItem? categoryToEdit,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => CategoryFormDialog(categoryToEdit: categoryToEdit),
  );
}

class CategoryFormDialog extends ConsumerStatefulWidget {
  final AdminCategoryItem? categoryToEdit;

  const CategoryFormDialog({super.key, this.categoryToEdit});

  @override
  ConsumerState<CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _EditableSkillRow {
  final String id;
  String originalName;
  final TextEditingController controller;
  bool isSaving;
  bool isDeleting;

  _EditableSkillRow({
    required this.id,
    required this.originalName,
  }) : controller = TextEditingController(text: originalName),
       isSaving = false,
       isDeleting = false;

  bool get isDirty => controller.text.trim() != originalName;
}

class _CategoryFormDialogState extends ConsumerState<CategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _mccCtrl;

  final List<TextEditingController> _serviceControllers = [];
  // Used for initial skills on Create, and new skills to add on Edit.
  final List<TextEditingController> _skillControllers = [];
  // Existing relational skills loaded from GET /api/categories/all-skills/:categoryId on Edit.
  final List<_EditableSkillRow> _existingSkills = [];

  // Media state (blob URLs returned from Azure storage, plus optional memory bytes for instant preview)
  String? _iconBlobUrl;
  Uint8List? _iconBytes;

  String? _bannerBlobUrl;
  Uint8List? _bannerBytes;

  String? _coverBlobUrl;
  Uint8List? _coverBytes;

  String? _subCoverBlobUrl;
  Uint8List? _subCoverBytes;

  String? _uploadingTarget; // 'icon', 'banner', 'cover', 'subCover' or null
  bool _isLoadingDetails = false;
  bool _isSubmitting = false;
  bool _isAddingSkills = false;
  bool _skillsModified = false;
  String? _errorMessage;

  bool get isEditing => widget.categoryToEdit != null;

  @override
  void initState() {
    super.initState();
    final cat = widget.categoryToEdit;

    _nameCtrl = TextEditingController(text: cat?.name ?? '');
    _mccCtrl = TextEditingController(text: cat?.mcc ?? '');

    _iconBlobUrl = cat?.iconUrl;
    _bannerBlobUrl = cat?.bannerUrl;
    _coverBlobUrl = cat?.cover;
    _subCoverBlobUrl = cat?.subCover;

    _populateDynamicLists(cat);

    if (isEditing) {
      _isLoadingDetails = true;
      Future.microtask(() => _loadFullCategoryDetails(cat!.id));
    }
  }

  void _populateDynamicLists(AdminCategoryItem? cat) {
    for (final c in _serviceControllers) {
      c.dispose();
    }
    _serviceControllers.clear();

    for (final c in _skillControllers) {
      c.dispose();
    }
    _skillControllers.clear();

    if (cat != null && cat.marketingServiceList.isNotEmpty) {
      for (final s in cat.marketingServiceList) {
        _serviceControllers.add(TextEditingController(text: s));
      }
    } else if (!isEditing) {
      _serviceControllers.add(TextEditingController());
    }

    if (!isEditing) {
      if (cat != null && cat.skills.isNotEmpty) {
        for (final sk in cat.skills) {
          _skillControllers.add(TextEditingController(text: sk));
        }
      } else {
        _skillControllers.add(TextEditingController());
      }
    }
  }

  Future<void> _loadFullCategoryDetails(String id) async {
    try {
      final vm = ref.read(adminCategoriesViewModelProvider.notifier);
      final results = await Future.wait([
        vm.getCategoryDetails(id),
        vm.getCategorySkills(id),
      ]);
      final fullCat = results[0] as AdminCategoryItem?;
      final skills = results[1] as List<AdminCategorySkill>;

      if (!mounted) return;
      setState(() {
        if (fullCat != null) {
          _nameCtrl.text = fullCat.name;
          _mccCtrl.text = fullCat.mcc ?? '';
          _iconBlobUrl = fullCat.iconUrl;
          _bannerBlobUrl = fullCat.bannerUrl;
          _coverBlobUrl = fullCat.cover;
          _subCoverBlobUrl = fullCat.subCover;
          _populateDynamicLists(fullCat);
        }
        for (final row in _existingSkills) {
          row.controller.dispose();
        }
        _existingSkills
          ..clear()
          ..addAll(
            skills.map(
              (s) => _EditableSkillRow(id: s.id, originalName: s.name),
            ),
          );
        _isLoadingDetails = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingDetails = false;
        _errorMessage =
            'Failed to load category details: ${_extractErrorMessage(e)}';
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _mccCtrl.dispose();

    for (final c in _serviceControllers) {
      c.dispose();
    }
    for (final c in _skillControllers) {
      c.dispose();
    }
    for (final row in _existingSkills) {
      row.controller.dispose();
    }
    super.dispose();
  }

  void _addServiceField({int? insertAfterIndex}) {
    setState(() {
      final ctrl = TextEditingController();
      if (insertAfterIndex != null &&
          insertAfterIndex < _serviceControllers.length) {
        _serviceControllers.insert(insertAfterIndex + 1, ctrl);
      } else {
        _serviceControllers.add(ctrl);
      }
    });
  }

  void _removeServiceField(int index) {
    setState(() {
      _serviceControllers[index].dispose();
      _serviceControllers.removeAt(index);
    });
  }

  void _addSkillField({int? insertAfterIndex}) {
    setState(() {
      final ctrl = TextEditingController();
      if (insertAfterIndex != null &&
          insertAfterIndex < _skillControllers.length) {
        _skillControllers.insert(insertAfterIndex + 1, ctrl);
      } else {
        _skillControllers.add(ctrl);
      }
    });
  }

  void _removeSkillField(int index) {
    setState(() {
      _skillControllers[index].dispose();
      _skillControllers.removeAt(index);
    });
  }

  Future<void> _saveExistingSkill(int index) async {
    final row = _existingSkills[index];
    final newName = row.controller.text.trim();
    if (newName.isEmpty) {
      setState(() => _errorMessage = 'Skill name cannot be empty.');
      return;
    }

    setState(() {
      row.isSaving = true;
      _errorMessage = null;
    });

    try {
      final updated = await ref
          .read(adminCategoriesViewModelProvider.notifier)
          .updateCategorySkill(row.id, newName);
      if (!mounted) return;
      setState(() {
        row.originalName = updated.name;
        row.controller.text = updated.name;
        row.isSaving = false;
        _skillsModified = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        row.isSaving = false;
        _errorMessage = _extractErrorMessage(e);
      });
    }
  }

  Future<void> _deleteExistingSkill(int index) async {
    final row = _existingSkills[index];
    setState(() {
      row.isDeleting = true;
      _errorMessage = null;
    });

    try {
      await ref
          .read(adminCategoriesViewModelProvider.notifier)
          .deleteCategorySkill(row.id);
      if (!mounted) return;
      setState(() {
        row.controller.dispose();
        _existingSkills.removeAt(index);
        _skillsModified = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        row.isDeleting = false;
        _errorMessage = _extractErrorMessage(e);
      });
    }
  }

  Future<void> _addNewSkillsNow() async {
    final categoryId = widget.categoryToEdit?.id;
    if (categoryId == null) return;

    final newSkills = _skillControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (newSkills.isEmpty) return;

    setState(() {
      _isAddingSkills = true;
      _errorMessage = null;
    });

    try {
      final added = await ref
          .read(adminCategoriesViewModelProvider.notifier)
          .addCategorySkills(categoryId, newSkills);
      if (!mounted) return;
      setState(() {
        for (final c in _skillControllers) {
          c.dispose();
        }
        _skillControllers.clear();
        for (final s in added) {
          if (!_existingSkills.any((row) => row.id == s.id)) {
            _existingSkills.add(
              _EditableSkillRow(id: s.id, originalName: s.name),
            );
          }
        }
        _isAddingSkills = false;
        _skillsModified = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isAddingSkills = false;
        _errorMessage = _extractErrorMessage(e);
      });
    }
  }

  Future<void> _closeDialog() async {
    if (_skillsModified) {
      await ref.read(adminCategoriesViewModelProvider.notifier).refresh();
    }
    if (mounted) {
      Navigator.of(context).pop(_skillsModified);
    }
  }

  Future<void> _pickAndUploadMedia(String target) async {
    setState(() {
      _uploadingTarget = target;
      _errorMessage = null;
    });

    try {
      final uploaded = await FileUploadHelper().pickAndUploadSingleFile(
        folder: StorageFolder.categories,
        type: FileType.image,
      );

      if (uploaded != null) {
        setState(() {
          if (target == 'icon') {
            _iconBlobUrl = uploaded.blobUrl;
            _iconBytes = uploaded.bytes;
          } else if (target == 'banner') {
            _bannerBlobUrl = uploaded.blobUrl;
            _bannerBytes = uploaded.bytes;
          } else if (target == 'cover') {
            _coverBlobUrl = uploaded.blobUrl;
            _coverBytes = uploaded.bytes;
          } else if (target == 'subCover') {
            _subCoverBlobUrl = uploaded.blobUrl;
            _subCoverBytes = uploaded.bytes;
          }
        });
      }
    } catch (e) {
      debugPrint('Error uploading $target: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to upload $target image: $e';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _uploadingTarget = null);
      }
    }
  }

  String _extractErrorMessage(dynamic error) {
    if (error is DioException) {
      final responseData = error.response?.data;
      if (responseData is Map<String, dynamic>) {
        if (responseData['errors'] is List &&
            (responseData['errors'] as List).isNotEmpty) {
          return (responseData['errors'] as List).join('\n');
        }
        if (responseData['message'] != null) {
          if (responseData['message'] is List) {
            return (responseData['message'] as List).join('\n');
          }
          return responseData['message'].toString();
        }
        if (responseData['error'] != null) {
          return responseData['error'].toString();
        }
      } else if (responseData is String && responseData.isNotEmpty) {
        return responseData;
      }
      if (error.message != null && error.message!.isNotEmpty) {
        return error.message!;
      }
    }
    return error.toString().replaceAll('Exception: ', '');
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final services = _serviceControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final skills = _skillControllers
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final request = AdminCategoryRequest(
      name: _nameCtrl.text.trim(),
      services: services,
      skills: skills,
      mcc: _mccCtrl.text.trim().isNotEmpty ? _mccCtrl.text.trim() : null,
      iconUrl: _iconBlobUrl,
      bannerUrl: _bannerBlobUrl,
      cover: _coverBlobUrl,
      subCover: _subCoverBlobUrl,
    );

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final vm = ref.read(adminCategoriesViewModelProvider.notifier);
      if (isEditing) {
        final categoryId = widget.categoryToEdit!.id;
        await vm.updateCategory(categoryId, request);

        // Persist any dirty existing skills via PUT /api/categories/update-skill/:skillId
        for (final row in _existingSkills) {
          final updatedName = row.controller.text.trim();
          if (row.isDirty && updatedName.isNotEmpty) {
            final updated = await vm.updateCategorySkill(row.id, updatedName);
            row.originalName = updated.name;
            _skillsModified = true;
          }
        }

        // Persist any pending new skills via POST /api/categories/add-skill/:categoryId
        if (skills.isNotEmpty) {
          await vm.addCategorySkills(categoryId, skills);
          _skillsModified = true;
        }

        if (_skillsModified) {
          await vm.refresh();
        }
      } else {
        await vm.createCategory(request);
      }

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded,
                    color: Colors.white, size: 20),
                const SizedBox(width: 10),
                Text(
                  isEditing
                      ? 'Category "${request.name}" updated successfully!'
                      : 'Category "${request.name}" created successfully!',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
        );
      }
    } catch (e) {
      final err = _extractErrorMessage(e);
      setState(() {
        _isSubmitting = false;
        _errorMessage = err;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 860),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.12),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 16, 16),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.primaryNew.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.category_rounded,
                        color: AppColors.primaryNew,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEditing ? 'Edit Category' : 'Add Category',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close,
                          size: 20, color: Color(0xFF6B7280)),
                      onPressed: _closeDialog,
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // Scrollable Form
              Flexible(
                child: _isLoadingDetails
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 80),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primaryNew,
                          ),
                        ),
                      )
                    : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Error Alert Banner
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFFECACA)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded,
                                    size: 18, color: Color(0xFFDC2626)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF991B1B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],

                        // 1. Name
                        const Text(
                          'Name *',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: InputDecoration(
                            hintText:
                                'e.g. Home Cleaning, Plumbing, IT Consulting',
                            hintStyle: const TextStyle(
                                fontSize: 12.5, color: Color(0xFF9CA3AF)),
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 11),
                            filled: true,
                            fillColor: const Color(0xFFF9FAFB),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: Color(0xFFE5E7EB)),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide:
                                  const BorderSide(color: AppColors.primaryNew),
                            ),
                          ),
                          style: const TextStyle(fontSize: 13),
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Category name is required';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        // 2. Dynamic Service Fields (Pic 5)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Service',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _addServiceField(),
                              icon: const Icon(Icons.add,
                                  size: 14, color: AppColors.primaryNew),
                              label: const Text('Add Item',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.primaryNew)),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (_serviceControllers.isEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: const Color(0xFFE5E7EB)),
                            ),
                            child: const Text(
                              'No services added. Click "+ Add Item" to add one.',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF9CA3AF)),
                            ),
                          ),
                        ...List.generate(_serviceControllers.length, (idx) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 38,
                                    child: TextField(
                                      controller: _serviceControllers[idx],
                                      decoration: InputDecoration(
                                        hintText: 'service ${idx + 1}',
                                        hintStyle: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF9CA3AF)),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                        filled: true,
                                        fillColor: const Color(0xFFF9FAFB),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFE5E7EB)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFE5E7EB)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: AppColors.primaryNew),
                                        ),
                                      ),
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // "+" Button on the right (Pic 5)
                                InkWell(
                                  onTap: () => _addServiceField(
                                      insertAfterIndex: idx),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFFE5E7EB)),
                                    ),
                                    child: const Icon(Icons.add,
                                        size: 18, color: Color(0xFF374151)),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Tooltip(
                                  message: 'Remove service',
                                  child: InkWell(
                                    onTap: () => _removeServiceField(idx),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF2F2),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                            color: const Color(0xFFFECACA)),
                                      ),
                                      child: const Icon(Icons.close,
                                          size: 16, color: Color(0xFFDC2626)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 18),

                        // 3. Skills Section
                        // Create mode: dynamic fields sent as `skills: string[]`.
                        // Edit mode: relational CRUD via all-skills / add-skill / update-skill / delete-skill.
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isEditing
                                  ? 'Skills (${_existingSkills.length})'
                                  : 'Skills',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF374151),
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => _addSkillField(),
                              icon: const Icon(Icons.add,
                                  size: 14, color: AppColors.primaryNew),
                              label: Text(
                                isEditing ? 'Add New Skill' : 'Add Skill',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.primaryNew),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        if (isEditing) ...[
                          if (_existingSkills.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: const Color(0xFFE5E7EB)),
                              ),
                              child: const Text(
                                'No skills under this category yet. Click "+ Add New Skill" to add one.',
                                style: TextStyle(
                                    fontSize: 12, color: Color(0xFF9CA3AF)),
                              ),
                            ),
                          ...List.generate(_existingSkills.length, (idx) {
                            final row = _existingSkills[idx];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 38,
                                      child: TextField(
                                        controller: row.controller,
                                        onChanged: (_) => setState(() {}),
                                        decoration: InputDecoration(
                                          hintText: 'Skill name',
                                          hintStyle: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF9CA3AF)),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 12, vertical: 8),
                                          filled: true,
                                          fillColor: const Color(0xFFF9FAFB),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            borderSide: const BorderSide(
                                                color: Color(0xFFE5E7EB)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            borderSide: BorderSide(
                                              color: row.isDirty
                                                  ? AppColors.primaryNew
                                                  : const Color(0xFFE5E7EB),
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            borderSide: const BorderSide(
                                                color: AppColors.primaryNew),
                                          ),
                                        ),
                                        style: const TextStyle(fontSize: 12.5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Tooltip(
                                    message: 'Save skill name',
                                    child: InkWell(
                                      onTap: (row.isSaving ||
                                              row.isDeleting ||
                                              !row.isDirty)
                                          ? null
                                          : () => _saveExistingSkill(idx),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: row.isDirty
                                              ? AppColors.primaryNew
                                              : const Color(0xFFF3F4F6),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                            color: row.isDirty
                                                ? AppColors.primaryNew
                                                : const Color(0xFFE5E7EB),
                                          ),
                                        ),
                                        child: row.isSaving
                                            ? const Padding(
                                                padding: EdgeInsets.all(8),
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Colors.white,
                                                ),
                                              )
                                            : Icon(
                                                Icons.check,
                                                size: 16,
                                                color: row.isDirty
                                                    ? Colors.white
                                                    : const Color(0xFF9CA3AF),
                                              ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Tooltip(
                                    message: 'Delete skill',
                                    child: InkWell(
                                      onTap: (row.isSaving || row.isDeleting)
                                          ? null
                                          : () => _deleteExistingSkill(idx),
                                      borderRadius: BorderRadius.circular(6),
                                      child: Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFEF2F2),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          border: Border.all(
                                              color: const Color(0xFFFECACA)),
                                        ),
                                        child: row.isDeleting
                                            ? const Padding(
                                                padding: EdgeInsets.all(8),
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  color: Color(0xFFDC2626),
                                                ),
                                              )
                                            : const Icon(Icons.delete_outline,
                                                size: 16,
                                                color: Color(0xFFDC2626)),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          if (_skillControllers.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'New skills to add',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                                TextButton.icon(
                                  onPressed: _isAddingSkills
                                      ? null
                                      : _addNewSkillsNow,
                                  icon: _isAddingSkills
                                      ? const SizedBox(
                                          width: 12,
                                          height: 12,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2),
                                        )
                                      : const Icon(Icons.check_circle_outline,
                                          size: 14, color: AppColors.primaryNew),
                                  label: const Text(
                                    'Save New Skills',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.primaryNew,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                          ],
                        ] else if (_skillControllers.isEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: const Color(0xFFE5E7EB)),
                            ),
                            child: const Text(
                              'No skills added. Click "+ Add Skill" to add one.',
                              style: TextStyle(
                                  fontSize: 12, color: Color(0xFF9CA3AF)),
                            ),
                          ),
                        ],
                        ...List.generate(_skillControllers.length, (idx) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: SizedBox(
                                    height: 38,
                                    child: TextField(
                                      controller: _skillControllers[idx],
                                      decoration: InputDecoration(
                                        hintText: 'skill ${idx + 1}',
                                        hintStyle: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF9CA3AF)),
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                        filled: true,
                                        fillColor: const Color(0xFFF9FAFB),
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFE5E7EB)),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: Color(0xFFE5E7EB)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          borderSide: const BorderSide(
                                              color: AppColors.primaryNew),
                                        ),
                                      ),
                                      style: const TextStyle(fontSize: 12.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                // "+" Button on the right (Pic 5)
                                InkWell(
                                  onTap: () =>
                                      _addSkillField(insertAfterIndex: idx),
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
                                    width: 34,
                                    height: 34,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF3F4F6),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFFE5E7EB)),
                                    ),
                                    child: const Icon(Icons.add,
                                        size: 18, color: Color(0xFF374151)),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Tooltip(
                                  message: 'Remove skill',
                                  child: InkWell(
                                    onTap: () => _removeSkillField(idx),
                                    borderRadius: BorderRadius.circular(6),
                                    child: Container(
                                      width: 34,
                                      height: 34,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFEF2F2),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                            color: const Color(0xFFFECACA)),
                                      ),
                                      child: const Icon(Icons.close,
                                          size: 16, color: Color(0xFFDC2626)),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        const SizedBox(height: 18),

                        // 4. MCC Code
                        const Text(
                          'MCC Code',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF374151),
                          ),
                        ),
                        const SizedBox(height: 6),
                        SizedBox(
                          height: 38,
                          child: TextField(
                            controller: _mccCtrl,
                            decoration: InputDecoration(
                              hintText: 'e.g. 1711',
                              hintStyle: const TextStyle(
                                  fontSize: 12, color: Color(0xFF9CA3AF)),
                              contentPadding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              filled: true,
                              fillColor: const Color(0xFFF9FAFB),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: Color(0xFFE5E7EB)),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide:
                                    const BorderSide(color: Color(0xFFE5E7EB)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: const BorderSide(
                                    color: AppColors.primaryNew),
                              ),
                            ),
                            style: const TextStyle(fontSize: 12.5),
                          ),
                        ),

                        const SizedBox(height: 22),

                        // 5. Media Upload Section (Azure Blob File Picker - No Text URLs)
                        Row(
                          children: [
                            const Icon(Icons.cloud_upload_outlined,
                                size: 18, color: AppColors.primaryNew),
                            const SizedBox(width: 8),
                            const Text(
                              'Category Media (Upload from File Manager)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1F2937),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Pick image files directly from your computer. Files are securely uploaded to Azure Blob Storage.',
                          style: TextStyle(
                              fontSize: 11, color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 14),

                        // Media Cards Grid: Icon & Banner in first row, Cover & SubCover in second
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon Tile (1:1)
                            Expanded(
                              flex: 2,
                              child: _buildMediaTile(
                                label: 'Icon',
                                target: 'icon',
                                blobUrl: _iconBlobUrl,
                                memoryBytes: _iconBytes,
                                isSquare: true,
                                isUploading: _uploadingTarget == 'icon',
                                onClear: () {
                                  setState(() {
                                    _iconBlobUrl = null;
                                    _iconBytes = null;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            // Banner Tile (wide)
                            Expanded(
                              flex: 3,
                              child: _buildMediaTile(
                                label: 'Banner',
                                target: 'banner',
                                blobUrl: _bannerBlobUrl,
                                memoryBytes: _bannerBytes,
                                isSquare: false,
                                isUploading: _uploadingTarget == 'banner',
                                onClear: () {
                                  setState(() {
                                    _bannerBlobUrl = null;
                                    _bannerBytes = null;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Cover Tile
                            Expanded(
                              child: _buildMediaTile(
                                label: 'Cover Image',
                                target: 'cover',
                                blobUrl: _coverBlobUrl,
                                memoryBytes: _coverBytes,
                                isSquare: false,
                                isUploading: _uploadingTarget == 'cover',
                                onClear: () {
                                  setState(() {
                                    _coverBlobUrl = null;
                                    _coverBytes = null;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 14),
                            // SubCover Tile
                            Expanded(
                              child: _buildMediaTile(
                                label: 'SubCover Image',
                                target: 'subCover',
                                blobUrl: _subCoverBlobUrl,
                                memoryBytes: _subCoverBytes,
                                isSquare: false,
                                isUploading: _uploadingTarget == 'subCover',
                                onClear: () {
                                  setState(() {
                                    _subCoverBlobUrl = null;
                                    _subCoverBytes = null;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const Divider(height: 1, color: Color(0xFFE5E7EB)),

              // Footer Actions
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    SizedBox(
                      height: 40,
                      width: 140,
                      child: OutlinedButton(
                        onPressed: _isSubmitting || _uploadingTarget != null
                            ? null
                            : _closeDialog,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFD1D5DB)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          foregroundColor: const Color(0xFF374151),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    PrimaryButton(
                      label: isEditing ? 'Save Changes' : 'Create Category',
                      isLoading: _isSubmitting,
                      color: AppColors.primaryNew,
                      height: 40,
                      width: 140,
                      fontSize: 13,
                      onPressed: _isSubmitting ||
                              _isLoadingDetails ||
                              _uploadingTarget != null
                          ? null
                          : _submit,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaTile({
    required String label,
    required String target,
    required String? blobUrl,
    required Uint8List? memoryBytes,
    required bool isSquare,
    required bool isUploading,
    required VoidCallback onClear,
  }) {
    final hasImage =
        (memoryBytes != null && memoryBytes.isNotEmpty) ||
        (blobUrl != null && blobUrl.isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF4B5563),
          ),
        ),
        const SizedBox(height: 6),
        InkWell(
          onTap: isUploading ? null : () => _pickAndUploadMedia(target),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            height: isSquare ? 90 : 80,
            width: double.infinity,
            decoration: BoxDecoration(
              color: hasImage
                  ? Colors.white
                  : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasImage
                    ? const Color(0xFFCBD5E1)
                    : const Color(0xFFE2E8F0),
                style: hasImage ? BorderStyle.solid : BorderStyle.solid,
              ),
            ),
            child: isUploading
                ? const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.primaryNew,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Uploading...',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.primaryNew,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )
                : hasImage
                    ? Stack(
                        children: [
                          Positioned.fill(
                            child: CategoryBlobImage(
                              blobUrl: blobUrl,
                              memoryBytes: memoryBytes,
                              borderRadius: BorderRadius.circular(7),
                              fit: BoxFit.cover,
                            ),
                          ),
                          // Overlay Action Buttons
                          Positioned(
                            top: 4,
                            right: 4,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => _pickAndUploadMedia(target),
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Icon(
                                      Icons.edit,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: onClear,
                                  borderRadius: BorderRadius.circular(4),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red.withValues(alpha: 0.8),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: const Icon(
                                      Icons.delete_outline,
                                      size: 13,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      )
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 24,
                              color: Colors.grey.shade500,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Pick from File Manager',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
          ),
        ),
      ],
    );
  }
}
