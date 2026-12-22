import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../editor/catalog_product.dart';
import '../editor/dekora_editor_page.dart';
import '../editor/design_store.dart';
import '../editor/saved_designs_page.dart';
import '../room_analysis/room_analysis_client.dart';
import '../room_analysis/room_photo_page.dart';
import 'catalog_page.dart';
import 'customer_bottom_menu.dart';
import 'delivery_layout.dart';
import 'delivery_store.dart';
import 'event_selection_page.dart';
import 'inspiration_page.dart';
import 'organizer_cutouts.dart';
import 'profile_page.dart';
import 'requests_page.dart';
import 'role_selection_page.dart';

class DeliveryHome extends StatefulWidget {
  const DeliveryHome({
    this.customerTab,
    this.drafts,
    this.selectedEvent,
    super.key,
  });

  final int? customerTab;
  final Map<String?, EditorDraft>? drafts;
  final String? selectedEvent;

  @override
  State<DeliveryHome> createState() => _DeliveryHomeState();
}

class _DeliveryHomeState extends State<DeliveryHome> {
  final _store = DeliveryStore();
  final _designs = DesignStore();
  late bool? _organizer = widget.customerTab == null ? null : false;
  late int _tab = widget.customerTab ?? 0;
  late final _drafts = widget.drafts ?? <String?, EditorDraft>{};
  late String? _selectedEvent = widget.selectedEvent;
  String? _filter;
  bool _busy = false;
  bool _favoritesOnly = false;
  late Future<List<CatalogProduct>> _catalog = _store.products();
  late Future<List<ImportedRequest>> _requests = _store.importedRequests();
  late Future<Map<String, dynamic>> _profile = _store.profile();

  void _chooseRole(bool? organizer) => setState(() {
    _organizer = organizer;
    _tab = 0;
    _filter = null;
  });

