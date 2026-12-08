import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

Future<List<PlatformFile>?> showFileTypePickerDialog(
  BuildContext context, {
  bool isMultipleFile = false,
}) async {
  return await showDialog<List<PlatformFile>>(
    context: context,
    builder: (context) =>
        FileTypeSelectionDialog(isMultipleFile: isMultipleFile),
  );
}

class FileTypeSelectionDialog extends StatelessWidget {
  final bool isMultipleFile;

  const FileTypeSelectionDialog({super.key, this.isMultipleFile = false});

  Future<void> _pickFile(
    BuildContext context,
    FileType type,
    List<String>? extensions,
  ) async {
    final result = await FilePicker.pickFiles(
      type: type,
      allowedExtensions: extensions,
      allowMultiple: isMultipleFile,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;

    if (context.mounted) {
      Navigator.of(context).pop(result.files);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Select File Type'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.image, color: Colors.blue),
            title: const Text('Image Only'),
            subtitle: const Text('JPG, JPEG, PNG'),
            onTap: () => _pickFile(context, FileType.image, null),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf, color: Colors.red),
            title: const Text('Document Only'),
            subtitle: const Text('PDF, DOC, DOCX'),
            onTap: () =>
                _pickFile(context, FileType.custom, ['pdf', 'doc', 'docx']),
          ),
        ],
      ),
    );
  }
}
