import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
typedef PostRow = Map<String, dynamic>;
const supabaseUrl = 'https://lmykgjztbiexeqfearnh.supabase.co';
const supabaseKey = 'sb_publishable_ZK_unVhdYSIoCQVS37bM7g_WfFz2eqx';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );
  runApp(const CloudFeedApp());
}
class CloudFeedApp extends StatelessWidget {
  const CloudFeedApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cloud Feed',
      theme: ThemeData.dark(useMaterial3: true),
      home: const FeedScreen(),
    );
  }
}
class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});
  @override
  State<FeedScreen> createState() => _FeedScreenState();
}
class _FeedScreenState extends State<FeedScreen> {
  final _client = Supabase.instance.client;
  List<PostRow> _posts = [];
  bool _loading = true;
  String? _error;
  @override
  void initState() {
    super.initState();
    _loadPosts();
  }
  Future<void> _loadPosts() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _client
          .from('posts')
          .select()
          .order('created_at', ascending: false)
          .timeout(const Duration(seconds: 12));
      if (!mounted) return;
      setState(() {
        _posts = (data as List).map((e) => PostRow.from(e as Map)).toList();
        _loading = false;
      });
    } catch (e) {
      debugPrint('Supabase load error: $e');
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }
  void _showError(Object e) {
    debugPrint('Supabase action error: $e');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
  Future<void> _openEditor({PostRow? existing}) async {
    final titleCtrl = TextEditingController(text: existing?['title'] ?? '');
    final bodyCtrl = TextEditingController(text: existing?['body'] ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          MediaQuery.of(ctx).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bodyCtrl,
              decoration: const InputDecoration(labelText: 'Content'),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(existing == null ? 'Publish' : 'Update'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || titleCtrl.text.trim().isEmpty) return;
    try {
      if (existing == null) {
        await _client.from('posts').insert({
          'title': titleCtrl.text.trim(),
          'body': bodyCtrl.text.trim(),
        }).timeout(const Duration(seconds: 12));
      } else {
        await _client
            .from('posts')
            .update({
              'title': titleCtrl.text.trim(),
              'body': bodyCtrl.text.trim(),
            })
            .eq('id', existing['id'])
            .timeout(const Duration(seconds: 12));
      }
      await _loadPosts();
    } catch (e) {
      _showError(e);
    }
  }
  Future<void> _deletePost(String id) async {
    try {
      await _client
          .from('posts')
          .delete()
          .eq('id', id)
          .timeout(const Duration(seconds: 12));
      await _loadPosts();
    } catch (e) {
      _showError(e);
    }
  }
  @override
  Widget build(BuildContext context) {
    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_error != null) {
      content = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _error!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loadPosts,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else if (_posts.isEmpty) {
      content = ListView(
        children: const [
          SizedBox(height: 180),
          Center(child: Text('No posts yet. Tap New post.')),
        ],
      );
    } else {
      content = ListView.builder(
        itemCount: _posts.length,
        itemBuilder: (_, i) {
          final p = _posts[i];
          return ListTile(
            title: Text(p['title'] ?? ''),
            subtitle: Text(p['body'] ?? ''),
            onTap: () => _openEditor(existing: p),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deletePost(p['id']),
            ),
          );
        },
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Cloud Feed')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('New post'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadPosts,
        child: content,
      ),
    );
  }
}
