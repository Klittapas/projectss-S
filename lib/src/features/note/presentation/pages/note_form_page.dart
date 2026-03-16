import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/di/locator.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/note_repository.dart';

@RoutePage()
class NoteFormPage extends ConsumerStatefulWidget {
  const NoteFormPage({super.key, this.initialNote});

  final Note? initialNote;

  @override
  ConsumerState<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends ConsumerState<NoteFormPage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _textController = TextEditingController();
  final _summaryController = TextEditingController();
  final _picker = ImagePicker();

  String? _imagePath;
  bool _isSummarizing = false;
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      lowerBound: 0.95,
      upperBound: 1.0,
    )..forward();

    final note = widget.initialNote;
    if (note != null) {
      _titleController.text = note.title;
      _textController.text = note.rawText;
      _summaryController.text = note.aiSummary ?? '';
      _imagePath = note.imagePath;
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _titleController.dispose();
    _textController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  Future<void> _pickImageAndRecognizeText() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    setState(() {
      _imagePath = image.path;
    });

    final inputImage = InputImage.fromFilePath(image.path);
    final recognizer = TextRecognizer();
    final recognizedText = await recognizer.processImage(inputImage);
    await recognizer.close();

    setState(() {
      _textController.text = recognizedText.text;
    });
  }

  Future<void> _summarizeWithAi() async {
    if (_textController.text.trim().isEmpty) return;
    setState(() {
      _isSummarizing = true;
    });

    try {
      final repository = locator<NoteRepository>();
      final result =
          await repository.summarizeWithAi(_textController.text.trim());

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('สรุปข้อความไม่สำเร็จ: ${failure.message}'),
            ),
          );
        },
        (summary) {
          setState(() {
            _summaryController.text = summary;
          });
        },
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSummarizing = false;
        });
      }
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final note = Note(
      id: widget.initialNote?.id,
      title: _titleController.text.trim(),
      rawText: _textController.text.trim(),
      aiSummary:
          _summaryController.text.trim().isEmpty ? null : _summaryController.text,
      imagePath: _imagePath,
      createdAt: widget.initialNote?.createdAt ?? now,
    );

    Navigator.of(context).pop(note);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('เพิ่ม / แก้ไขโน้ต'),
      ),
      body: AnimatedBuilder(
        animation: _animController,
        builder: (context, child) {
          return Transform.scale(
            scale: _animController.value,
            child: child,
          );
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'หัวข้อ',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'กรุณากรอกหัวข้อ';
                          }
                          if (value.trim().length < 3) {
                            return 'ความยาวอย่างน้อย 3 ตัวอักษร';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _pickImageAndRecognizeText,
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('ถ่ายรูป & แปลงเป็นข้อความ'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _textController,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'ข้อความจากรูป / ข้อความดิบ',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'กรุณากรอกข้อความ';
                          }
                          if (value.trim().length < 10) {
                            return 'ความยาวอย่างน้อย 10 ตัวอักษร';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _isSummarizing ? null : _summarizeWithAi,
                              icon: _isSummarizing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : const Icon(Icons.auto_awesome),
                              label: const Text('สรุปข้อความด้วย AI'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _summaryController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'สรุปข้อความ (จาก AI หรือแก้เอง)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _save,
                          child: const Text('บันทึกโน้ต'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


