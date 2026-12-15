import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_operations.dart';

class AdminWebsiteTipsPage extends StatefulWidget {
  const AdminWebsiteTipsPage({
    super.key,
    required this.client,
    required this.canEdit,
  });
  final SupabaseClient client;
  final bool canEdit;

  @override
  State<AdminWebsiteTipsPage> createState() => _AdminWebsiteTipsPageState();
}

class _AdminWebsiteTipsPageState extends State<AdminWebsiteTipsPage> {
  List<Map<String, dynamic>> tips = [];
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final rows =
          await widget.client.rpc('admin_website_instagram_tips') as List;
      if (mounted) {
        setState(() {
          tips = rows
              .map((row) => Map<String, dynamic>.from(row as Map))
              .toList();
          error = null;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => error = 'Unable to load tips. Please try again.');
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> edit([Map<String, dynamic>? tip]) async {
    final title = TextEditingController(text: tip?['title'] as String? ?? '');
    final body = TextEditingController(text: tip?['body'] as String? ?? '');
    final url = TextEditingController(
      text: tip?['source_url'] as String? ?? '',
    );
    var published = tip?['published'] as bool? ?? false;
    var busy = false;
    String? message;
    final route = DialogRoute<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(tip == null ? 'New Instagram tip' : 'Edit Instagram tip'),
          content: SingleChildScrollView(
            child: SizedBox(
              width: 520,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: title,
                    maxLength: 120,
                    decoration: const InputDecoration(labelText: 'Title'),
                  ),
                  TextField(
                    controller: body,
                    maxLength: 2000,
                    minLines: 3,
                    maxLines: 8,
                    decoration: const InputDecoration(labelText: 'Tip'),
                  ),
                  TextField(
                    controller: url,
                    maxLength: 2048,
                    decoration: const InputDecoration(
                      labelText: 'Source link (optional)',
                      hintText: 'Instagram reel, YouTube video, or HTTPS link',
                      helperText: 'Instagram reels and YouTube videos appear embedded on the tips page.',
                      helperMaxLines: 2,
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Publish on website'),
                    value: published,
                    onChanged: busy
                        ? null
                        : (value) => setDialogState(() => published = value),
                  ),
                  if (message != null)
                    Text(
                      message!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy
                  ? null
                  : () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: busy
                  ? null
                  : () async {
                      final link = url.text.trim();
                      final uri = Uri.tryParse(link);
                      if (title.text.trim().isEmpty ||
                          body.text.trim().isEmpty ||
                          (link.isNotEmpty &&
                              (uri == null ||
                                  uri.scheme != 'https' ||
                                  uri.host.isEmpty ||
                                  link.contains(RegExp(r'\s'))))) {
                        setDialogState(
                          () => message = 'Enter a title and tip, and a valid HTTPS link if provided.',
                        );
                        return;
                      }
                      setDialogState(() {
                        busy = true;
                        message = null;
                      });
                      try {
                        if (!await verifyAdminMfa(
                          dialogContext,
                          widget.client,
                        )) {
                          if (dialogContext.mounted) {
                            setDialogState(() => busy = false);
                          }
                          return;
                        }
                        if (!dialogContext.mounted) return;
                        await widget.client.rpc(
                          'admin_save_website_instagram_tip',
                          params: {
                            'p_id': tip?['id'],
                            'p_title': title.text.trim(),
                            'p_body': body.text.trim(),
                            'p_source_url': link.isEmpty ? null : link,
                            'p_published': published,
                          },
                        );
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, true);
                        }
                      } catch (_) {
                        if (dialogContext.mounted) {
                          setDialogState(() {
                            busy = false;
                            message = 'Unable to save tip. Please try again.';
                          });
                        }
                      }
                    },
              child: Text(busy ? 'Saving…' : 'Save'),
            ),
          ],
        ),
      ),
    );
    final saved = await Navigator.of(context, rootNavigator: true).push(route);
    await route.completed;
    title.dispose();
    body.dispose();
    url.dispose();
    if (saved == true && mounted) await load();
  }

  Future<void> remove(Map<String, dynamic> tip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete tip?'),
        content: Text('Delete “${tip['title']}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      if (!await verifyAdminMfa(context, widget.client)) return;
      await widget.client.rpc(
        'admin_delete_website_instagram_tip',
        params: {'p_id': tip['id']},
      );
      await load();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Unable to delete tip. Please try again.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Website Instagram tips'),
      actions: [
        IconButton(
          onPressed: load,
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: widget.canEdit
        ? FloatingActionButton.extended(
            onPressed: () => edit(),
            icon: const Icon(Icons.add),
            label: const Text('New tip'),
          )
        : null,
    body: loading
        ? const Center(child: CircularProgressIndicator())
        : error != null
        ? Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(error!),
                TextButton(onPressed: load, child: const Text('Try again')),
              ],
            ),
          )
        : ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
            children: [
              const Text(
                'Share Instagram feature updates and tips on the public website. Drafts are visible only to administrators.',
              ),
              const SizedBox(height: 16),
              if (tips.isEmpty) const Text('No tips yet.'),
              for (final tip in tips)
                Card(
                  child: ListTile(
                    title: Text(tip['title'] as String),
                    subtitle: Text(
                      '${tip['published'] == true ? 'Published' : 'Draft'}\n${tip['body']}',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    isThreeLine: true,
                    trailing: widget.canEdit
                        ? Wrap(
                            children: [
                              IconButton(
                                tooltip: 'Edit',
                                onPressed: () => edit(tip),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                onPressed: () => remove(tip),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          )
                        : null,
                  ),
                ),
            ],
          ),
  );
}