  Future<void> _openEditor({
    String? event,
    SavedDesign? saved,
    RoomDesignBackground? background,
  }) async {
    final selectedEvent = saved?.event ?? event;
    if (selectedEvent != null) _selectedEvent = selectedEvent;
    List<CatalogProduct> catalog;
    try {
      catalog = await _catalog;
    } catch (_) {
      catalog = [];
      if (mounted) showDeliveryMessage(context, 'Yerel katalog okunamadı.');
    }
    if (!mounted) return;
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DekoraEditorPage(
          event: event,
          initialDesign: saved,
          draft: saved == null ? _drafts[selectedEvent] : null,
          background: background,
          onDraftChanged: (draft) => _drafts[draft.event] = draft,
          products: catalog,
          designStore: _designs,
          deliveryStore: _store,
          onSuggestionsInspiration: _openInspiration,
          onSuggestionsNavigate: _navigateFromSuggestions,
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  void _navigateFromSuggestions(SuggestionDestination destination) {
    if (destination == SuggestionDestination.events) {
      _openSaved();
      return;
    }
    if (destination == SuggestionDestination.room) {
      _openRoom();
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => DeliveryHome(
          drafts: _drafts,
          selectedEvent: _selectedEvent,
          customerTab: destination == SuggestionDestination.profile ? 2 : 0,
        ),
      ),
    );
  }

  Future<void> _openRoom() async {
    final navigator = Navigator.of(context);
    final background = await navigator.push<RoomDesignBackground>(
      MaterialPageRoute(
        builder: (_) => RoomPhotoPage(onNavigate: _navigateFromSuggestions),
      ),
    );
    if (!mounted || background == null) return;
    final event =
        _selectedEvent ??
        await navigator.push<String>(
          MaterialPageRoute(
            builder: (_) => EventSelectionPage(
              onEventSelected: (event) => navigator.pop(event),
              onNavigate: (destination) {
                if (destination == SuggestionDestination.events ||
                    destination == SuggestionDestination.profile) {
                  _navigateFromSuggestions(destination);
                }
              },
            ),
          ),
        );
    if (mounted && event != null) {
      await _openEditor(event: event, background: background);
    }
  }

  Future<void> _openSaved() async {
    final picked = await Navigator.of(context).push<SavedDesign>(
      MaterialPageRoute(
        builder: (_) => SavedDesignsPage(
          store: _designs,
          onNew: _openEditor,
          onNavigate: _navigateFromSuggestions,
        ),
      ),
    );
    if (picked != null && mounted) await _openEditor(saved: picked);
  }

  Future<void> _import(String kind) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final count = await _store.import(kind);
      if (!mounted || count == null) return;
      setState(() {
        if (kind == 'catalog') _catalog = _store.products();
        if (kind == 'request') _requests = _store.importedRequests();
      });
      showDeliveryMessage(context, 'Paket içe aktarıldı.');
    } catch (_) {
      if (mounted) {
        showDeliveryMessage(
          context,
          'Paket okunamadı. Türünü ve sürümünü kontrol et.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _shareCatalog() async {
    try {
      final rows = await _catalog;
      if (rows.isEmpty) {
        if (mounted) {
          showDeliveryMessage(context, 'Paylaşılacak ürün bulunamadı.');
        }
        return;
      }
      await _store.share('catalog', rows.map((p) => p.toJson()).toList());
    } catch (_) {
      if (mounted) showDeliveryMessage(context, 'Katalog paylaşıma açılamadı.');
    }
  }

  Future<void> _editProduct(CatalogProduct product) async {
    final saved = await Navigator.of(context).push<List<CatalogProduct>>(
      MaterialPageRoute(
        builder: (_) => ProductInfoPage(
          png: product.png,
          event: product.event,
          category: product.category,
          store: _store,
          product: product,
        ),
      ),
    );
    if (saved != null && mounted) {
      setState(() {
        _catalog = SynchronousFuture(saved);
      });
    }
  }

  Future<void> _editProfile(Map<String, dynamic> profile) async {
    final name = TextEditingController(text: profile['name'] as String?);
    final phone = TextEditingController(text: profile['phone'] as String?);
    final saved = await showDialog<({String name, String phone})>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('İletişim bilgilerini düzenle'),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Ad'),
            ),
            TextField(
              controller: phone,
              maxLength: 30,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefon'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              name: name.text.trim(),
              phone: phone.text.trim(),
            )),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      name.dispose();
      phone.dispose();
    });
    if (saved == null || !mounted) return;
    await _saveProfile({...profile, 'name': saved.name, 'phone': saved.phone});
  }

  Future<void> _saveProfile(Map<String, dynamic> value) async {
    try {
      await _store.saveProfile(value);
      if (mounted) {
        setState(() {
          _profile = _store.profile();
        });
      }
    } catch (_) {
      if (mounted) {
        showDeliveryMessage(context, 'Profil bilgileri kaydedilemedi.');
      }
    }
  }

  void _selectTab(bool organizer, int index) {
    if (!organizer && index == 1) {
      _openSaved();
    } else if (!organizer && index == 3) {
      _openRoom();
    } else {
      setState(() {
        _tab = index;
        _filter = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) => switch ((_organizer, _tab)) {
    (null, _) => _rolePage(),
    (false, 0) => _eventsPage(),
    (true, 0) => _catalogPage(),
    (true, 1) => _requestsPage(),
    (final role?, _) => _profilePage(role),
  };

  Widget _rolePage() => RoleSelectionPage(
    onCustomer: () => _chooseRole(false),
    onOrganizer: () => _chooseRole(true),
  );

  Widget _eventsPage() => EventSelectionPage(
    onEventSelected: (event) => _openEditor(event: event),
    onNavigate: (destination) => _selectTab(false, switch (destination) {
      SuggestionDestination.home => 0,
      SuggestionDestination.events => 1,
      SuggestionDestination.profile => 2,
      SuggestionDestination.room => 3,
    }),
  );

  Widget _catalogPage() => CatalogPage(
    catalog: _catalog,
    eventFilter: _filter,
    onFilterChanged: (event) => setState(() => _filter = event),
    onAdd: () async {
      final tab = await Navigator.of(context).push<int>(
        MaterialPageRoute(builder: (_) => OrganizerPhotoPage(store: _store)),
      );
      if (!mounted) return;
      setState(() {
        _catalog = _store.products();
      });
      if (tab != null) _selectTab(true, tab);
    },
    onShare: _shareCatalog,
    onImport: _busy ? null : () => _import('catalog'),
    onEdit: _editProduct,
    onNavigate: (index) => _selectTab(true, index),
  );

  Widget _requestsPage() => RequestsPage(
    requests: _requests,
    onImport: _busy ? null : () => _import('request'),
    onNavigate: (index) => setState(() {
      _tab = index;
      _filter = null;
    }),
  );

  Widget _profilePage(bool organizer) => ProfilePage(
    organizer: organizer,
    profile: _profile,
    onEdit: _editProfile,
    onRoleSelected: _chooseRole,
    onNavigate: (index) => _selectTab(organizer, index),
    actions: [
      ProfileMenuAction(
        title: 'Rol değiştir',
        subtitle: 'Müşteri veya Organizatör olarak devam et',
        icon: Icons.swap_horiz,
        onTap: () => _chooseRole(null),
      ),
      ProfileMenuAction(
        title: 'Kaynaklar ve Lisanslar',
        subtitle: 'Görseller, izinler ve lisans bilgileri',
        icon: Icons.workspace_premium_outlined,
        onTap: () => _info('Kaynaklar ve Lisanslar', [
          'Altın pano deney kesiti: Kasyap, Wikimedia Commons, CC BY-SA 4.0.',
          'commons.wikimedia.org/wiki/File:Wedding_Stage.jpg',
          'creativecommons.org/licenses/by-sa/4.0/',
          'SAM ViT-B: Apache 2.0. SegFormer ADE20K: NVIDIA checkpoint koşulları.',
          'YOLO11 ve Ultralytics: AGPL-3.0 veya Enterprise lisansı. Ticari dağıtım öncesi lisansı doğrula.',
          'İçe aktarılan fotoğraf ve ürünlerin hakları kendi kaynaklarına tabidir.',
        ]),
      ),
      ProfileMenuAction(
        title: 'Yardım ve Kullanım',
        subtitle: 'Uygulama rehberi ve sık sorulan sorular',
        icon: Icons.help_outline,
        onTap: () => _info('Yardım ve Kullanım', [
          'Müşteri: Etkinlik seç, mekân fotoğrafını analiz et ve tasarımı kaydet.',
          'Organizatör: Kesitleri onayla, ürün ölçülerini ve fiyatını gir, katalog paketini paylaş.',
          'Paketler yerel aktarılır. Yerel profil çevrimiçi hesap değildir.',
        ]),
      ),
    ],
    additionalActions: [
      if (!organizer)
        ProfileMenuAction(
          title: 'Katalog Paketi İçe Aktar',
          icon: Icons.file_open_outlined,
          onTap: _busy ? null : () => _import('catalog'),
        ),
      ProfileMenuAction(
        title: 'İlhamlar ve Favoriler',
        icon: Icons.favorite_outline,
        onTap: _openInspiration,
      ),
    ],
  );

  void _info(String title, List<String> lines) =>
      Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => DeliveryPage(
            title: title,
            children: [for (final line in lines) ListTile(title: Text(line))],
          ),
        ),
      );

  Future<void> _openInspiration() async {
    List<CatalogProduct> catalog;
    Map<String, dynamic> profile;
    try {
      catalog = await _catalog;
      profile = await _profile;
    } catch (_) {
      if (mounted) showDeliveryMessage(context, 'İlhamlar okunamadı.');
      return;
    }
    if (!mounted) return;
    final favorites =
        (profile['favorites'] as List?)?.whereType<String>().toSet() ??
        <String>{};
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => InspirationPage(
          catalog: catalog,
          favorites: favorites,
          favoritesOnly: _favoritesOnly,
          customerNavigation: _organizer != true,
          onFavoritesChanged: (ids) =>
              _saveProfile({...profile, 'favorites': ids.toList()}),
          onFavoritesFilterChanged: (enabled) => _favoritesOnly = enabled,
          onDesign: (product) => _openEditor(event: product.event),
          onNavigate: _navigateFromSuggestions,
        ),
      ),
    );
  }
}
