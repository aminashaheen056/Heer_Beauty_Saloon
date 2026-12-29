import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../services/gallery_repository.dart';
import '../../theme/heer_theme.dart';
import '../admin_theme.dart';

/// Admin manager for the Beauty Gallery with Cloudinary upload,
/// category assignment, visibility control, and image ordering.
class ManageGalleryScreen extends StatefulWidget {
  const ManageGalleryScreen({super.key});

  @override
  State<ManageGalleryScreen> createState() => _ManageGalleryScreenState();
}

class _ManageGalleryScreenState extends State<ManageGalleryScreen> {
  String _category = 'All';

  Future<void> _openForm({
    GalleryItemModel? existing,
    required int nextOrder,
  }) async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController(text: existing?.title ?? '');
    String category = existing?.category ??
        GalleryItemModel.defaultCategories.first;
    if (!GalleryItemModel.defaultCategories.contains(category)) {
      category = GalleryItemModel.defaultCategories.first;
    }
    String image = existing?.imageUrl ?? AdminAssets.images.first;
    bool visible = existing?.visible ?? true;

    final ok = await AdminUi.formDialog(
      context,
      title: existing == null ? 'Add Gallery Image' : 'Edit Gallery Image',
      formKey: formKey,
      fields: (setState) => Column(
        children: [
          AdminUi.field(
            title,
            'Title',
            validator: AdminUi.validateRequired,
          ),
          AdminUi.dropdown<String>(
            value: category,
            items: GalleryItemModel.defaultCategories,
            label: 'Gallery Category',
            onChanged: (v) => setState(() => category = v ?? category),
          ),
          AdminImagePicker(
            value: image,
            storageFolder: 'gallery',
            onChanged: (v) => setState(() => image = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Visible to Customers',
              style: TextStyle(
                color: AdminColors.mocha,
                fontWeight: FontWeight.w600,
              ),
            ),
            value: visible,
            activeTrackColor: AdminColors.blushPink,
            onChanged: (v) => setState(() => visible = v),
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await GalleryRepository.instance.saveGalleryItem(
      GalleryItemModel(
        id: existing?.id ?? '',
        title: title.text.trim(),
        category: category,
        imageUrl: image,
        visible: visible,
        sortOrder: existing?.sortOrder ?? nextOrder,
      ),
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? (existing == null ? 'Gallery image added' : 'Gallery image updated')
          : (res.errorMessage ?? 'Could not save image'),
      isError: !res.success,
    );
  }

  Future<void> _moveItem(
    List<GalleryItemModel> list,
    int index,
    int delta,
  ) async {
    final target = index + delta;
    if (target < 0 || target >= list.length) return;
    final reordered = List<GalleryItemModel>.from(list);
    final item = reordered.removeAt(index);
    reordered.insert(target, item);
    await GalleryRepository.instance.updateOrder(reordered);
  }

  Future<void> _delete(GalleryItemModel g) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Remove image?',
      message: '"${g.title}" will be removed from the Beauty Gallery.',
      confirmText: 'Remove',
      danger: true,
    );
    if (!ok) return;
    await GalleryRepository.instance.deleteGalleryItem(g);
  }

  @override
  Widget build(BuildContext context) {
    final cats = ['All', ...GalleryItemModel.defaultCategories];

    return StreamBuilder<List<GalleryItemModel>>(
      stream: GalleryRepository.instance.streamGallery(),
      builder: (context, snap) {
        final all = snap.data ?? const [];
        final list = all
            .where((g) => _category == 'All' || g.category == _category)
            .toList();

        return Scaffold(
          backgroundColor: AdminColors.cream,
          appBar: AdminUi.appBar('Beauty Gallery'),
          floatingActionButton: AdminUi.fab(
            'Add Image',
            Icons.add_photo_alternate_outlined,
            () => _openForm(nextOrder: all.length),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: AdminUi.filterChips(
                  cats,
                  _category,
                  (v) => setState(() => _category = v),
                ),
              ),
              Expanded(
                child: (snap.connectionState == ConnectionState.waiting &&
                        !snap.hasData)
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AdminColors.blushPink,
                        ),
                      )
                    : list.isEmpty
                        ? AdminUi.emptyState(
                            all.isEmpty
                                ? 'No gallery photographs added yet.'
                                : 'No images in this category.',
                            subtitle:
                                'Upload professional salon looks or choose from the curated studio library.',
                            icon: Icons.photo_library_outlined,
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.78,
                            ),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final g = list[i];
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    Opacity(
                                      opacity: g.visible ? 1 : 0.45,
                                      child: HeerImage(
                                        g.imageUrl,
                                        fit: BoxFit.cover,
                                        cacheWidth: 500,
                                      ),
                                    ),
                                    Positioned(
                                      left: 0,
                                      right: 0,
                                      bottom: 0,
                                      child: Container(
                                        padding: const EdgeInsets.fromLTRB(
                                          10,
                                          22,
                                          10,
                                          8,
                                        ),
                                        decoration: const BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.transparent,
                                              Colors.black87,
                                            ],
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              g.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 13,
                                              ),
                                            ),
                                            Text(
                                              g.category,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: Colors.white70,
                                                fontSize: 11,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      left: 6,
                                      child: _roundIcon(
                                        g.visible
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        () => GalleryRepository.instance
                                            .updateVisibility(g.id, !g.visible),
                                        color: g.visible
                                            ? AdminColors.green
                                            : AdminColors.orange,
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: Row(
                                        children: [
                                          if (_category == 'All' && i > 0) ...[
                                            _roundIcon(
                                              Icons.arrow_upward,
                                              () => _moveItem(list, i, -1),
                                            ),
                                            const SizedBox(width: 4),
                                          ],
                                          _roundIcon(
                                            Icons.edit,
                                            () => _openForm(
                                              existing: g,
                                              nextOrder: all.length,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          _roundIcon(
                                            Icons.delete_outline,
                                            () => _delete(g),
                                            color: AdminColors.red,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _roundIcon(
    IconData icon,
    VoidCallback onTap, {
    Color color = AdminColors.mocha,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }
}
