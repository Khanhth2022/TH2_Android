import 'package:flutter/material.dart';
import '../models/note_model.dart';
import '../services/note_storage_service.dart';

class DetailScreen extends StatefulWidget {
  final Note? note; // null = tạo mới, not null = chỉnh sửa

  const DetailScreen({Key? key, this.note}) : super(key: key);

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final NoteStorageService _storageService = NoteStorageService();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  bool _isNewNote = true;
  late String _noteId;
  bool _isExiting = false;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _isNewNote = false;
      _noteId = widget.note!.id;
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
    } else {
      _noteId = DateTime.now().millisecondsSinceEpoch.toString();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  /// Lưu ghi chú và thoát màn hình một cách an toàn
  Future<void> _saveAndExit() async {
    if (_isExiting) return;
    _isExiting = true;

    final title = _titleController.text.trim();
    final content = _contentController.text.trim();

    // Nếu là ghi chú mới và không có nội dung, hoặc ghi chú cũ không thay đổi -> thoát ngay
    final isUnchanged = !_isNewNote && widget.note?.title == title && widget.note?.content == content;
    final isEmptyNewNote = _isNewNote && title.isEmpty && content.isEmpty;

    if (isUnchanged || isEmptyNewNote) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final noteToSave = Note(
      id: _noteId,
      title: title,
      content: content,
      createdAt: widget.note?.createdAt ?? DateTime.now(),
    );

    // **Đảm bảo lưu hoàn tất trước khi thoát**
    if (_isNewNote) {
      await _storageService.addNote(noteToSave);
    } else {
      await _storageService.updateNote(noteToSave);
    }

    // Trả về đối tượng Note để màn hình chính cập nhật UI
    if (mounted) {
      Navigator.pop(context, noteToSave);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // Chặn pop mặc định để xử lý lưu
      onPopInvoked: (didPop) {
        if (!didPop) {
          _saveAndExit();
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: _saveAndExit, // Gọi hàm lưu và thoát an toàn
          ),
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Text(
                  'Tự động lưu',
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'Tiêu đề',
                    hintStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey),
                    border: InputBorder.none,
                  ),
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87),
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 8),
                Container(height: 1, color: Colors.grey[300]),
                const SizedBox(height: 16),
                Expanded(
                  child: TextField(
                    controller: _contentController,
                    decoration: const InputDecoration(
                      hintText: 'Nội dung ghi chú...',
                      hintStyle: TextStyle(fontSize: 16, color: Colors.grey),
                      border: InputBorder.none,
                    ),
                    style: const TextStyle(fontSize: 16, color: Colors.black87, height: 1.5),
                    maxLines: null,
                    expands: true,
                    keyboardType: TextInputType.multiline,
                    textCapitalization: TextCapitalization.sentences,
                    textAlignVertical: TextAlignVertical.top,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
