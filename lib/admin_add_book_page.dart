
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAddBookPage extends StatefulWidget {
  const AdminAddBookPage({super.key});

  @override
  State<AdminAddBookPage> createState() => _AdminAddBookPageState();
}

class _AdminAddBookPageState extends State<AdminAddBookPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _categories = [
    'Pali Books',
    'Buddhist Studies',
    'English Books',
    'Research Papers',
  ];

  String _category = 'Pali Books';
  PlatformFile? _pdfFile;
  Uint8List? _pdfBytes;
  bool _loading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickPdf() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (file == null) return;

      final fileLength = await file.length();

      if (fileLength == null || fileLength == 0) {
        throw Exception('PDF ဖိုင်ကို ဖတ်မရပါ။');
      }

      if (fileLength > 50 * 1024 * 1024) {
        throw Exception('PDF ဖိုင်သည် 50 MB ထက် မကြီးရပါ။');
      }

      final bytes = await file.readAsBytes();

      if (!mounted) return;

      setState(() {
        _pdfFile = file;
        _pdfBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('PDF ရွေးချယ်မှု မအောင်မြင်ပါ: $e')),
      );
    }
  }

  Future<void> _saveBook() async {
    if (!_formKey.currentState!.validate()) return;

    if (_pdfFile == null || _pdfBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PDF ဖိုင်ကို အရင်ရွေးချယ်ပါ။'),
        ),
      );
      return;
    }

    setState(() => _loading = true);

    String? uploadedPath;

    try {
      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;

      if (user == null) {
        throw Exception('အရင် Login ဝင်ပေးပါ။');
      }

      final safeName = _pdfFile!.name.replaceAll(
        RegExp(r'[^A-Za-z0-9._-]'),
        '_',
      );

      uploadedPath =
          '${user.id}/${DateTime.now().microsecondsSinceEpoch}_$safeName';

      // Step 1: Upload PDF to the librarian's own folder.
      await supabase.storage.from('books').uploadBinary(
        uploadedPath,
        _pdfBytes!,
        fileOptions: const FileOptions(
          contentType: 'application/pdf',
          upsert: false,
        ),
      );

      // Step 2: Save book information through the RPC.
      // p_pdf_url temporarily carries the Storage Path.
      await supabase.rpc(
        'librarian_save_draft',
        params: {
          'p_title': _titleController.text.trim(),
          'p_author': _authorController.text.trim(),
          'p_category': _category,
          'p_description': _descriptionController.text.trim(),
          'p_pdf_url': uploadedPath,
          'p_submit': true,
          'p_book_id': null,
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'စာအုပ်ကို Editor ထံ စစ်ဆေးရန် အောင်မြင်စွာ ပေးပို့ပြီးပါပြီ။',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      // Remove uploaded PDF if database saving fails.
      if (uploadedPath != null) {
        try {
          await Supabase.instance.client.storage
              .from('books')
              .remove([uploadedPath]);
        } catch (_) {
          // Keep the original error message.
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('သိမ်းဆည်းမှု မအောင်မြင်ပါ: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit New Book'),
        backgroundColor: const Color(0xFF174B3A),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.library_add,
                size: 60,
                color: Color(0xFF174B3A),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Book Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'စာအုပ်အမည် ဖြည့်ပါ။'
                        : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Author',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'စာရေးသူအမည် ဖြည့်ပါ။'
                        : null,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 20),

              OutlinedButton.icon(
                onPressed: _loading ? null : _pickPdf,
                icon: const Icon(Icons.picture_as_pdf),
                label: Text(
                  _pdfFile == null
                      ? 'Choose PDF File'
                      : _pdfFile!.name,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'PDF ဖိုင်အရွယ်အစား 50 MB အထိ',
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _loading ? null : _saveBook,
                icon: const Icon(Icons.send),
                label: Text(
                  _loading
                      ? 'Uploading...'
                      : 'Submit to Editor',
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF174B3A),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
