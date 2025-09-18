import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:html_editor_enhanced/html_editor.dart';
import 'package:image_picker/image_picker.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:io';

import '../providers/posts_provider.dart';
import '../providers/auth_provider.dart';
import '../services/gemini_service.dart';

class EditPostScreen extends StatefulWidget {
  final String postId;

  const EditPostScreen({Key? key, required this.postId}) : super(key: key);

  @override
  State<EditPostScreen> createState() => _EditPostScreenState();
}

class _EditPostScreenState extends State<EditPostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _tagController = TextEditingController();
  final HtmlEditorController _htmlController = HtmlEditorController();
  
  List<String> _tags = [];
  String _featuredImage = '';
  File? _imageFile;
  bool _isLoading = true;
  bool _isSaving = false;
  Map<String, dynamic>? _post;

  // AI-related state
  bool _aiLoading = false;
  List<String> _titleSuggestions = [];
  bool _showTitleSuggestions = false;
  String _aiContent = '';
  bool _showAiContent = false;

  @override
  void initState() {
    super.initState();
    GeminiService.initialize();
    _loadPost();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  Future<void> _loadPost() async {
    final postsProvider = context.read<PostsProvider>();
    final post = await postsProvider.getPost(widget.postId);
    
    if (mounted) {
      setState(() {
        _post = post;
        _isLoading = false;
        if (post != null) {
          _titleController.text = post['title'] ?? '';
          _tags = List<String>.from(post['tags'] ?? []);
          _featuredImage = post['featuredImage'] ?? '';
          _htmlController.setText(post['content'] ?? '');
        }
      });
    }
  }

  Future<void> _generateTitleSuggestions() async {
    final content = await _htmlController.getText();
    if (content.length < 10) {
      Fluttertoast.showToast(
        msg: 'Please write some content first (at least 10 characters)',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    setState(() {
      _aiLoading = true;
    });

    try {
      final suggestions = await GeminiService.generateTitleSuggestions(content);
      setState(() {
        _titleSuggestions = suggestions;
        _showTitleSuggestions = true;
        _aiLoading = false;
      });
      Fluttertoast.showToast(
        msg: 'Title suggestions generated!',
        toastLength: Toast.LENGTH_SHORT,
      );
    } catch (e) {
      setState(() {
        _aiLoading = false;
      });
      Fluttertoast.showToast(
        msg: 'Failed to generate title suggestions: $e',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  Future<void> _generateContent() async {
    if (_titleController.text.length < 3) {
      Fluttertoast.showToast(
        msg: 'Please enter a title first (at least 3 characters)',
        toastLength: Toast.LENGTH_SHORT,
      );
      return;
    }

    setState(() {
      _aiLoading = true;
    });

    try {
      final content = await GeminiService.generateContent(
        _titleController.text,
        _titleController.text, // Using title as topic for now
        _tags,
      );
      setState(() {
        _aiContent = content;
        _showAiContent = true;
        _aiLoading = false;
      });
      Fluttertoast.showToast(
        msg: 'Content generated successfully!',
        toastLength: Toast.LENGTH_SHORT,
      );
    } catch (e) {
      setState(() {
        _aiLoading = false;
      });
      Fluttertoast.showToast(
        msg: 'Failed to generate content: $e',
        toastLength: Toast.LENGTH_SHORT,
      );
    }
  }

  void _addTag() {
    final tag = _tagController.text.trim().toLowerCase();
    if (tag.isNotEmpty && !_tags.contains(tag)) {
      setState(() {
        _tags.add(tag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
        _featuredImage = pickedFile.path;
      });
    }
  }

  Future<void> _savePost() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final content = await _htmlController.getText();
      if (content.isEmpty) {
        Fluttertoast.showToast(
          msg: 'Please add some content to your post',
          toastLength: Toast.LENGTH_SHORT,
        );
        setState(() {
          _isSaving = false;
        });
        return;
      }

      final postData = {
        'title': _titleController.text,
        'content': content,
        'tags': _tags,
        'featuredImage': _featuredImage,
      };

      final postsProvider = context.read<PostsProvider>();
      final success = await postsProvider.updatePost(widget.postId, postData);

      if (success) {
        Fluttertoast.showToast(
          msg: 'Post updated successfully!',
          toastLength: Toast.LENGTH_SHORT,
        );
        if (mounted) {
          context.go('/dashboard');
        }
      } else {
        Fluttertoast.showToast(
          msg: 'Failed to update post. Please try again.',
          toastLength: Toast.LENGTH_SHORT,
        );
      }
    } catch (e) {
      Fluttertoast.showToast(
        msg: 'Error updating post: $e',
        toastLength: Toast.LENGTH_SHORT,
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_post == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Post Not Found'),
        ),
        body: const Center(
          child: Text('Post not found'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Post'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _savePost,
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Post Title',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // AI Buttons
                  if (GeminiService.isAvailable) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _aiLoading ? null : _generateTitleSuggestions,
                            icon: _aiLoading ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ) : const Icon(Icons.auto_awesome),
                            label: Text(_aiLoading ? 'Generating...' : '🤖 Suggest Titles'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: _aiLoading ? null : _generateContent,
                            icon: _aiLoading ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ) : const Icon(Icons.auto_awesome),
                            label: Text(_aiLoading ? 'Writing...' : '🤖 Generate Content'),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.orange[600], size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'AI features are disabled. Configure your Gemini API key to enable AI content generation.',
                              style: TextStyle(
                                color: Colors.orange[600],
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),

                  // Featured Image
                  const Text('Featured Image (Optional)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.upload),
                        label: const Text('Upload Image'),
                      ),
                      if (_imageFile != null) ...[
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Image selected: ${_imageFile!.path.split('/').last}',
                            style: const TextStyle(fontSize: 12, color: Colors.green),
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            setState(() {
                              _imageFile = null;
                              _featuredImage = '';
                            });
                          },
                          icon: const Icon(Icons.close, color: Colors.red),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Tags
                  const Text('Tags', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _tags.map((tag) => Chip(
                      label: Text(tag),
                      onDeleted: () => _removeTag(tag),
                      deleteIcon: const Icon(Icons.close, size: 16),
                    )).toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _tagController,
                          decoration: const InputDecoration(
                            labelText: 'Add Tag',
                            border: OutlineInputBorder(),
                          ),
                          onFieldSubmitted: (_) => _addTag(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _addTag,
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Content Editor
                  const Text('Content', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: HtmlEditor(
                      controller: _htmlController,
                      htmlEditorOptions: const HtmlEditorOptions(
                        hint: 'Write your content here...',
                        shouldEnsureVisible: true,
                        initialText: '',
                      ),
                      htmlToolbarOptions: const HtmlToolbarOptions(
                        toolbarPosition: ToolbarPosition.aboveEditor,
                        toolbarType: ToolbarType.nativeScrollable,
                        defaultToolbarButtons: [
                          StyleButtons(),
                          FontSettingButtons(fontSizeUnit: false),
                          FontButtons(clearAll: false),
                          ColorButtons(),
                          ListButtons(listStyles: false),
                          ParagraphButtons(textDirection: false, lineHeight: false, caseConverter: false),
                          InsertButtons(video: false, audio: false, table: true, hr: false, otherFile: false),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Title Suggestions Dialog
          if (_showTitleSuggestions)
            AlertDialog(
              title: const Text('🤖 AI Title Suggestions'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: _titleSuggestions.map((title) => ListTile(
                  title: Text(title),
                  onTap: () {
                    setState(() {
                      _titleController.text = title;
                      _showTitleSuggestions = false;
                    });
                  },
                )).toList(),
              ),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _showTitleSuggestions = false),
                  child: const Text('Close'),
                ),
              ],
            ),

          // AI Content Dialog
          if (_showAiContent)
            AlertDialog(
              title: const Text('🤖 AI Generated Content'),
              content: SizedBox(
                width: double.maxFinite,
                height: 300,
                child: SingleChildScrollView(
                  child: Text(_aiContent),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => setState(() => _showAiContent = false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    _htmlController.setText(_aiContent);
                    setState(() => _showAiContent = false);
                  },
                  child: const Text('Use This Content'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
