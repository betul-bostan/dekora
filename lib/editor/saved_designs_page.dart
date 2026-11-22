import 'package:flutter/material.dart';

import 'design_store.dart';

class SavedDesignsPage extends StatefulWidget {
  const SavedDesignsPage({required this.store, super.key});
  final DesignStore store;

  @override
  State<SavedDesignsPage> createState() => _SavedDesignsPageState();
}

class _SavedDesignsPageState extends State<SavedDesignsPage> {
  late Future<List<SavedDesign>> _designs;

  @override
  void initState() {
    super.initState();
    _designs = widget.store.list();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Kayıtlı Tasarımlar')),
    body: FutureBuilder<List<SavedDesign>>(
      future: _designs,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Kayıtlı tasarımlar okunamadı. Kayıtlar değiştirilmedi.',
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _designs = widget.store.list()),
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            ),
          );
        }
        final designs = snapshot.data!;
        if (designs.isEmpty) {
          return const Center(child: Text('Henüz kayıtlı tasarım yok.'));
        }
        return ListView.separated(
          itemCount: designs.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final design = designs[index];
            return ListTile(
              key: ValueKey('saved-design-${design.id}'),
              title: Text(design.name),
              subtitle: Text(
                '${design.placements.length} dekor · Bu cihazda kayıtlı',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).pop(design),
            );
          },
        );
      },
    ),
  );
}
