import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/editor_provider.dart';
import '../widgets/text_editor_widget.dart';
import '../widgets/find_replace_dialog.dart';
import '../widgets/compilation_output.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  @override
  void initState() {
    super.initState();
    // Initialize syntax highlighting
    SyntaxHighlighter.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Consumer<EditorProvider>(
          builder: (context, provider, child) {
            final file = provider.currentFile;
            return Text(file?.name ?? 'Kotlin Text Editor');
          },
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.folder_open),
            onPressed: _openFile,
          ),
          IconButton(
            icon: Icon(Icons.save),
            onPressed: () => context.read<EditorProvider>().saveCurrentFile(),
          ),
          IconButton(
            icon: Icon(Icons.search),
            onPressed: _showFindReplace,
          ),
          Consumer<EditorProvider>(
            builder: (context, provider, child) {
              final file = provider.currentFile;
              if (file?.isKotlinFile ?? false) {
                return IconButton(
                  icon: provider.isCompiling 
                    ? CircularProgressIndicator(strokeWidth: 2)
                    : Icon(Icons.play_arrow),
                  onPressed: provider.isCompiling 
                    ? null 
                    : () => provider.compileCurrentFile(),
                );
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: TextEditorWidget(),
          ),
          Consumer<EditorProvider>(
            builder: (context, provider, child) {
              return Container(
                height: 40,
                padding: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  children: [
                    Text('Words: ${provider.wordCount}'),
                    SizedBox(width: 20),
                    Text('Characters: ${provider.charCount}'),
                    Spacer(),
                    if (provider.currentFile?.isModified ?? false)
                      Icon(Icons.circle, size: 8, color: Colors.orange),
                  ],
                ),
              );
            },
          ),
          CompilationOutput(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewFile,
        child: Icon(Icons.add),
      ),
    );
  }

  void _openFile() async {
    // Implement file picker logic
  }

  void _createNewFile() async {
    // Implement new file dialog
  }

  void _showFindReplace() {
    showDialog(
      context: context,
      builder: (context) => FindReplaceDialog(),
    );
  }
}